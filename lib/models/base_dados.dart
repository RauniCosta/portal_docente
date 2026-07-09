// lib/models/base_dados.dart

class BaseDeDadosVirtual {
  static List<Map<String, dynamic>> professores = [
    {
      "id": "p1", 
      "nome": "Rauni Sergio Costa (Manhã/Noite)", 
      "email": "rauni@escola.com", 
      "perfil": "professor",
      "cargaHoraria": 14.5, // Agora pode ter valores decimais (ex: 14h e 30m)
      "disponibilidade": {
        // NOVA ESTRUTURA: Agora é uma LISTA de horários [ {..}, {..} ]
        "Seg": [
          {"entrada": "07:00", "saida": "12:30"},
          {"entrada": "18:30", "saida": "22:30"}
        ],
        "Ter": [
          {"entrada": "07:30", "saida": "12:30"}
        ]
      }
    },
    {
      "id": "p2", 
      "nome": "Mateus Silva (Tarde)", 
      "email": "mateus@escola.com", 
      "perfil": "professor",
      "cargaHoraria": 4.5,
      "disponibilidade": {
        "Qua": [
          {"entrada": "13:30", "saida": "18:00"}
        ]
      }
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
      "horaInicio": "07:30",
      "horaTermino": "12:30", // NOVA VARIÁVEL
      "diasAula": ["Seg", "Ter", "Qua", "Qui", "Sex"], // NOVA VARIÁVEL
      "pcpoImportado": false
    },
  ];

  static List<Map<String, dynamic>> ucs = [];
  static List<Map<String, dynamic>> calendario = [];
}