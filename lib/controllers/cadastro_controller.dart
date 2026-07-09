// lib/controllers/cadastro_controller.dart
import '../models/base_dados.dart';

class CadastroController {
  
  // Função atualizada para processar o professor com a sua escala
  void adicionarProfessor(String nome, String email, String carga, String disponibilidade) {
    if (nome.isNotEmpty && email.isNotEmpty) {
      BaseDeDadosVirtual.professores.add({
        "id": "p${BaseDeDadosVirtual.professores.length + 1}",
        "nome": nome,
        "email": email,
        "perfil": "professor",
        "cargaHoraria": int.tryParse(carga) ?? 0, // Transforma o texto em número
        "disponibilidade": disponibilidade
      });
    }
  }

  // Função atualizada para processar a turma com datas e horários
  void adicionarTurma(String nomeCurso, String turma, String turno, String inicio, String termino, String diasHorarios) {
    if (nomeCurso.isNotEmpty && turma.isNotEmpty) {
      BaseDeDadosVirtual.turmas.add({
        "id": "t${BaseDeDadosVirtual.turmas.length + 1}",
        "nomeCurso": nomeCurso,
        "turma": turma,
        "turno": turno,
        "dataInicio": inicio,
        "dataTermino": termino,
        "diasHorarios": diasHorarios
      });
    }
  }

  List<Map<String, dynamic>> obterProfessores() => BaseDeDadosVirtual.professores;
  List<Map<String, dynamic>> obterTurmas() => BaseDeDadosVirtual.turmas;
}