// lib/controllers/professor_controller.dart
import '../models/base_dados.dart';

class ProfessorController {
  
  List<Map<String, dynamic>> obterProfessores() => BaseDeDadosVirtual.professores;

  // --- NOVA FUNÇÃO: Calcula a carga horária baseada nos blocos de tempo ---
  double calcularCargaHorariaTotal(Map<String, dynamic> disponibilidade) {
    int totalMinutos = 0;
    
    // Percorre todos os dias e todos os blocos de horário
    for (var blocosDoDia in disponibilidade.values) {
      for (var bloco in (blocosDoDia as List)) {
        final ent = bloco['entrada'].split(':');
        final sai = bloco['saida'].split(':');
        
        final minutosEntrada = (int.parse(ent[0]) * 60) + int.parse(ent[1]);
        final minutosSaida = (int.parse(sai[0]) * 60) + int.parse(sai[1]);
        
        int diff = minutosSaida - minutosEntrada;
        if (diff < 0) diff += 24 * 60; // Caso a aula passe da meia-noite (raro, mas protegido)
        
        totalMinutos += diff;
      }
    }
    
    // Converte minutos para horas decimais (ex: 90 min = 1.5 horas)
    return totalMinutos / 60.0; 
  }

  // Removemos a carga manual, agora o sistema calcula!
  void adicionarProfessor(String nome, String email, Map<String, dynamic> disponibilidade) {
    double cargaCalculada = calcularCargaHorariaTotal(disponibilidade);

    BaseDeDadosVirtual.professores.add({
      "id": "p${DateTime.now().millisecondsSinceEpoch}", 
      "nome": nome, "email": email, "perfil": "professor",
      "cargaHoraria": cargaCalculada, 
      "disponibilidade": disponibilidade
    });
  }

  void atualizarProfessor(String id, String nome, String email, Map<String, dynamic> disponibilidade) {
    double cargaCalculada = calcularCargaHorariaTotal(disponibilidade);

    for (var i = 0; i < BaseDeDadosVirtual.professores.length; i++) {
      if (BaseDeDadosVirtual.professores[i]['id'] == id) {
        BaseDeDadosVirtual.professores[i]['nome'] = nome;
        BaseDeDadosVirtual.professores[i]['email'] = email;
        BaseDeDadosVirtual.professores[i]['cargaHoraria'] = cargaCalculada;
        BaseDeDadosVirtual.professores[i]['disponibilidade'] = disponibilidade;
        break; 
      }
    }
  }

  void removerProfessor(String id) => BaseDeDadosVirtual.professores.removeWhere((prof) => prof['id'] == id);
}