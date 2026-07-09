// lib/controllers/uc_controller.dart
import '../models/base_dados.dart';

class UcController {
  
  // Função que simula a leitura mágica dos teus PDFs e CSVs
  void simularImportacaoPCPO(String turmaId) {
    // Dados reais retirados dos teus ficheiros de exemplo!
    List<Map<String, dynamic>> ucsLidasDoFicheiro = [
      {"id": "uc_ia_1", "turmaId": turmaId, "nomeUC": "Inteligência Artificial: conceitos e práticas", "cargaHorariaTotal": 20, "cargaRealizada": 0},
      {"id": "uc_ds_4", "turmaId": turmaId, "nomeUC": "UC4 - Administrar Servidores de BD", "cargaHorariaTotal": 84, "cargaRealizada": 0},
      {"id": "uc_ds_13", "turmaId": turmaId, "nomeUC": "UC13 - Programar App Mobile", "cargaHorariaTotal": 108, "cargaRealizada": 0},
      {"id": "uc_ds_14", "turmaId": turmaId, "nomeUC": "UC14 - Executar Testes Mobile", "cargaHorariaTotal": 60, "cargaRealizada": 0},
    ];

    // Adicionamos as UCs lidas à nossa base de dados geral
    BaseDeDadosVirtual.ucs.addAll(ucsLidasDoFicheiro);
  }

  // Função para a View saber quais são as turmas disponíveis para selecionar
  List<Map<String, dynamic>> obterTodasTurmas() {
    return BaseDeDadosVirtual.turmas;
  }

  // Função para a View mostrar apenas as UCs da turma selecionada
  List<Map<String, dynamic>> obterUcsPorTurma(String? turmaId) {
    if (turmaId == null) return [];
    // O comando "where" filtra a lista para mostrar só o que queremos
    return BaseDeDadosVirtual.ucs.where((uc) => uc['turmaId'] == turmaId).toList();
  }
}