// lib/views/tela_professores.dart
import 'package:flutter/material.dart';
import '../controllers/professor_controller.dart';

class TelaProfessores extends StatefulWidget {
  const TelaProfessores({super.key});

  @override
  State<TelaProfessores> createState() => _TelaProfessoresState();
}

class _TelaProfessoresState extends State<TelaProfessores> {
  final ProfessorController _controller = ProfessorController();

  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _cargaController = TextEditingController();
  
  // Variáveis para guardar as horas selecionadas no ecrã
  TimeOfDay? _horaEntrada;
  TimeOfDay? _horaSaida;

  // ==========================================
  // FUNÇÃO DIDÁTICA: SELECIONAR HORA
  // Abre o relógio do sistema e formata o resultado
  // ==========================================
  Future<void> _selecionarHora(BuildContext context, bool isEntrada, void Function(void Function()) setStateModal) async {
    final TimeOfDay? horaEscolhida = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true), // Força o formato 24h
          child: child!,
        );
      },
    );

    if (horaEscolhida != null) {
      setStateModal(() {
        if (isEntrada) {
          _horaEntrada = horaEscolhida;
        } else {
          _horaSaida = horaEscolhida;
        }
      });
    }
  }

  // Função auxiliar para formatar o objeto TimeOfDay num texto bonito (Ex: "08:00")
  String _formatarHora(TimeOfDay? hora) {
    if (hora == null) return "Selecionar";
    final horas = hora.hour.toString().padLeft(2, '0');
    final minutos = hora.minute.toString().padLeft(2, '0');
    return "$horas:$minutos";
  }

  void _mostrarFormulario({Map<String, dynamic>? professorEditado}) {
    if (professorEditado != null) {
      _nomeController.text = professorEditado['nome'];
      _emailController.text = professorEditado['email'];
      _cargaController.text = professorEditado['cargaHoraria'].toString();
      
      // Transformamos a string (ex: "07:00") de volta num objeto TimeOfDay
      final entradaPartes = professorEditado['horaEntrada'].split(':');
      _horaEntrada = TimeOfDay(hour: int.parse(entradaPartes[0]), minute: int.parse(entradaPartes[1]));
      
      final saidaPartes = professorEditado['horaSaida'].split(':');
      _horaSaida = TimeOfDay(hour: int.parse(saidaPartes[0]), minute: int.parse(saidaPartes[1]));
    } else {
      _nomeController.clear();
      _emailController.clear();
      _cargaController.clear();
      _horaEntrada = null;
      _horaSaida = null;
    }

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateModal) {
            return AlertDialog(
              title: Text(professorEditado == null ? 'Novo Professor' : 'Editar Professor'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(controller: _nomeController, decoration: const InputDecoration(labelText: 'Nome', border: OutlineInputBorder())),
                    const SizedBox(height: 10),
                    TextField(controller: _emailController, decoration: const InputDecoration(labelText: 'Email Institucional', border: OutlineInputBorder())),
                    const SizedBox(height: 10),
                    TextField(controller: _cargaController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Carga Horária Semanal', border: OutlineInputBorder())),
                    const SizedBox(height: 15),
                    
                    const Text("Horário de Disponibilidade:", style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    
                    // Botões interativos para escolher a hora
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Column(
                          children: [
                            const Text("Entrada"),
                            OutlinedButton.icon(
                              icon: const Icon(Icons.schedule),
                              label: Text(_formatarHora(_horaEntrada)),
                              onPressed: () => _selecionarHora(context, true, setStateModal),
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            const Text("Saída"),
                            OutlinedButton.icon(
                              icon: const Icon(Icons.schedule),
                              label: Text(_formatarHora(_horaSaida)),
                              onPressed: () => _selecionarHora(context, false, setStateModal),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar', style: TextStyle(color: Colors.red))),
                ElevatedButton(
                  onPressed: () {
                    if (_nomeController.text.isEmpty || _cargaController.text.isEmpty || _horaEntrada == null || _horaSaida == null) return;

                    setState(() { 
                      if (professorEditado == null) {
                        _controller.adicionarProfessor(_nomeController.text, _emailController.text, int.parse(_cargaController.text), _formatarHora(_horaEntrada), _formatarHora(_horaSaida));
                      } else {
                        _controller.atualizarProfessor(professorEditado['id'], _nomeController.text, _emailController.text, int.parse(_cargaController.text), _formatarHora(_horaEntrada), _formatarHora(_horaSaida));
                      }
                    });
                    
                    Navigator.pop(context); 
                  },
                  child: const Text('Salvar'),
                ),
              ],
            );
          }
        );
      },
    );
  }

  void _confirmarRemocao(String id, String nome) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Apagar Professor?'),
        content: Text('Tem a certeza que deseja remover o professor $nome?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () { setState(() { _controller.removerProfessor(id); }); Navigator.pop(context); },
            child: const Text('Apagar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final professores = _controller.obterProfessores();

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Gestão de Professores', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            
            Expanded(
              child: professores.isEmpty
                  ? const Center(child: Text("Nenhum professor cadastrado."))
                  : ListView.builder(
                      itemCount: professores.length,
                      itemBuilder: (context, index) {
                        final prof = professores[index];

                        return Card(
                          elevation: 2,
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            leading: const CircleAvatar(child: Icon(Icons.person)),
                            title: Text(prof['nome'], style: const TextStyle(fontWeight: FontWeight.bold)),
                            // Mostramos os horários de forma limpa
                            subtitle: Text("${prof['email']}\nCarga: ${prof['cargaHoraria']}h | Horário: ${prof['horaEntrada']} às ${prof['horaSaida']}"),
                            isThreeLine: true,
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _mostrarFormulario(professorEditado: prof)),
                                IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _confirmarRemocao(prof['id'], prof['nome'])),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _mostrarFormulario(), 
        icon: const Icon(Icons.add),
        label: const Text('Novo Professor'),
      ),
    );
  }
}