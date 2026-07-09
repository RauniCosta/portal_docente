// lib/views/tela_escala.dart
import 'package:flutter/material.dart';
import '../controllers/escala_controller.dart';

class TelaEscala extends StatefulWidget {
  const TelaEscala({super.key});

  @override
  State<TelaEscala> createState() => _TelaEscalaState();
}

class _TelaEscalaState extends State<TelaEscala> {
  final EscalaController _controller = EscalaController();

  String? _turmaSelecionadaId;
  final List<String> _nomesDias = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex'];

  // Recebe também a lista de dias visíveis para calcular a carga corretamente
  void _abrirModalAlocacao(Map<String, dynamic> aula, List<DateTime> diasVisiveis) {
    String? ucSelecionada = aula['ucId'];
    String? profSelecionado = aula['professorId'] == "A_DEFINIR" ? null : aula['professorId'];
    double blocos = aula['blocos']; 

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateModal) {
            
            final progUC = _controller.progressoUC(ucSelecionada ?? "");
            // A carga do professor agora respeita a visão semanal ou mensal!
            final progProf = _controller.progressoProfessor(profSelecionado ?? "", diasVisiveis);

            return AlertDialog(
              title: Text('Atribuição: ${aula['dataExata']}'),
              content: SizedBox(
                width: 600, 
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text("Bloco de tempo: $blocos horas", style: const TextStyle(fontWeight: FontWeight.bold)),
                      const Divider(height: 30),
                      
                      const Text("Unidade Curricular:", style: TextStyle(fontWeight: FontWeight.bold)),
                      DropdownButtonFormField<String>(
                        value: ucSelecionada,
                        decoration: const InputDecoration(border: OutlineInputBorder()),
                        items: _controller.obterUcsPorTurma(_turmaSelecionadaId).map((uc) {
                          return DropdownMenuItem(value: uc['id'] as String, child: Text(uc['nomeUC']));
                        }).toList(),
                        onChanged: (val) => setStateModal(() => ucSelecionada = val),
                      ),
                      const SizedBox(height: 10),
                      if (ucSelecionada != null) ...[
                        Row(children: [Expanded(child: _construirIndicador("Carga da UC", progUC['realizado']!, progUC['a_realizar']!, Colors.blue))]),
                      ],
                      
                      const Divider(height: 30),

                      const Text("Professor Responsável:", style: TextStyle(fontWeight: FontWeight.bold)),
                      DropdownButtonFormField<String>(
                        value: profSelecionado,
                        decoration: const InputDecoration(border: OutlineInputBorder(), hintText: "Selecione um Professor"),
                        items: _controller.obterTodosProfessores().map((p) {
                          return DropdownMenuItem(value: p['id'] as String, child: Text(p['nome']));
                        }).toList(),
                        onChanged: (val) => setStateModal(() => profSelecionado = val),
                      ),
                      const SizedBox(height: 10),
                      if (profSelecionado != null) ...[
                        Row(children: [Expanded(child: _construirIndicador("Carga do Professor (${_controller.visaoMensal ? 'Mensal' : 'Semanal'})", progProf['realizado']!, progProf['a_realizar']!, Colors.teal))]),
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                if (aula['professorId'] != "A_DEFINIR")
                  TextButton(
                    onPressed: () {
                      setState(() { _controller.limparAlocacao(aula['id']); });
                      Navigator.pop(context);
                    },
                    child: const Text('Limpar Atribuição', style: TextStyle(color: Colors.orange)),
                  ),
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar', style: TextStyle(color: Colors.red))),
                ElevatedButton(
                  onPressed: () {
                    if (ucSelecionada == null || profSelecionado == null) return;
                    setState(() { _controller.alocarAula(aula['id'], ucSelecionada!, profSelecionado!); });
                    Navigator.pop(context);
                  },
                  child: const Text('Salvar Atribuição'),
                ),
              ],
            );
          }
        );
      }
    );
  }

  Widget _construirIndicador(String titulo, double realizado, double aRealizar, Color corPrimaria) {
    double total = realizado + aRealizar;
    double percentagem = total == 0 ? 0 : realizado / total;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(8)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          LinearProgressIndicator(value: percentagem, backgroundColor: Colors.grey[300], color: corPrimaria, minHeight: 8),
          const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Realizado: ${realizado.toStringAsFixed(1)}h", style: TextStyle(fontSize: 12, color: corPrimaria, fontWeight: FontWeight.bold)),
              Text("Restante: ${aRealizar.toStringAsFixed(1)}h", style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final turmas = _controller.obterTurmas();
    final diasVisiveis = _controller.obterDiasVisiveis();
    String periodoTexto = "${_controller.formatarData(diasVisiveis.first)} a ${_controller.formatarData(diasVisiveis.last)}";
    
    // ==========================================
    // ESTILOS DINÂMICOS (SEMANAL VS MENSAL)
    // ==========================================
    bool isMensal = _controller.visaoMensal;
    double paddingCard = isMensal ? 4.0 : 8.0;
    double fontSizeData = isMensal ? 10.0 : 12.0;
    double fontSizeUC = isMensal ? 10.0 : 12.0;
    double fontSizeProf = isMensal ? 9.0 : 11.0;
    
    // Proporção do cartão: Mensal = mais baixo e retangular (para caber tudo sem scroll)
    double aspectRatio = isMensal ? 1.6 : 1.2;
    double espacamentoGrid = isMensal ? 4.0 : 10.0;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Painel de Atribuição de Aulas', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('Semanal'), icon: Icon(Icons.view_week)),
                  ButtonSegment(value: true, label: Text('Mensal'), icon: Icon(Icons.calendar_month)),
                ],
                selected: {_controller.visaoMensal},
                onSelectionChanged: (Set<bool> novaSelecao) {
                  setState(() { _controller.visaoMensal = novaSelecao.first; });
                },
              )
            ],
          ),
          const SizedBox(height: 10),
          
          DropdownButtonFormField<String>(
            decoration: const InputDecoration(labelText: 'Selecione a Turma', border: OutlineInputBorder()),
            value: _turmaSelecionadaId,
            items: turmas.map((t) => DropdownMenuItem(value: t['id'] as String, child: Text("${t['nomeCurso']} - ${t['turma']!}"))).toList(),
            onChanged: (val) => setState(() => _turmaSelecionadaId = val),
          ),
          
          if (_turmaSelecionadaId != null) ...[
            const SizedBox(height: 20),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(icon: const Icon(Icons.arrow_back_ios, color: Colors.indigo), onPressed: () => setState(() { _controller.voltarTempo(); })),
                Text(periodoTexto, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                IconButton(icon: const Icon(Icons.arrow_forward_ios, color: Colors.indigo), onPressed: () => setState(() { _controller.avancarTempo(); })),
              ],
            ),
            const SizedBox(height: 10),

            Expanded(
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5, 
                  childAspectRatio: aspectRatio, // Variável de acordo com o modo
                  crossAxisSpacing: espacamentoGrid,
                  mainAxisSpacing: espacamentoGrid,
                ),
                itemCount: diasVisiveis.length,
                itemBuilder: (context, index) {
                  final dataDoDia = diasVisiveis[index];
                  final dataString = _controller.formatarData(dataDoDia);
                  final aulaNoDia = _controller.obterAulaNaData(_turmaSelecionadaId!, dataString);
                  String nomeDia = _nomesDias[dataDoDia.weekday - 1];

                  if (aulaNoDia == null) {
                    return Container(
                      decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(4)),
                      padding: EdgeInsets.all(paddingCard),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("$nomeDia, ${_controller.formatarDiaMes(dataDoDia)}", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: fontSizeData)),
                          const Spacer(),
                          Center(child: Text("Sem Aula", style: TextStyle(color: Colors.grey, fontSize: fontSizeUC))),
                          const Spacer(),
                        ],
                      ),
                    );
                  }

                  bool profEmFalta = aulaNoDia['professorId'] == "A_DEFINIR";

                  return GestureDetector(
                    // Passamos os 'diasVisiveis' para o Modal calcular corretamente a carga
                    onTap: () => _abrirModalAlocacao(aulaNoDia, diasVisiveis),
                    child: Container(
                      decoration: BoxDecoration(
                        color: profEmFalta ? Colors.red[50] : Colors.green[50],
                        border: Border.all(color: profEmFalta ? Colors.red : Colors.green, width: isMensal ? 1 : 2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      padding: EdgeInsets.all(paddingCard),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("$nomeDia, ${_controller.formatarDiaMes(dataDoDia)}", style: TextStyle(fontWeight: FontWeight.bold, fontSize: fontSizeData)),
                          if (!isMensal) const Divider(height: 10), // Esconde a linha no mensal para poupar espaço
                          Text(_controller.obterNomeUC(aulaNoDia['ucId']), maxLines: isMensal ? 1 : 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: fontSizeUC, fontWeight: FontWeight.bold)),
                          const Spacer(),
                          Row(
                            children: [
                              Icon(profEmFalta ? Icons.warning : Icons.check_circle, size: fontSizeProf + 2, color: profEmFalta ? Colors.red : Colors.green),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  _controller.obterNomeProfessor(aulaNoDia['professorId']), 
                                  maxLines: 1, overflow: TextOverflow.ellipsis, 
                                  style: TextStyle(fontSize: fontSizeProf, color: profEmFalta ? Colors.red : Colors.green[800], fontWeight: FontWeight.bold)
                                ),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}