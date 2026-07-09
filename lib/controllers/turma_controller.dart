// lib/controllers/turma_controller.dart
import '../models/base_dados.dart';

class TurmaController {
  
  // LER
  List<Map<String, dynamic>> obterTurmas() => BaseDeDadosVirtual.turmas;

  // CRIAR
  void adicionarTurma(String curso, String nomeTurma, String turno, String inicio, String termino) {
    BaseDeDadosVirtual.turmas.add({
      "id": "t${DateTime.now().millisecondsSinceEpoch}",
      "nomeCurso": curso,
      "turma": nomeTurma,
      "turno": turno,
      "dataInicio": inicio,
      "dataTermino": termino,
      "pcpoImportado": false // Flag para sabermos se já importámos os ficheiros
    });
  }

  // ATUALIZAR
  void atualizarTurma(String id, String curso, String nomeTurma, String turno, String inicio, String termino) {
    for (var i = 0; i < BaseDeDadosVirtual.turmas.length; i++) {
      if (BaseDeDadosVirtual.turmas[i]['id'] == id) {
        BaseDeDadosVirtual.turmas[i]['nomeCurso'] = curso;
        BaseDeDadosVirtual.turmas[i]['turma'] = nomeTurma;
        BaseDeDadosVirtual.turmas[i]['turno'] = turno;
        BaseDeDadosVirtual.turmas[i]['dataInicio'] = inicio;
        BaseDeDadosVirtual.turmas[i]['dataTermino'] = termino;
        break;
      }
    }
  }

  // APAGAR (Com efeito cascata!)
  void removerTurma(String id) {
    BaseDeDadosVirtual.turmas.removeWhere((t) => t['id'] == id);
    // Se apagamos a turma, temos de apagar as UCs que pertenciam a ela:
    BaseDeDadosVirtual.ucs.removeWhere((uc) => uc['turmaId'] == id);
  }

  // ==========================================
  // NOVA INTEGRAÇÃO: IMPORTAR PC/PO
  // ==========================================
  void simularImportacaoPCPO(String turmaId) {
    // 1. Atualizar o status da turma
    for (var t in BaseDeDadosVirtual.turmas) {
      if (t['id'] == turmaId) t['pcpoImportado'] = true;
    }

    // 2. Gerar as UCs vinculadas a esta turma específica
    List<Map<String, dynamic>> ucsLidas = [
      {"id": "uc_${turmaId}_ia", "turmaId": turmaId, "nomeUC": "Inteligência Artificial: conceitos e práticas", "cargaHorariaTotal": 20, "cargaRealizada": 0},
      {"id": "uc_${turmaId}_bd", "turmaId": turmaId, "nomeUC": "UC4 - Administrar Servidores de BD", "cargaHorariaTotal": 84, "cargaRealizada": 0},
      {"id": "uc_${turmaId}_mob", "turmaId": turmaId, "nomeUC": "UC13 - Programar App Mobile", "cargaHorariaTotal": 108, "cargaRealizada": 0},
    ];

    BaseDeDadosVirtual.ucs.addAll(ucsLidas);
  }

  // Para a View mostrar quantas UCs a turma já tem
  int contarUcsDaTurma(String turmaId) {
    return BaseDeDadosVirtual.ucs.where((uc) => uc['turmaId'] == turmaId).length;
  }
}