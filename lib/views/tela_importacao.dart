// lib/views/tela_importacao.dart
import 'package:flutter/material.dart';
import '../controllers/uc_controller.dart';

class TelaImportacao extends StatefulWidget {
  const TelaImportacao({super.key});

  @override
  State<TelaImportacao> createState() => _TelaImportacaoState();
}

class _TelaImportacaoState extends State<TelaImportacao> {
  // Chamamos o nosso novo Controlador
  final UcController _controller = UcController();
  
  String? _turmaSelecionadaId; // Guarda o ID da turma que o utilizador escolheu no menu

  void _acaoImportarFicheiros() {
    if (_turmaSelecionadaId != null) {
      // Pedimos ao cérebro (Controller) para fazer a importação simulada
      _controller.simularImportacaoPCPO(_turmaSelecionadaId!);
      
      // Atualizamos o ecrã para ver as novas UCs na lista
      setState(() {});
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ficheiros PC/PO processados e UCs criadas com sucesso!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, selecione uma turma primeiro.'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Vamos buscar a lista de turmas para colocar no menu Dropdown
    final turmas = _controller.obterTodasTurmas();
    // Vamos buscar as UCs da turma que está selecionada agora
    final ucsDaTurma = _controller.obterUcsPorTurma(_turmaSelecionadaId);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Importação de Ficheiros PC e PO', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          const Text('Selecione a turma para a qual deseja importar os dados dos ficheiros PDF/CSV.'),
          const SizedBox(height: 20),
          
          // 1. Menu de Seleção de Turma (Dropdown)
          DropdownButtonFormField<String>(
            decoration: const InputDecoration(labelText: 'Selecione a Turma', border: OutlineInputBorder()),
            value: _turmaSelecionadaId,
            items: turmas.map((turma) {
              return DropdownMenuItem<String>(
                value: turma['id'],
                child: Text("${turma['nomeCurso']} - ${turma['turma']}"),
              );
            }).toList(),
            onChanged: (novoValor) {
              setState(() {
                _turmaSelecionadaId = novoValor;
              });
            },
          ),
          
          const SizedBox(height: 20),
          
          // 2. Botão de Importação Simulada
          Center(
            child: ElevatedButton.icon(
              onPressed: _acaoImportarFicheiros,
              icon: const Icon(Icons.upload_file),
              label: const Text('Simular Upload e Leitura do PC/PO'),
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15)),
            ),
          ),
          
          const Divider(height: 40, thickness: 2),
          const Text('Unidades Curriculares (UCs) Vinculadas:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 10),
          
          // 3. Lista de UCs geradas
          Expanded(
            child: ucsDaTurma.isEmpty
                ? const Center(child: Text('Nenhuma UC importada para esta turma ainda.'))
                : ListView.builder(
                    itemCount: ucsDaTurma.length,
                    itemBuilder: (context, index) {
                      final uc = ucsDaTurma[index];
                      return Card(
                        elevation: 2,
                        child: ListTile(
                          leading: const Icon(Icons.book, color: Colors.blueAccent),
                          title: Text(uc['nomeUC'], style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('Carga Horária Total: ${uc['cargaHorariaTotal']}h'),
                          trailing: const Icon(Icons.check_circle, color: Colors.green),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}