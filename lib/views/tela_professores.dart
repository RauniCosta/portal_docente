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
  
  // Agora é uma Lista de Mapas de Horários para cada dia!
  Map<String, List<Map<String, TimeOfDay>>> _dispDiaria = {};
  final List<String> _diasUteis = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex'];

  Future<void> _selecionarHora(BuildContext context, String dia, int indexBloco, bool isEntrada, void Function(void Function()) setStateModal) async {
    final horaAtual = isEntrada 
        ? _dispDiaria[dia]![indexBloco]['entrada']! 
        : _dispDiaria[dia]![indexBloco]['saida']!;

    final TimeOfDay? horaEscolhida = await showTimePicker(
      context: context, 
      initialTime: horaAtual,
      builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true), child: child!),
    );

    if (horaEscolhida != null) {
      setStateModal(() {
        if (isEntrada) _dispDiaria[dia]![indexBloco]['entrada'] = horaEscolhida;
        else _dispDiaria[dia]![indexBloco]['saida'] = horaEscolhida;
      });
    }
  }

  String _formatarHora(TimeOfDay? hora) {
    if (hora == null) return "--:--";
    return "${hora.hour.toString().padLeft(2, '0')}:${hora.minute.toString().padLeft(2, '0')}";
  }

  void _mostrarFormulario({Map<String, dynamic>? professorEditado}) {
    _dispDiaria.clear();
    
    if (professorEditado != null) {
      _nomeController.text = professorEditado['nome'];
      _emailController.text = professorEditado['email'];
      
      Map<String, dynamic> dispBanco = professorEditado['disponibilidade'] ?? {};
      dispBanco.forEach((dia, listaDeBlocos) {
        _dispDiaria[dia] = [];
        for (var bloco in listaDeBlocos) {
          _dispDiaria[dia]!.add({
            'entrada': TimeOfDay(hour: int.parse(bloco['entrada'].split(':')[0]), minute: int.parse(bloco['entrada'].split(':')[1])),
            'saida': TimeOfDay(hour: int.parse(bloco['saida'].split(':')[0]), minute: int.parse(bloco['saida'].split(':')[1])),
          });
        }
      });
    } else {
      _nomeController.clear(); 
      _emailController.clear();
    }

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateModal) {
            return AlertDialog(
              title: Text(professorEditado == null ? 'Novo Professor' : 'Editar Professor'),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // O Campo de Carga Horária Manual Desapareceu! 
                      const Text("O sistema calculará a Carga Horária automaticamente.", style: TextStyle(color: Colors.green, fontStyle: FontStyle.italic, fontSize: 12)),
                      const SizedBox(height: 10),
                      TextField(controller: _nomeController, decoration: const InputDecoration(labelText: 'Nome', border: OutlineInputBorder())),
                      const SizedBox(height: 10),
                      TextField(controller: _emailController, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder())),
                      const Divider(height: 30),
                      
                      const Text("Disponibilidade por Dia:", style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      
                      // LISTA DINÂMICA DE DIAS E BLOCOS
                      ..._diasUteis.map((dia) {
                        bool ativo = _dispDiaria.containsKey(dia);
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CheckboxListTile(
                              title: Text(dia, style: const TextStyle(fontWeight: FontWeight.bold)),
                              value: ativo,
                              activeColor: Colors.blueAccent,
                              onChanged: (bool? marcado) {
                                setStateModal(() {
                                  if (marcado == true) {
                                    // Adiciona o primeiro bloco padrão
                                    _dispDiaria[dia] = [{'entrada': const TimeOfDay(hour: 7, minute: 30), 'saida': const TimeOfDay(hour: 12, minute: 0)}];
                                  } else {
                                    _dispDiaria.remove(dia);
                                  }
                                });
                              },
                            ),
                            if (ativo) ...[
                              // Gera uma linha para cada bloco de horário deste dia
                              for (int i = 0; i < _dispDiaria[dia]!.length; i++) 
                                Padding(
                                  padding: const EdgeInsets.only(left: 16.0, bottom: 5.0, right: 16.0),
                                  child: Row(
                                    children: [
                                      Expanded(child: OutlinedButton.icon(icon: const Icon(Icons.login, size: 16), label: Text(_formatarHora(_dispDiaria[dia]![i]['entrada'])), onPressed: () => _selecionarHora(context, dia, i, true, setStateModal))),
                                      const SizedBox(width: 5),
                                      Expanded(child: OutlinedButton.icon(icon: const Icon(Icons.logout, size: 16), label: Text(_formatarHora(_dispDiaria[dia]![i]['saida'])), onPressed: () => _selecionarHora(context, dia, i, false, setStateModal))),
                                      // Botão de remover este bloco específico
                                      IconButton(
                                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                                        onPressed: () {
                                          setStateModal(() {
                                            if (_dispDiaria[dia]!.length > 1) {
                                              _dispDiaria[dia]!.removeAt(i);
                                            } else {
                                              _dispDiaria.remove(dia); // Se remover o último, desmarca o dia
                                            }
                                          });
                                        },
                                      )
                                    ],
                                  ),
                                ),
                              // Botão para adicionar um novo bloco no mesmo dia
                              Padding(
                                padding: const EdgeInsets.only(left: 16.0, bottom: 10.0),
                                child: TextButton.icon(
                                  icon: const Icon(Icons.add, size: 16),
                                  label: const Text("Adicionar outro horário"),
                                  onPressed: () {
                                    setStateModal(() {
                                      _dispDiaria[dia]!.add({'entrada': const TimeOfDay(hour: 18, minute: 30), 'saida': const TimeOfDay(hour: 22, minute: 30)});
                                    });
                                  },
                                ),
                              )
                            ]
                          ],
                        );
                      }).toList(),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar', style: TextStyle(color: Colors.red))),
                ElevatedButton(
                  onPressed: () {
                    // Prepara os dados formatados
                    Map<String, dynamic> disponibilidadeString = {};
                    _dispDiaria.forEach((dia, listaDeBlocos) {
                      disponibilidadeString[dia] = [];
                      for (var bloco in listaDeBlocos) {
                        disponibilidadeString[dia].add({
                          "entrada": _formatarHora(bloco['entrada']),
                          "saida": _formatarHora(bloco['saida'])
                        });
                      }
                    });

                    setState(() {
                      if (professorEditado == null) _controller.adicionarProfessor(_nomeController.text, _emailController.text, disponibilidadeString);
                      else _controller.atualizarProfessor(professorEditado['id'], _nomeController.text, _emailController.text, disponibilidadeString);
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
              child: ListView.builder(
                itemCount: professores.length,
                itemBuilder: (context, index) {
                  final prof = professores[index];
                  Map<String, dynamic> disp = prof['disponibilidade'];
                  
                  // Formatar texto para mostrar múltiplos blocos no cartão visual
                  String textoDisp = disp.entries.map((e) {
                    List blocos = e.value;
                    String horas = blocos.map((b) => "${b['entrada']} às ${b['saida']}").join(" | ");
                    return "${e.key}: $horas";
                  }).join("\n");

                  return Card(
                    elevation: 2,
                    child: ListTile(
                      leading: const CircleAvatar(child: Icon(Icons.person)),
                      title: Text(prof['nome'], style: const TextStyle(fontWeight: FontWeight.bold)),
                      // A Carga Horária agora aparece com as horas e minutos formatados!
                      subtitle: Text("Carga Total: ${prof['cargaHoraria'].toStringAsFixed(1)}h\n\nDisponibilidade:\n$textoDisp"),
                      isThreeLine: true,
                      trailing: IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _mostrarFormulario(professorEditado: prof)),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _mostrarFormulario(), icon: const Icon(Icons.add), label: const Text('Novo Professor'),
      ),
    );
  }
}