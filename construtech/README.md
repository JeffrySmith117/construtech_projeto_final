# ConstruTech 🏗️

> Gestão de Obras e Trabalhadores na Construção Civil  
> Projeto Final — Disciplina: Desenvolvimento Mobile | ICEV 2025  
> Tecnologia: Flutter / Dart

---

## 👥 Equipe

| Nº | Nome | Cargo |
|----|------|-------|
| 1 | Erasmo Alves Pereira | Desenvolvedor Mobile |
| 2 | Jeffry Smith | Desenvolvedor Backend |
| 3 | José Cleiton | UX / Design |
| 4 | Samuel Barbosa | Comercial & Mercado |
| 5 | Elias Pio | CEO & Gestão do Projeto |

---

## 📱 Sobre o Projeto

O **ConstruTech** é um aplicativo mobile desenvolvido em Flutter para gestão de obras e trabalhadores na construção civil. Permite cadastrar obras com busca automática de endereço via CEP, gerenciar trabalhadores por obra e acompanhar o progresso de cada projeto.

---

## ✅ Funcionalidades Implementadas

### Obrigatórias
- ✅ **Interface Responsiva** — Material Design 3 com Containers, Rows, Columns, Botões, Ícones
- ✅ **Formulário com Validação** — campos obrigatórios, formato de e-mail, limite de caracteres
  - Checkbox (Lembrar-me no Login)
  - RadioButton (Status da Obra)
  - Switch (Obra ativa / Trabalhador ativo)
  - Slider (Progresso da obra)
- ✅ **Navegação com Rotas Nomeadas** — 5 telas com passagem de dados entre elas
  - Splash → Login → Home → ObraDetail → CadastroObra / CadastroTrabalhador
- ✅ **Consumo de API REST** — API ViaCEP (`https://viacep.com.br/ws/{cep}/json/`)
  - Busca automática de endereço por CEP
  - Tratamento assíncrono com `async/await`
  - Indicador de carregamento e tratamento de erro visível
- ✅ **Armazenamento Local (SQLite)** — CRUD completo de Obras e Trabalhadores
- ✅ **Gerenciamento de Estado** — Provider (`ObraProvider`) + `setState`
- ✅ **Simulação de Publicação** — nome, pacote e ícone configurados

### Técnicos
- ✅ Estrutura em pastas: `screens/`, `widgets/`, `services/`, `models/`, `providers/`
- ✅ Tratamento de erros em todas as operações críticas
- ✅ Código comentado nos pontos principais
- ✅ `StatefulWidget` e `StatelessWidget` utilizados adequadamente

---

## 🌐 API Utilizada

**ViaCEP** — API pública brasileira para consulta de endereços por CEP  
**URL:** `https://viacep.com.br/ws/{cep}/json/`  
**Método:** `GET`  
**Integração:** campo de CEP no formulário de cadastro de obra. Ao clicar em "Buscar", o app realiza uma requisição HTTP assíncrona e preenche automaticamente os campos de endereço.

---

## 🗂️ Estrutura do Projeto

```
lib/
├── main.dart                          # Ponto de entrada, Provider e rotas
├── models/
│   ├── obra.dart                      # Modelo de dados da Obra
│   └── trabalhador.dart               # Modelo de dados do Trabalhador
├── providers/
│   └── obra_provider.dart             # Gerenciamento de estado (Provider)
├── screens/
│   ├── splash_screen.dart             # Splash com animação e verificação de sessão
│   ├── login_screen.dart              # Login com formulário e validação
│   ├── home_screen.dart               # Lista de obras com filtros
│   ├── obra_detail_screen.dart        # Detalhe da obra + lista de trabalhadores
│   ├── cadastro_obra_screen.dart      # Formulário de obra (API ViaCEP + Switch + RadioButton + Slider)
│   └── cadastro_trabalhador_screen.dart # Formulário de trabalhador (Switch + Dropdown)
├── services/
│   ├── database_service.dart          # SQLite — CRUD de obras e trabalhadores
│   └── api_service.dart               # REST — integração com ViaCEP
└── widgets/
    ├── obra_card.dart                 # Card reutilizável de obra
    └── trabalhador_card.dart          # Card reutilizável de trabalhador
```

---

## 🚀 Como Executar

### Pré-requisitos

- Flutter SDK **3.19+** instalado  
  → [https://docs.flutter.dev/get-started/install](https://docs.flutter.dev/get-started/install)
- Android Studio ou VS Code com extensão Flutter
- Dispositivo físico Android ou emulador

### Passos

```bash
# 1. Clone o repositório
git clone https://github.com/SEU_USUARIO/construtech.git
cd construtech

# 2. Instale as dependências
flutter pub get

# 3. Verifique o ambiente
flutter doctor

# 4. Execute o app (com emulador aberto ou dispositivo conectado)
flutter run
```

### ⚠️ Permissão de Internet (Android)

Adicione no arquivo `android/app/src/main/AndroidManifest.xml`, antes da tag `<application>`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

---

## 🔑 Credenciais de Acesso

| Campo | Valor |
|-------|-------|
| E-mail | `admin@construtech.com` |
| Senha | `123456` |

---

## 📦 Dependências

| Pacote | Versão | Uso |
|--------|--------|-----|
| `sqflite` | ^2.3.3+1 | Banco de dados SQLite local |
| `path` | ^1.9.0 | Caminhos do sistema de arquivos |
| `shared_preferences` | ^2.3.2 | Persistência de sessão (login) |
| `http` | ^1.2.2 | Requisições HTTP (API ViaCEP) |
| `provider` | ^6.1.2 | Gerenciamento de estado |
| `intl` | ^0.19.0 | Formatação de datas |

---

## 🧪 Fluxo de Navegação

```
Splash Screen
    ↓ (verifica SharedPreferences)
Login Screen ──────────────────────────────→ Home Screen
    (Formulário + Checkbox + Validação)          ↓
                                          Lista de Obras (Provider + SQLite)
                                                 ↓
                                         Obra Detail Screen ←── Cadastro Obra
                                                 ↓              (API + RadioBtn + Switch + Slider)
                                         Cadastro Trabalhador
                                         (Switch + Dropdown + Validação)
```

---

## 📋 Observações

- O projeto utiliza **SQLite** para persistência local: todas as obras e trabalhadores ficam salvas no dispositivo.
- A busca por CEP requer **conexão com a internet**.
- O login usa credenciais fixas para o MVP; em produção seria integrado ao Firebase Auth.
