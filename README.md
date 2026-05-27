# 🍽️ Cantina Escolar - App de Marcação

Aplicativo Flutter para gerenciamento de marcações de refeições em cantina escolar, com banco de dados local SQLite.

## 📱 Funcionalidades

### Tela Principal (Home)
- Resumo diário com contagem de marcações por tipo de refeição
- Últimas 5 marcações do dia
- Ações rápidas: Nova Marcação, Gerenciar Alunos, Histórico

### Nova Marcação ⭐ (Funcionalidade Principal)
- Seleção do tipo de refeição: ☕ Café, 🍽️ Almoço, 🥪 Lanche
- Lista de alunos com busca por nome
- Filtro por turma
- Marcação com um toque
- Prevenção de dupla marcação no mesmo dia
- Indicador visual de alunos já marcados

### Gerenciar Alunos (CRUD Completo)
- **Inserção**: Cadastro com nome, turma e observações (alergias/restrições)
- **Leitura**: Listagem com busca por nome
- **Atualização**: Edição de dados do aluno
- **Exclusão**: Remoção com confirmação (cascata nas marcações)

### Histórico
- Visualização por data (seletor de calendário)
- Agrupamento por tipo de refeição
- Resumo quantitativo do dia
- Exclusão de marcações por deslize (swipe to delete)

## 🗄️ Banco de Dados (SQLite)

### Tabela `alunos`
| Campo | Tipo | Descrição |
|-------|------|-----------|
| id | INTEGER PK | Auto-incremento |
| nome | TEXT | Nome completo |
| turma | TEXT | Turma do aluno |
| observacoes | TEXT | Alergias/restrições |
| criadoEm | TEXT | Data de cadastro |

### Tabela `marcacoes`
| Campo | Tipo | Descrição |
|-------|------|-----------|
| id | INTEGER PK | Auto-incremento |
| alunoId | INTEGER FK | Referência ao aluno |
| nomeAluno | TEXT | Nome (desnormalizado) |
| turmaAluno | TEXT | Turma (desnormalizado) |
| tipoRefeicao | TEXT | cafe/almoco/lanche |
| dataHora | TEXT | Timestamp ISO 8601 |
| valor | REAL | Valor opcional |
| observacao | TEXT | Observação opcional |

## 🚀 Como Executar

### Pré-requisitos
- Flutter SDK >= 3.0.0
- Android Studio ou VS Code com extensão Flutter
- Dispositivo físico ou emulador Android/iOS

### Instalação

```bash
# Clone o repositório
git clone https://github.com/seu-usuario/cantina_app.git
cd cantina_app

# Instalar dependências
flutter pub get

# Executar o app
flutter run
```

### Build para produção

```bash
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release
```

## 📦 Dependências

```yaml
dependencies:
  flutter: sdk
  sqflite: ^2.3.0    # Banco de dados SQLite
  path: ^1.8.3        # Manipulação de caminhos de arquivo
  intl: ^0.19.0       # Formatação de datas em pt_BR
  cupertino_icons: ^1.0.6
```

## 🏗️ Arquitetura do Projeto

```
lib/
├── main.dart                    # Ponto de entrada
├── models/
│   ├── aluno.dart               # Model Aluno
│   └── marcacao.dart            # Model Marcação
├── database/
│   └── database_helper.dart     # Singleton SQLite - operações CRUD
└── screens/
    ├── home_screen.dart         # Tela inicial com resumo
    ├── marcacao_screen.dart     # Marcação de refeições
    ├── alunos_screen.dart       # CRUD de alunos
    └── historico_screen.dart    # Histórico por data
```

## 🎨 Design

- **Paleta**: Laranja (#E86A2E) como cor primária, tons quentes e naturais
- **Fundo**: Bege claro (#F5F0E8) para conforto visual
- **Tipografia**: Roboto com hierarquia clara
- **UX**: Cards com sombras suaves, feedback visual imediato, swipe to delete

## 👨‍💻 Desenvolvido para

Trabalho acadêfico - Disciplina de Desenvolvimento Mobile  
Ferramenta: Flutter  
Banco de dados: SQLite (sqflite)

## 📝 Licença

MIT License - use livremente para fins educacionais.
