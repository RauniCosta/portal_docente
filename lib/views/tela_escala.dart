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
  DateTime? _dataSelecionada;
  String? _ucSelecionadaId;
  String? _professorSelecionadoId;
  bool _repetirAtePreencher = false; // A nossa nova funcionalidade!

  final List<String> _nomesDias = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex'];

  void _tentarAlocar() {
    if (_turmaSelecionadaId == null || _dataSelecionada == null || _ucSelecionadaId == null || _professorSelecionadoId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Selecione todos os campos.'), backgroundColor: Colors.orange));
      return;
    }

    String resultado = _controller.registrarAula(
      turmaId: _turmaSelecionadaId!, 
      ucId: _ucSelecionadaId!, 
      professorId: _professorSelecionadoId!, 
      data: _dataSelecionada!, 
      blocosHoras: 4,
      repetirAtePreencher: _repetirAtePreencher
    );

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(resultado), backgroundColor: resultado.startsWith("Sucesso") ? Colors.green : Colors.red));

    if (resultado.startsWith("Sucesso")) {
      setState(() { _ucSelecionadaId = null; _professorSelecionadoId = null; _repetirAtePreencher = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final turmas = _controller.obterTurmas();
    final turmaAtual = _turmaSelecionadaId != null ? _controller.obterTurma(_turmaSelecionadaId!) : null;
    final professoresDisponiveis = turmaAtual != null ? _controller.obterProfessoresPorTurno(turmaAtual['turno']) : [];
    final ucsDaTurma = _controller.obterUcsPorTurma(_turmaSelecionadaId);
    
    // Gera as datas da semana que estamos a visualizar
    final diasDaSemanaAtual = _controller.obterDiasDaSemanaAtual();
    String textoSemana = "Semana: ${_controller.formatarData(diasDaSemanaAtual.first)} a ${_controller.formatarData(diasDaSemanaAtual.last)}";

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Painel de Escala Interativo', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          
          DropdownButtonFormField<String>(
            decoration: const InputDecoration(labelText: 'Qual turma deseja escalar?', border: OutlineInputBorder()),
            value: _turmaSelecionadaId,
            items: turmas.map((t) => DropdownMenuItem(value: t['id'] as String, child: Text("${t['turma']} (${t['turno']})"))).toList(),
            onChanged: (val) => setState(() { _turmaSelecionadaId = val; _ucSelecionadaId = null; _professorSelecionadoId = null; _dataSelecionada = null; }),
          ),
          
          if (_turmaSelecionadaId != null) ...[
            const SizedBox(height: 20),
            
            // NAVEGAÇÃO DA SEMANA COM SETAS
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios, color: Colors.blueAccent),
                  onPressed: () => setState(() { _controller.voltarSemana(); _dataSelecionada = null; }),
                ),
                Text(textoSemana, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                IconButton(
                  icon: const Icon(Icons.arrow_forward_ios, color: Colors.blueAccent),
                  onPressed: () => setState(() { _controller.avancarSemana(); _dataSelecionada = null; }),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // GRID COM DATAS REAIS
            SizedBox(
              height: 120,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: diasDaSemanaAtual.length,
                itemBuilder: (context, index) {
                  final dataDoDia = diasDaSemanaAtual[index];
                  final dataString = _controller.formatarData(dataDoDia);
                  final aulaNoDia = _controller.obterAulaNaData(_turmaSelecionadaId!, dataString);
                  bool ativo = _dataSelecionada == dataDoDia;

                  return GestureDetector(
                    onTap: () => setState(() => _dataSelecionada = dataDoDia),
                    child: Container(
                      width: 140,
                      margin: const EdgeInsets.only(right: 10),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: aulaNoDia != null ? Colors.blue[50] : (ativo ? Colors.amber[100] : Colors.grey[200]),
                        border: Border.all(color: ativo ? Colors.amber : Colors.grey[400]!, width: ativo ? 2 : 1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("${_nomesDias[index]}, ${_controller.formatarDiaMes(dataDoDia)}", style: const TextStyle(fontWeight: FontWeight.bold)),
                          const Divider(),
                          if (aulaNoDia != null) ...[
                            Text(_controller.obterNomeUC(aulaNoDia['ucId']), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
                            Text(_controller.obterNomeProfessor(aulaNoDia['professorId']), style: const TextStyle(fontSize: 12)),
                          ] else ...[
                            const Center(child: Text("Livre", style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic))),
                          ]
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const Divider(height: 20),

            // ALOCAÇÃO E REPETIÇÃO
            if (_dataSelecionada != null && _controller.obterAulaNaData(_turmaSelecionadaId!, _controller.formatarData(_dataSelecionada!)) == null) ...[
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Coluna UC (Igual à anterior)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Selecione a UC:', style: TextStyle(fontWeight: FontWeight.bold)),
                          Expanded(
                            child: ListView.builder(
                              itemCount: ucsDaTurma.length,
                              itemBuilder: (context, index) {
                                final uc = ucsDaTurma[index];
                                bool selecionado = _ucSelecionadaId == uc['id'];
                                return GestureDetector(
                                  onTap: () => setState(() => _ucSelecionadaId = uc['id']),
                                  child: Card(
                                    color: selecionado ? Colors.blue[100] : Colors.white,
                                    child: ListTile(
                                      title: Text(uc['nomeUC'], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                      subtitle: Text('${uc['cargaRealizada']}/${uc['cargaHorariaTotal']}h'),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Coluna Professores
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Professores (${turmaAtual!['turno']}):', style: const TextStyle(fontWeight: FontWeight.bold)),
                          Expanded(
                            child: ListView.builder(
                              itemCount: professoresDisponiveis.length,
                              itemBuilder: (context, index) {
                                final prof = professoresDisponiveis[index];
                                bool selecionado = _professorSelecionadoId == prof['id'];
                                return GestureDetector(
                                  onTap: () => setState(() => _professorSelecionadoId = prof['id']),
                                  child: Card(
                                    color: selecionado ? Colors.teal[100] : Colors.white,
                                    child: ListTile(title: Text(prof['nome'], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              // O CHECKBOX MÁGICO PARA AGENDAR TODO O PERÍODO
              CheckboxListTile(
                title: const Text("Replicar agendamento neste dia da semana até preencher toda a carga horária desta UC.", style: TextStyle(fontSize: 13)),
                value: _repetirAtePreencher,
                activeColor: Colors.blueAccent,
                onChanged: (bool? valor) => setState(() => _repetirAtePreencher = valor!),
              ),
              
              ElevatedButton.icon(
                onPressed: _tentarAlocar,
                icon: const Icon(Icons.calendar_month),
                label: const Text('Confirmar Horário(s)'),
                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50), backgroundColor: Colors.green, foregroundColor: Colors.white),
              ),
            ]
          ],
        ],
      ),
    );
  }
}