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
  DateTime? _dataTermino;

  // Função didática: Abre o calendário do telemóvel/browser
  Future<void> _selecionarData(BuildContext context, bool isInicio, void Function(void Function()) setStateModal) async {
    final DateTime? dataEscolhida = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (dataEscolhida != null) {
      setStateModal(() {
        if (isInicio) _dataInicio = dataEscolhida;
        else _dataTermino = dataEscolhida;
      });
    }
  }

  String _formatarData(DateTime? data) {
    if (data == null) return "Selecionar";
    return "${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}/${data.year}";
  }

  void _mostrarFormulario({Map<String, dynamic>? turmaEditada}) {
    if (turmaEditada != null) {
      _nomeCursoController.text = turmaEditada['nomeCurso'];
      _turmaController.text = turmaEditada['turma'];
      _turnoSelecionado = turmaEditada['turno'];
      
      // Converte a string "DD/MM/YYYY" de volta para DateTime
      final partesInicio = turmaEditada['dataInicio'].split('/');
      _dataInicio = DateTime(int.parse(partesInicio[2]), int.parse(partesInicio[1]), int.parse(partesInicio[0]));
      
      final partesFim = turmaEditada['dataTermino'].split('/');
      _dataTermino = DateTime(int.parse(partesFim[2]), int.parse(partesFim[1]), int.parse(partesFim[0]));
    } else {
      _nomeCursoController.clear();
      _turmaController.clear();
      _turnoSelecionado = 'Manhã';
      _dataInicio = null;
      _dataTermino = null;
    }

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateModal) {
            return AlertDialog(
              title: Text(turmaEditada == null ? 'Nova Turma' : 'Editar Turma'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(controller: _nomeCursoController, decoration: const InputDecoration(labelText: 'Nome do Curso', border: OutlineInputBorder())),
                    const SizedBox(height: 10),
                    TextField(controller: _turmaController, decoration: const InputDecoration(labelText: 'Turma (Ex: Turma 2)', border: OutlineInputBorder())),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: _turnoSelecionado,
                      decoration: const InputDecoration(labelText: 'Turno', border: OutlineInputBorder()),
                      items: ['Manhã', 'Tarde', 'Noite'].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                      onChanged: (val) => setStateModal(() => _turnoSelecionado = val!),
                    ),
                    const SizedBox(height: 15),
                    
                    const Text("Período do Curso:", style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Column(
                          children: [
                            const Text("Início"),
                            OutlinedButton.icon(icon: const Icon(Icons.calendar_today), label: Text(_formatarData(_dataInicio)), onPressed: () => _selecionarData(context, true, setStateModal)),
                          ],
                        ),
                        Column(
                          children: [
                            const Text("Término"),
                            OutlinedButton.icon(icon: const Icon(Icons.event_busy), label: Text(_formatarData(_dataTermino)), onPressed: () => _selecionarData(context, false, setStateModal)),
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
                    if (_nomeCursoController.text.isEmpty || _turmaController.text.isEmpty || _dataInicio == null || _dataTermino == null) return;
                    setState(() {
                      if (turmaEditada == null) _controller.adicionarTurma(_nomeCursoController.text, _turmaController.text, _turnoSelecionado, _formatarData(_dataInicio), _formatarData(_dataTermino));
                      else _controller.atualizarTurma(turmaEditada['id'], _nomeCursoController.text, _turmaController.text, _turnoSelecionado, _formatarData(_dataInicio), _formatarData(_dataTermino));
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
        content: Text('Atenção: Ao apagar $nome, todas as UCs associadas também serão removidas. Confirmar?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () { setState(() { _controller.removerTurma(id); }); Navigator.pop(context); },
            child: const Text('Apagar'),
          ),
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
            const Text('Gestão de Turmas e UCs', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            
            Expanded(
              child: turmas.isEmpty
                  ? const Center(child: Text("Nenhuma turma cadastrada."))
                  : ListView.builder(
                      itemCount: turmas.length,
                      itemBuilder: (context, index) {
                        final turma = turmas[index];
                        bool pcpoImportado = turma['pcpoImportado'] ?? false;
                        int qtdUcs = _controller.contarUcsDaTurma(turma['id']);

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
                                  subtitle: Text("Turno: ${turma['turno']}\nPeríodo: ${turma['dataInicio']} a ${turma['dataTermino']}"),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _mostrarFormulario(turmaEditada: turma)),
                                      IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _confirmarRemocao(turma['id'], turma['turma'])),
                                    ],
                                  ),
                                ),
                                const Divider(),
                                // A MÁGICA ACONTECE AQUI: O Botão de Importação integrado!
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(pcpoImportado ? "$qtdUcs UCs cadastradas" : "Nenhum PC/PO importado", style: TextStyle(color: pcpoImportado ? Colors.green : Colors.grey, fontWeight: FontWeight.bold)),
                                      pcpoImportado 
                                      ? OutlinedButton.icon(
                                          onPressed: () {}, // Futuro: Abrir lista de UCs
                                          icon: const Icon(Icons.list, size: 18),
                                          label: const Text("Ver UCs"),
                                        )
                                      : ElevatedButton.icon(
                                          onPressed: () {
                                            setState(() { _controller.simularImportacaoPCPO(turma['id']); });
                                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ficheiros importados e UCs geradas!'), backgroundColor: Colors.green));
                                          },
                                          icon: const Icon(Icons.upload_file, size: 18),
                                          label: const Text("Importar PC/PO"),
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