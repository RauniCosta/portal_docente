// lib/views/tela_turmas.dart
import 'package:flutter/material.dart';
import '../controllers/turma_controller.dart';

class TelaTurmas extends StatefulWidget {
  const TelaTurmas({super.key});

  @override
  State<TelaTurmas> createState() => _TelaTurmasState();
}

class _TelaTurmasState extends State<TelaTurmas> {
  final TurmaController _controller = TurmaController();

  final _nomeCursoController = TextEditingController();
  final _turmaController = TextEditingController();
  String _turnoSelecionado = 'Manhã';
  
  DateTime? _dataInicio;
  TimeOfDay? _horaInicioAula;
  TimeOfDay? _horaTerminoAula; 
  List<String> _diasDaSemanaSelecionados = [];

  final List<String> _diasUteis = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex'];

  Future<void> _selecionarData(BuildContext context, void Function(void Function()) setStateModal) async {
    final DateTime? data = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2030));
    if (data != null) setStateModal(() => _dataInicio = data);
  }

  Future<void> _selecionarHora(BuildContext context, bool isInicio, void Function(void Function()) setStateModal) async {
    final TimeOfDay? hora = await showTimePicker(
      context: context, 
      initialTime: isInicio ? const TimeOfDay(hour: 7, minute: 30) : const TimeOfDay(hour: 12, minute: 30),
      builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true), child: child!)
    );
    if (hora != null) setStateModal(() { if (isInicio) _horaInicioAula = hora; else _horaTerminoAula = hora; });
  }

  String _formatarData(DateTime? data) => data == null ? "Selecionar Início" : "${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}/${data.year}";
  String _formatarHora(TimeOfDay? hora) => hora == null ? "Selecionar" : "${hora.hour.toString().padLeft(2,'0')}:${hora.minute.toString().padLeft(2,'0')}";

  void _mostrarFormulario({Map<String, dynamic>? turmaEditada}) {
    if (turmaEditada != null) {
      _nomeCursoController.text = turmaEditada['nomeCurso'];
      _turmaController.text = turmaEditada['turma'];
      _turnoSelecionado = turmaEditada['turno'];
      
      final partesInicio = turmaEditada['dataInicio'].split('/');
      _dataInicio = DateTime(int.parse(partesInicio[2]), int.parse(partesInicio[1]), int.parse(partesInicio[0]));
      
      if (turmaEditada['horaInicio'] != null) {
        _horaInicioAula = TimeOfDay(hour: int.parse(turmaEditada['horaInicio'].split(':')[0]), minute: int.parse(turmaEditada['horaInicio'].split(':')[1]));
        _horaTerminoAula = TimeOfDay(hour: int.parse(turmaEditada['horaTermino'].split(':')[0]), minute: int.parse(turmaEditada['horaTermino'].split(':')[1]));
      }
      _diasDaSemanaSelecionados = List<String>.from(turmaEditada['diasAula'] ?? []);
    } else {
      _nomeCursoController.clear(); _turmaController.clear(); _turnoSelecionado = 'Manhã';
      _dataInicio = null; _horaInicioAula = null; _horaTerminoAula = null;
      _diasDaSemanaSelecionados = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex']; 
    }

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateModal) {
            return AlertDialog(
              title: Text(turmaEditada == null ? 'Nova Turma' : 'Editar Turma'),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text("A Data de Término será calculada automaticamente após importação do PC/PO.", style: TextStyle(fontSize: 12, color: Colors.indigo, fontStyle: FontStyle.italic)),
                      const SizedBox(height: 10),
                      TextField(controller: _nomeCursoController, decoration: const InputDecoration(labelText: 'Nome do Curso', border: OutlineInputBorder())),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(flex: 2, child: TextField(controller: _turmaController, decoration: const InputDecoration(labelText: 'Turma (Ex: Turma 2)', border: OutlineInputBorder()))),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 1,
                            child: DropdownButtonFormField<String>(
                              value: _turnoSelecionado,
                              decoration: const InputDecoration(labelText: 'Turno', border: OutlineInputBorder()),
                              items: ['Manhã', 'Tarde', 'Noite'].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                              onChanged: (val) => setStateModal(() => _turnoSelecionado = val!),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 30),
                      
                      const Text("Dias e Horários da Turma:", style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      
                      Wrap(
                        spacing: 5.0,
                        children: _diasUteis.map((dia) {
                          return FilterChip(
                            label: Text(dia),
                            selected: _diasDaSemanaSelecionados.contains(dia),
                            onSelected: (bool valor) => setStateModal(() {
                              if (valor) _diasDaSemanaSelecionados.add(dia);
                              else _diasDaSemanaSelecionados.remove(dia);
                            }),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 15),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Column(
                            children: [
                              const Text("Data Início"),
                              OutlinedButton.icon(icon: const Icon(Icons.calendar_today, size: 16), label: Text(_formatarData(_dataInicio)), onPressed: () => _selecionarData(context, setStateModal)),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Column(
                            children: [
                              const Text("Hora Entrada"),
                              OutlinedButton.icon(icon: const Icon(Icons.schedule, size: 16), label: Text(_formatarHora(_horaInicioAula)), onPressed: () => _selecionarHora(context, true, setStateModal)),
                            ],
                          ),
                          Column(
                            children: [
                              const Text("Hora Saída"),
                              OutlinedButton.icon(icon: const Icon(Icons.schedule, size: 16), label: Text(_formatarHora(_horaTerminoAula)), onPressed: () => _selecionarHora(context, false, setStateModal)),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar', style: TextStyle(color: Colors.red))),
                ElevatedButton(
                  onPressed: () {
                    // Impede de salvar sem os dados essenciais para o cálculo matemático
                    if (_nomeCursoController.text.isEmpty || _turmaController.text.isEmpty || _dataInicio == null || _horaInicioAula == null || _horaTerminoAula == null || _diasDaSemanaSelecionados.isEmpty) return;
                    
                    setState(() {
                      if (turmaEditada == null) {
                        _controller.adicionarTurma(_nomeCursoController.text, _turmaController.text, _turnoSelecionado, _formatarData(_dataInicio), _formatarHora(_horaInicioAula), _formatarHora(_horaTerminoAula), _diasDaSemanaSelecionados);
                      } else {
                        _controller.atualizarTurma(turmaEditada['id'], _nomeCursoController.text, _turmaController.text, _turnoSelecionado, _formatarData(_dataInicio), _formatarHora(_horaInicioAula), _formatarHora(_horaTerminoAula), _diasDaSemanaSelecionados);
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
        title: const Text('Apagar Turma?'),
        content: const Text('Confirmar?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(onPressed: () { setState(() { _controller.removerTurma(id); }); Navigator.pop(context); }, child: const Text('Apagar')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final turmas = _controller.obterTurmas();

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Gestão de Turmas e Cronograma', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            
            Expanded(
              child: ListView.builder(
                itemCount: turmas.length,
                itemBuilder: (context, index) {
                  final turma = turmas[index];
                  bool pcpoImportado = turma['pcpoImportado'] ?? false;
                  String dias = (turma['diasAula'] as List).join(", ");

                  return Card(
                    elevation: 3,
                    margin: const EdgeInsets.only(bottom: 15),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        children: [
                          ListTile(
                            leading: const CircleAvatar(backgroundColor: Colors.indigo, child: Icon(Icons.school, color: Colors.white)),
                            title: Text("${turma['nomeCurso']} - ${turma['turma']}", style: const TextStyle(fontWeight: FontWeight.bold)),
                            // VISUALIZAÇÃO: Mostramos a data de término (seja o placeholder ou a data calculada)
                            subtitle: Text("Dias: $dias | Horário: ${turma['horaInicio'] ?? '--:--'} às ${turma['horaTermino'] ?? '--:--'}\nInício: ${turma['dataInicio']} | Término: ${turma['dataTermino']}"),
                            isThreeLine: true,
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _mostrarFormulario(turmaEditada: turma)),
                                IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _confirmarRemocao(turma['id'], turma['turma'])),
                              ],
                            ),
                          ),
                          const Divider(),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(pcpoImportado ? "Cronograma Gerado!" : "Aguardando Importação", style: TextStyle(color: pcpoImportado ? Colors.green : Colors.grey, fontWeight: FontWeight.bold)),
                                pcpoImportado 
                                ? const Text("Aulas distribuídas nas datas", style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic))
                                : ElevatedButton.icon(
                                    onPressed: () {
                                      setState(() { _controller.importarEDistribuirAutomaticamente(turma['id']); });
                                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cronograma Gerado! Verifique a Escala.'), backgroundColor: Colors.green));
                                    },
                                    icon: const Icon(Icons.auto_awesome, size: 18),
                                    label: const Text("Gerar Cronograma (PC/PO)"),
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
                                  ),
                              ],
                            ),
                          )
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
        label: const Text('Nova Turma'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
    );
  }
}