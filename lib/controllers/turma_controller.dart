// lib/controllers/turma_controller.dart
import '../models/base_dados.dart';

class TurmaController {
  
  List<Map<String, dynamic>> obterTurmas() => BaseDeDadosVirtual.turmas;

  // REMOVIDO o parâmetro "termino". O sistema vai calcular depois!
  void adicionarTurma(String curso, String nomeTurma, String turno, String inicio, String horaInicio, String horaTermino, List<String> diasAula) {
    BaseDeDadosVirtual.turmas.add({
      "id": "t${DateTime.now().millisecondsSinceEpoch}",
      "nomeCurso": curso, "turma": nomeTurma, "turno": turno,
      "dataInicio": inicio, 
      "dataTermino": "Aguardando PC/PO...", // <- Começa como indefinido
      "horaInicio": horaInicio, "horaTermino": horaTermino,
      "diasAula": diasAula, "pcpoImportado": false
    });
  }

  void atualizarTurma(String id, String curso, String nomeTurma, String turno, String inicio, String horaInicio, String horaTermino, List<String> diasAula) {
    for (var i = 0; i < BaseDeDadosVirtual.turmas.length; i++) {
      if (BaseDeDadosVirtual.turmas[i]['id'] == id) {
        BaseDeDadosVirtual.turmas[i]['nomeCurso'] = curso; 
        BaseDeDadosVirtual.turmas[i]['turma'] = nomeTurma;
        BaseDeDadosVirtual.turmas[i]['turno'] = turno; 
        BaseDeDadosVirtual.turmas[i]['dataInicio'] = inicio;
        // Não mexemos na dataTermino aqui para não estragar o cálculo
        BaseDeDadosVirtual.turmas[i]['horaInicio'] = horaInicio;
        BaseDeDadosVirtual.turmas[i]['horaTermino'] = horaTermino; 
        BaseDeDadosVirtual.turmas[i]['diasAula'] = diasAula;
        break;
      }
    }
  }

  void removerTurma(String id) {
    BaseDeDadosVirtual.turmas.removeWhere((t) => t['id'] == id);
    BaseDeDadosVirtual.ucs.removeWhere((uc) => uc['turmaId'] == id);
    BaseDeDadosVirtual.calendario.removeWhere((cal) => cal['turmaId'] == id); // Limpa o calendário se apagar turma
  }

  // ==========================================
  // O NOVO MOTOR: CALCULA O TÉRMINO SOZINHO
  // ==========================================
  void importarEDistribuirAutomaticamente(String turmaId) {
    final turma = BaseDeDadosVirtual.turmas.firstWhere((t) => t['id'] == turmaId);
    
    // 1. Simulação da leitura do PC/PO
    List<Map<String, dynamic>> ucsLidas = [
      {"id": "uc_${turmaId}_ia", "turmaId": turmaId, "nomeUC": "Inteligência Artificial", "cargaHorariaTotal": 20, "cargaRealizada": 0},
      {"id": "uc_${turmaId}_bd", "turmaId": turmaId, "nomeUC": "Servidores de BD", "cargaHorariaTotal": 84, "cargaRealizada": 0},
    ];
    BaseDeDadosVirtual.ucs.addAll(ucsLidas);

    // 2. Converter horas da turma para facilitar (Ex: 19:00 às 22:30 = 3.5 horas por dia)
    final hInicio = turma['horaInicio'].split(':');
    final hFim = turma['horaTermino'].split(':');
    double horasPorDia = (int.parse(hFim[0]) - int.parse(hInicio[0])) + ((int.parse(hFim[1]) - int.parse(hInicio[1])) / 60);

    // 3. Preparar a "Viagem no Tempo"
    final partesInicio = turma['dataInicio'].split('/');
    DateTime dataAtualDaSimulacao = DateTime(int.parse(partesInicio[2]), int.parse(partesInicio[1]), int.parse(partesInicio[0]));
    
    List<String> diasDaTurma = List<String>.from(turma['diasAula'] ?? []);
    Map<int, String> tradutorDias = {1: 'Seg', 2: 'Ter', 3: 'Qua', 4: 'Qui', 5: 'Sex', 6: 'Sab', 7: 'Dom'};
    DateTime dataTerminoCalculada = dataAtualDaSimulacao; // Guarda o último dia de aula

    // 4. O Ciclo de Distribuição
    for (var uc in ucsLidas) {
      double cargaPendenteParaAgendar = (uc['cargaHorariaTotal'] as int).toDouble();

      while (cargaPendenteParaAgendar > 0) {
        String diaDaSemanaAtual = tradutorDias[dataAtualDaSimulacao.weekday]!;

        if (diasDaTurma.contains(diaDaSemanaAtual)) {
          // Garante que não agenda mais horas num dia do que aquelas que faltam para acabar a UC
          double horasParaHoje = (cargaPendenteParaAgendar >= horasPorDia) ? horasPorDia : cargaPendenteParaAgendar;
          
          String dataFormatada = "${dataAtualDaSimulacao.day.toString().padLeft(2,'0')}/${dataAtualDaSimulacao.month.toString().padLeft(2,'0')}/${dataAtualDaSimulacao.year}";

          BaseDeDadosVirtual.calendario.add({
            "id": "cal_${BaseDeDadosVirtual.calendario.length + 1}",
            "turmaId": turmaId, "ucId": uc['id'], "professorId": "A_DEFINIR", 
            "dataExata": dataFormatada, "diaSemana": diaDaSemanaAtual, 
            "blocos": horasParaHoje, // Pode ser 3.5, 4.0, etc.
            "status": "pendente_professor"
          });

          cargaPendenteParaAgendar -= horasParaHoje;
          dataTerminoCalculada = dataAtualDaSimulacao; // Atualiza sempre que agenda uma aula!
        }
        
        dataAtualDaSimulacao = dataAtualDaSimulacao.add(const Duration(days: 1));
      }
    }

    // 5. O GRANDE FINAL: Guardar a Data de Término e o Status!
    turma['pcpoImportado'] = true;
    turma['dataTermino'] = "${dataTerminoCalculada.day.toString().padLeft(2,'0')}/${dataTerminoCalculada.month.toString().padLeft(2,'0')}/${dataTerminoCalculada.year}";
  }

  int contarUcsDaTurma(String turmaId) => BaseDeDadosVirtual.ucs.where((uc) => uc['turmaId'] == turmaId).length;
}