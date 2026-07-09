// lib/views/tela_cadastros.dart
import 'package:flutter/material.dart';
import '../controllers/cadastro_controller.dart';

class TelaCadastros extends StatefulWidget {
  const TelaCadastros({super.key});

  @override
  State<TelaCadastros> createState() => _TelaCadastrosState();
}

class _TelaCadastrosState extends State<TelaCadastros> {
  final CadastroController _controller = CadastroController();

  // Controladores do Professor
  final _nomeProfController = TextEditingController();
  final _emailProfController = TextEditingController();
  final _cargaProfController = TextEditingController();
  final _disponibilidadeProfController = TextEditingController();
  
  // Controladores da Turma
  final _nomeCursoController = TextEditingController();
  final _turmaController = TextEditingController();
  final _dataInicioController = TextEditingController();
  final _dataTerminoController = TextEditingController();
  final _diasHorariosController = TextEditingController();
  String _turnoSelecionado = 'Manhã';

  void _acaoSalvarProfessor() {
    _controller.adicionarProfessor(
      _nomeProfController.text, 
      _emailProfController.text,
      _cargaProfController.text,
      _disponibilidadeProfController.text
    );
    setState(() {}); 
    _nomeProfController.clear();
    _emailProfController.clear();
    _cargaProfController.clear();
    _disponibilidadeProfController.clear();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Professor cadastrado com sucesso!')));
  }

  void _acaoSalvarTurma() {
    _controller.adicionarTurma(
      _nomeCursoController.text, 
      _turmaController.text, 
      _turnoSelecionado,
      _dataInicioController.text,
      _dataTerminoController.text,
      _diasHorariosController.text
    );
    setState(() {}); 
    _nomeCursoController.clear();
    _turmaController.clear();
    _dataInicioController.clear();
    _dataTerminoController.clear();
    _diasHorariosController.clear();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Turma cadastrada com sucesso!')));
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(tabs: [
            Tab(icon: Icon(Icons.person), text: "Professores"),
            Tab(icon: Icon(Icons.class_), text: "Turmas"),
          ]),
          Expanded(
            child: TabBarView(
              children: [
                // ==========================================
                // ABA 1: PROFESSORES
                // ==========================================
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      // Formulário envolvido num Scroll para não cortar o ecrã
                      Expanded(
                        flex: 1,
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              TextField(controller: _nomeProfController, decoration: const InputDecoration(labelText: 'Nome do Professor', border: OutlineInputBorder())),
                              const SizedBox(height: 10),
                              TextField(controller: _emailProfController, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder())),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(child: TextField(controller: _cargaProfController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Carga Horária (h/sem)', border: OutlineInputBorder()))),
                                  const SizedBox(width: 10),
                                  Expanded(flex: 2, child: TextField(controller: _disponibilidadeProfController, decoration: const InputDecoration(labelText: 'Disponibilidade (Ex: Seg/Qua Manhã)', border: OutlineInputBorder()))),
                                ],
                              ),
                              const SizedBox(height: 15),
                              ElevatedButton.icon(onPressed: _acaoSalvarProfessor, icon: const Icon(Icons.save), label: const Text('Salvar Professor'), style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 45))),
                            ],
                          ),
                        ),
                      ),
                      const Divider(height: 20),
                      // Lista de Professores Cadastrados
                      Expanded(
                        flex: 1,
                        child: ListView.builder(
                          itemCount: _controller.obterProfessores().length,
                          itemBuilder: (context, index) {
                            final prof = _controller.obterProfessores()[index];
                            return Card(
                              child: ListTile(
                                leading: const Icon(Icons.person), 
                                title: Text(prof['nome'], style: const TextStyle(fontWeight: FontWeight.bold)), 
                                subtitle: Text("${prof['email']}\nCarga: ${prof['cargaHoraria']}h | Disp: ${prof['disponibilidade']}"),
                                isThreeLine: true,
                              ),
                            );
                          },
                        ),
                      )
                    ],
                  ),
                ),

                // ==========================================
                // ABA 2: TURMAS
                // ==========================================
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Expanded(
                        flex: 1,
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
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
                                      onChanged: (val) => setState(() => _turnoSelecionado = val!),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(child: TextField(controller: _dataInicioController, decoration: const InputDecoration(labelText: 'Data Início', border: OutlineInputBorder(), prefixIcon: Icon(Icons.calendar_today, size: 18)))),
                                  const SizedBox(width: 10),
                                  Expanded(child: TextField(controller: _dataTerminoController, decoration: const InputDecoration(labelText: 'Data Término', border: OutlineInputBorder(), prefixIcon: Icon(Icons.event_busy, size: 18)))),
                                ],
                              ),
                              const SizedBox(height: 10),
                              TextField(controller: _diasHorariosController, decoration: const InputDecoration(labelText: 'Dias e Horários (Ex: Seg a Sex, 08h-12h)', border: OutlineInputBorder())),
                              const SizedBox(height: 15),
                              ElevatedButton.icon(onPressed: _acaoSalvarTurma, icon: const Icon(Icons.save), label: const Text('Salvar Turma'), style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 45))),
                            ],
                          ),
                        ),
                      ),
                      const Divider(height: 20),
                      // Lista de Turmas Cadastradas
                      Expanded(
                        flex: 1,
                        child: ListView.builder(
                          itemCount: _controller.obterTurmas().length,
                          itemBuilder: (context, index) {
                            final turma = _controller.obterTurmas()[index];
                            return Card(
                              child: ListTile(
                                leading: const Icon(Icons.school), 
                                title: Text("${turma['nomeCurso']} - ${turma['turma']}", style: const TextStyle(fontWeight: FontWeight.bold)), 
                                subtitle: Text("Turno: ${turma['turno']} | ${turma['diasHorarios']}\nPeríodo: ${turma['dataInicio']} a ${turma['dataTermino']}"),
                                isThreeLine: true,
                              ),
                            );
                          },
                        ),
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}