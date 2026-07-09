// lib/controllers/escala_controller.dart
import '../models/base_dados.dart';

class EscalaController {
  // Variável que guarda a segunda-feira da semana que estamos a ver no ecrã.
  // Como exemplo, fixamos para o início de Julho de 2026 (baseado no teu contexto).
  DateTime dataReferenciaSemana = DateTime(2026, 7, 6); 

  // --- NAVEGAÇÃO DE DATAS ---
  void avancarSemana() => dataReferenciaSemana = dataReferenciaSemana.add(const Duration(days: 7));
  void voltarSemana() => dataReferenciaSemana = dataReferenciaSemana.subtract(const Duration(days: 7));

  // Retorna os 5 dias úteis (Segunda a Sexta) da semana atual
  List<DateTime> obterDiasDaSemanaAtual() {
    return List.generate(5, (index) => dataReferenciaSemana.add(Duration(days: index)));
  }

  // Formata a data para ficar bonita no ecrã (Ex: 13/07/2026)
  String formatarData(DateTime data) {
    String dia = data.day.toString().padLeft(2, '0');
    String mes = data.month.toString().padLeft(2, '0');
    return "$dia/$mes/${data.year}";
  }

  // Formata apenas dia e mês (Ex: 13/07) para caber no Grid
  String formatarDiaMes(DateTime data) {
    String dia = data.day.toString().padLeft(2, '0');
    String mes = data.month.toString().padLeft(2, '0');
    return "$dia/$mes";
  }

  // --- FUNÇÕES EXISTENTES ATUALIZADAS PARA DATAS EXATAS ---
  List<Map<String, dynamic>> obterTurmas() => BaseDeDadosVirtual.turmas;
  Map<String, dynamic>? obterTurma(String turmaId) => BaseDeDadosVirtual.turmas.firstWhere((t) => t['id'] == turmaId);
  List<Map<String, dynamic>> obterProfessoresPorTurno(String turno) => BaseDeDadosVirtual.professores.where((p) => (p['turnosDisponiveis'] ?? []).contains(turno)).toList();
  List<Map<String, dynamic>> obterUcsPorTurma(String? turmaId) => turmaId == null ? [] : BaseDeDadosVirtual.ucs.where((uc) => uc['turmaId'] == turmaId).toList();

  // Agora procura pela data exata (Ex: "13/07/2026")
  Map<String, dynamic>? obterAulaNaData(String turmaId, String dataExata) {
    try {
      return BaseDeDadosVirtual.calendario.firstWhere((aula) => aula['turmaId'] == turmaId && aula['dataExata'] == dataExata);
    } catch (e) {
      return null;
    }
  }

  bool ucTemCargaDisponivel(String ucId, int blocosDesejados) {
    final uc = BaseDeDadosVirtual.ucs.firstWhere((u) => u['id'] == ucId);
    return (uc['cargaRealizada'] + blocosDesejados) <= uc['cargaHorariaTotal'];
  }

  // --- A MÁGICA DO AGENDAMENTO ---
  String registrarAula({
    required String turmaId, required String ucId, required String professorId,
    required DateTime data, required int blocosHoras, required bool repetirAtePreencher
  }) {
    String dataString = formatarData(data);
    
    // Se for só um dia:
    if (!repetirAtePreencher) {
      if (obterAulaNaData(turmaId, dataString) != null) return "Erro: Já existe aula neste dia.";
      if (!ucTemCargaDisponivel(ucId, blocosHoras)) return "Erro: UC sem carga horária suficiente.";
      _salvarAulaNaBase(turmaId, ucId, professorId, dataString, blocosHoras);
      return "Sucesso: Aula agendada para $dataString!";
    } 
    
    // Se for para repetir até preencher (O "Todo o período"):
    else {
      int aulasAgendadas = 0;
      DateTime dataAtual = data;
      
      // O ciclo repete-se enquanto houver carga disponível (vai saltando de 7 em 7 dias)
      while (ucTemCargaDisponivel(ucId, blocosHoras)) {
        String dataFoco = formatarData(dataAtual);
        
        // Só agenda se o dia estiver livre
        if (obterAulaNaData(turmaId, dataFoco) == null) {
          _salvarAulaNaBase(turmaId, ucId, professorId, dataFoco, blocosHoras);
          aulasAgendadas++;
        }
        
        // Salta para a próxima semana no mesmo dia
        dataAtual = dataAtual.add(const Duration(days: 7)); 
      }
      return "Sucesso: $aulasAgendadas aulas agendadas automaticamente até preencher a UC!";
    }
  }

  void _salvarAulaNaBase(String turmaId, String ucId, String profId, String dataString, int blocos) {
    BaseDeDadosVirtual.calendario.add({
      "id": "cal_${BaseDeDadosVirtual.calendario.length + 1}",
      "turmaId": turmaId, "ucId": ucId, "professorId": profId,
      "dataExata": dataString, "blocos": blocos,
    });
    for (var i = 0; i < BaseDeDadosVirtual.ucs.length; i++) {
      if (BaseDeDadosVirtual.ucs[i]['id'] == ucId) {
        BaseDeDadosVirtual.ucs[i]['cargaRealizada'] += blocos;
        break;
      }
    }
  }

  String obterNomeProfessor(String id) => BaseDeDadosVirtual.professores.firstWhere((p) => p['id'] == id, orElse: () => {"nome": "Desconhecido"})['nome'];
  String obterNomeUC(String id) => BaseDeDadosVirtual.ucs.firstWhere((u) => u['id'] == id, orElse: () => {"nomeUC": "Desconhecida"})['nomeUC'];
}