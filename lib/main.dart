// lib/main.dart
import 'package:flutter/material.dart';
import 'views/tela_professores.dart';
import 'views/tela_turmas.dart'; // <- O nosso novo import!
import 'views/tela_escala.dart'; 

void main() {
  runApp(const PortalDocenteApp());
}

class PortalDocenteApp extends StatelessWidget {
  const PortalDocenteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Portal Docente',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueAccent),
        useMaterial3: true,
      ),
      home: const MenuPrincipal(), 
    );
  }
}

class MenuPrincipal extends StatefulWidget {
  const MenuPrincipal({super.key});

  @override
  State<MenuPrincipal> createState() => _MenuPrincipalState();
}

class _MenuPrincipalState extends State<MenuPrincipal> {
  int _indiceSelecionado = 0;

  final List<Widget> _telas = [
    const TelaProfessores(),
    const TelaTurmas(), // <- Entra a nova tela
    const TelaEscala(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Portal Docente'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.blueAccent),
              child: Text('Navegação', style: TextStyle(color: Colors.white, fontSize: 24)),
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Gestão de Professores'),
              onTap: () { setState(() { _indiceSelecionado = 0; }); Navigator.pop(context); },
            ),
            ListTile(
              leading: const Icon(Icons.school),
              title: const Text('Turmas e PC/PO'), // Atualizámos o nome
              onTap: () { setState(() { _indiceSelecionado = 1; }); Navigator.pop(context); },
            ),
            ListTile(
              leading: const Icon(Icons.calendar_month),
              title: const Text('Escala de Horários'),
              onTap: () { setState(() { _indiceSelecionado = 2; }); Navigator.pop(context); },
            ),
          ],
        ),
      ),
      body: _telas[_indiceSelecionado],
    );
  }
}