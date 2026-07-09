// lib/controllers/professor_controller.dart
import '../models/base_dados.dart';

class ProfessorController {
  
  List<Map<String, dynamic>> obterProfessores() {
    return BaseDeDadosVirtual.professores;
  }

  // A função agora recebe a hora de entrada e saída
  void adicionarProfessor(String nome, String email, int carga, String entrada, String saida) {
    BaseDeDadosVirtual.professores.add({
      "id": "p${DateTime.now().millisecondsSinceEpoch}", 
      "nome": nome,
      "email": email,
      "perfil": "professor",
      "cargaHoraria": carga,
      "horaEntrada": entrada,
      "horaSaida": saida
    });
  }

  // A função de atualização também foi adaptada
  void atualizarProfessor(String id, String nome, String email, int carga, String entrada, String saida) {
    for (var i = 0; i < BaseDeDadosVirtual.professores.length; i++) {
      if (BaseDeDadosVirtual.professores[i]['id'] == id) {
        BaseDeDadosVirtual.professores[i]['nome'] = nome;
        BaseDeDadosVirtual.professores[i]['email'] = email;
        BaseDeDadosVirtual.professores[i]['cargaHoraria'] = carga;
        BaseDeDadosVirtual.professores[i]['horaEntrada'] = entrada;
        BaseDeDadosVirtual.professores[i]['horaSaida'] = saida;
        break; 
      }
    }
  }

  void removerProfessor(String id) {
    BaseDeDadosVirtual.professores.removeWhere((prof) => prof['id'] == id);
  }
}