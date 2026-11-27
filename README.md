# Portal Docente

Aplicativo multiplataforma desenvolvido em **Flutter / Dart** para apoio à gestão docente, oferecendo cadastro (CRUD) e alocação estruturada de turmas, professores e escalas de aula.

## Principais Funcionalidades

- Cadastro, edição e consulta de docentes e turmas (CRUD completo).
- Alocação de professores por turma e controle de escalas.
- Estrutura modular organizada em camadas (`models`, `controllers` e `views`).
- Suporte multiplataforma (Android, Web e Desktop via Flutter).

## Estrutura do Projeto

```text
portal_docente/
├── lib/
│   ├── controllers/   # Lógica de controle e gerenciamento de estado
│   ├── models/        # Entidades de domínio (turmas, docentes, alocações)
│   ├── views/         # Telas e componentes de interface
│   └── main.dart      # Ponto de entrada da aplicação
├── test/              # Testes automatizados
└── pubspec.yaml       # Dependências e metadados Flutter
```

## Pré-requisitos

- **Flutter SDK** (3.x ou superior)
- **Dart SDK** (incluído no Flutter)

## Como Executar

```bash
# Instalar dependências
flutter pub get

# Executar em dispositivo conectado ou navegador
flutter run

# Rodar análise estática e testes
flutter analyze
flutter test
```
