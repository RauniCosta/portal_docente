// lib/models/base_dados.dart

class BaseDeDadosVirtual {
  // Atualizamos os dados iniciais de exemplo para incluir os horários exatos
  static List<Map<String, dynamic>> professores = [
    {
      "id": "p1", 
      "nome": "Rauni Sergio Costa", 
      "email": "rauni@aluno.cps.sp.gov.br", 
      "perfil": "professor",
      "cargaHoraria": 40,
      "horaEntrada": "07:00", // Novo formato
      "horaSaida": "12:00"    // Novo formato
    },
    {
      "id": "p2", 
      "nome": "Mateus", 
      "email": "mateus@aluno.cps.sp.gov.br", 
      "perfil": "professor",
      "cargaHoraria": 20,
      "horaEntrada": "19:00",
      "horaSaida": "23:00"
    },
  ];

  static List<Map<String, dynamic>> turmas = [
    {
      "id": "t1", 
      "nomeCurso": "Técnico em Des. de Sistemas", 
      "turma": "Turma 2 - 2026", 
      "turno": "Manhã",
      "dataInicio": "02/02/2026",
      "dataTermino": "15/12/2026",
    },
  ];

  static List<Map<String, dynamic>> ucs = [];
  static List<Map<String, dynamic>> calendario = [];
}