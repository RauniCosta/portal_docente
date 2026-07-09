// lib/controllers/escala_controller.dart
import '../models/base_dados.dart';

class EscalaController {
  DateTime dataReferencia = DateTime(2026, 2, 2); 
  bool visaoMensal = false; 

  void avancarTempo() => dataReferencia = dataReferencia.add(Duration(days: visaoMensal ? 28 : 7));
  void voltarTempo() => dataReferencia = dataReferencia.subtract(Duration(days: visaoMensal ? 28 : 7));

  List<DateTime> obterDiasVisiveis() {
    int diasParaMostrar = visaoMensal ? 28 : 7;
    List<DateTime> dias = [];
    DateTime segundaFeira = dataReferencia.subtract(Duration(days: dataReferencia.weekday - 1));
    
    for (int i = 0; i < diasParaMostrar; i++) {
      DateTime dia = segundaFeira.add(Duration(days: i));
      if (dia.weekday >= 1 && dia.weekday <= 5) dias.add(dia);
    }
    return dias;
  }

  String formatarData(DateTime data) => "${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}/${data.year}";
  String formatarDiaMes(DateTime data) => "${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}";

  List<Map<String, dynamic>> obterTurmas() => BaseDeDadosVirtual.turmas;
  Map<String, dynamic>? obterTurma(String id) => BaseDeDadosVirtual.turmas.firstWhere((t) => t['id'] == id);
  List<Map<String, dynamic>> obterTodosProfessores() => BaseDeDadosVirtual.professores;
  List<Map<String, dynamic>> obterUcsPorTurma(String? turmaId) => turmaId == null ? [] : BaseDeDadosVirtual.ucs.where((uc) => uc['turmaId'] == turmaId).toList();

  Map<String, dynamic>? obterAulaNaData(String turmaId, String dataExata) {
    try {
      return BaseDeDadosVirtual.calendario.firstWhere((aula) => aula['turmaId'] == turmaId && aula['dataExata'] == dataExata);
    } catch (e) {
      return null;
    }
  }

  Map<String, double> progressoUC(String ucId) {
    if (ucId.isEmpty) return {'realizado': 0, 'a_realizar': 0, 'total': 0};
    final uc = BaseDeDadosVirtual.ucs.firstWhere((u) => u['id'] == ucId);
    double total = (uc['cargaHorariaTotal'] as int).toDouble();
    double realizado = 0;
    for (var aula in BaseDeDadosVirtual.calendario) {
      if (aula['ucId'] == ucId && aula['professorId'] != "A_DEFINIR") realizado += aula['blocos'];
    }
    return {'realizado': realizado, 'a_realizar': total - realizado, 'total': total};
  }

  // ==========================================
  // NOVIDADE: CÁLCULO DE CARGA DINÂMICO
  // ==========================================
  Map<String, double> progressoProfessor(String profId, List<DateTime> diasVisiveis) {
    if (profId.isEmpty) return {'realizado': 0, 'a_realizar': 0, 'total': 0};

    final prof = BaseDeDadosVirtual.professores.firstWhere((p) => p['id'] == profId);
    
    // Se for visão mensal, a carga total permitida é 4x a carga semanal.
    double totalPeriodo = prof['cargaHoraria'] * (visaoMensal ? 4.0 : 1.0); 
    
    // Transformamos as datas visíveis em texto para facilitar a procura
    List<String> datasFiltro = diasVisiveis.map((d) => formatarData(d)).toList();

    double realizadoNoPeriodo = 0;
    
    for (var aula in BaseDeDadosVirtual.calendario) {
      // SÓ SOMA SE a aula for deste professor E ocorrer dentro dos dias que estamos a ver no ecrã!
      if (aula['professorId'] == profId && datasFiltro.contains(aula['dataExata'])) {
        realizadoNoPeriodo += aula['blocos'];
      }
    }
    
    double aRealizar = totalPeriodo - realizadoNoPeriodo;
    if (aRealizar < 0) aRealizar = 0; 

    return {'realizado': realizadoNoPeriodo, 'a_realizar': aRealizar, 'total': totalPeriodo};
  }

  void alocarAula(String aulaId, String ucId, String professorId) {
    for (var i = 0; i < BaseDeDadosVirtual.calendario.length; i++) {
      if (BaseDeDadosVirtual.calendario[i]['id'] == aulaId) {
        BaseDeDadosVirtual.calendario[i]['ucId'] = ucId;
        BaseDeDadosVirtual.calendario[i]['professorId'] = professorId;
        BaseDeDadosVirtual.calendario[i]['status'] = "alocado";
        break;
      }
    }
  }

  void limparAlocacao(String aulaId) {
    for (var i = 0; i < BaseDeDadosVirtual.calendario.length; i++) {
      if (BaseDeDadosVirtual.calendario[i]['id'] == aulaId) {
        BaseDeDadosVirtual.calendario[i]['professorId'] = "A_DEFINIR";
        BaseDeDadosVirtual.calendario[i]['status'] = "pendente_professor";
        break;
      }
    }
  }

  String obterNomeProfessor(String id) {
    if (id == "A_DEFINIR") return "Falta Prof!";
    return BaseDeDadosVirtual.professores.firstWhere((p) => p['id'] == id, orElse: () => {"nome": "Desconhecido"})['nome'];
  }
  
  String obterNomeUC(String id) => BaseDeDadosVirtual.ucs.firstWhere((u) => u['id'] == id, orElse: () => {"nomeUC": "Sem UC"})['nomeUC'];
}