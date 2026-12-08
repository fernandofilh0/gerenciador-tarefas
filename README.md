# Gerenciador de Tarefas: app Flutter com MVVM, Provider e API REST

Aluno: Fernando Machado de Faria Filho

Curso: Sistemas de Informação — IF Goiano, Campus Urutaí

Disciplina: Desenvolvimento para Dispositivos Móveis

Professor: Prof. Dr. Júnio César de Lima


> Aplicativo Flutter que consome uma API RESTful própria (Node.js) para cadastrar, listar, editar, concluir e excluir tarefas. O repositório contém **os dois projetos**: a API (`api/`) e o aplicativo (`app/`).

## Sumário

1. [Descrição do problema](#1-descrição-do-problema)
2. [Requisitos, casos de uso e diagramas](#2-requisitos-casos-de-uso-e-diagramas)
3. [Projeto](#3-projeto)
4. [Explicação da implementação](#4-explicação-da-implementação)
5. [Como executar](#5-como-executar)
6. [Conclusão](#6-conclusão)
7. [Demais informações](#7-demais-informações)

---

## 1. Descrição do problema

### Contexto
Organizar compromissos e atividades é uma necessidade comum de estudantes e profissionais. Anotações soltas, mensagens e planilhas dificultam saber o que está pendente, o que já foi feito e o que foi esquecido. Em dispositivos móveis, o problema se agrava: a pessoa precisa registrar e consultar tarefas rapidamente, em qualquer lugar, e ter esses dados disponíveis em mais de um dispositivo.

### Problema
Como oferecer um aplicativo móvel simples para gerenciar tarefas, cujos dados fiquem centralizados em um servidor e sejam acessados por meio de uma API REST, de forma que a interface continue organizada, testável e fácil de manter conforme o app cresce?

### Objetivo geral
Desenvolver um aplicativo Flutter que consuma uma API RESTful para gerenciar tarefas, aplicando os conceitos estudados na disciplina.

### Objetivos específicos
- Implementar uma API REST com as quatro operações do CRUD (GET, POST, PUT e DELETE) e validação de dados.
- Construir o app com navegação entre telas, formulário com validação e listas dinâmicas.
- Separar responsabilidades com a arquitetura **MVVM** e gerenciar o estado com **Provider**.
- Tratar estados de carregamento, erro de rede e erros de validação retornados pela API.
- Cobrir as regras principais com testes automatizados.

### Escopo
Esta versão não possui autenticação nem banco de dados: a API guarda as tarefas **em memória** (os dados voltam ao estado inicial quando o servidor é reiniciado). Essas limitações estão listadas em [trabalhos futuros](#6-conclusão).

---

## 2. Requisitos, casos de uso e diagramas

### Requisitos funcionais

| Código | Requisito |
|---|---|
| RF01 | O sistema deve listar as tarefas cadastradas. |
| RF02 | O usuário deve cadastrar uma tarefa informando título, descrição (opcional) e situação. |
| RF03 | O usuário deve editar uma tarefa existente. |
| RF04 | O usuário deve excluir uma tarefa e poder **desfazer** a exclusão por alguns segundos. |
| RF05 | O usuário deve marcar/desmarcar uma tarefa como concluída diretamente na lista. |
| RF06 | O usuário deve filtrar as tarefas por situação (Todas, Pendentes, Concluídas) em abas. |
| RF07 | O usuário deve alternar a ordenação da lista (A a Z / ordem original). |
| RF08 | O usuário deve visualizar os detalhes de uma tarefa. |
| RF09 | O formulário deve validar os campos antes de enviar os dados. |
| RF10 | O sistema não deve aceitar duas tarefas com o mesmo título. |
| RF11 | O app deve informar carregamento e erros (inclusive falha de conexão) e permitir tentar novamente. |

### Requisitos não funcionais

| Código | Requisito |
|---|---|
| RNF01 | A comunicação entre app e servidor deve usar HTTP com JSON, seguindo o estilo REST. |
| RNF02 | O app deve seguir a arquitetura MVVM, com estado gerenciado por Provider. |
| RNF03 | Requisições devem ter limite de tempo (10 s) para não deixar a tela travada. |
| RNF04 | O app deve rodar em Android e na Web (Chrome). |
| RNF05 | A lógica de negócio (ViewModel, Model e API) deve ser testável sem interface gráfica. |
| RNF06 | A API não deve depender de bibliotecas externas (apenas Node.js 18 ou superior). |

### Regras de negócio

| Código | Regra |
|---|---|
| RN01 | O título é obrigatório e deve ter de 3 a 100 caracteres. |
| RN02 | A descrição é opcional e deve ter até 500 caracteres. |
| RN03 | O título deve ser único, sem diferenciar maiúsculas de minúsculas. |
| RN04 | A exclusão só é confirmada no servidor depois que a opção "Desfazer" expira. |

### Diagrama de casos de uso

```mermaid
flowchart LR
    U(["Usuário"])
    subgraph APP["Aplicativo Gerenciador de Tarefas"]
        UC1["UC01 Listar tarefas"]
        UC2["UC02 Cadastrar tarefa"]
        UC3["UC03 Editar tarefa"]
        UC4["UC04 Excluir e desfazer"]
        UC5["UC05 Concluir tarefa"]
        UC6["UC06 Filtrar e ordenar"]
        UC7["UC07 Ver detalhes"]
        VAL["Validar formulário"]
    end
    U --> UC1
    U --> UC2
    U --> UC3
    U --> UC4
    U --> UC5
    U --> UC6
    U --> UC7
    UC2 -. inclui .-> VAL
    UC3 -. inclui .-> VAL
```

### Descrição resumida dos casos de uso

| Caso de uso | Fluxo principal | Fluxos alternativos |
|---|---|---|
| **UC01 Listar tarefas** | Ao abrir o app, ele busca as tarefas na API e exibe a lista. | API indisponível: mostra mensagem de erro e o botão "Tentar novamente". Lista vazia: mostra "Nenhuma tarefa por aqui". |
| **UC02 Cadastrar tarefa** | O usuário toca em "+", preenche o formulário e toca em "Cadastrar". A tarefa aparece na lista. | Campo inválido: o formulário exibe o erro e não envia. Título repetido: o app ou a API (409) recusam. |
| **UC03 Editar tarefa** | O usuário arrasta o item para a direita, altera os dados e salva. | Mesmos erros de validação do UC02. |
| **UC04 Excluir e desfazer** | O usuário arrasta o item para a esquerda. O item some e aparece um aviso com "Desfazer". Se o aviso expirar, o app envia o DELETE. | Se tocar em "Desfazer", o item volta à mesma posição e nada é enviado ao servidor. |
| **UC05 Concluir tarefa** | O usuário toca na caixa de seleção do item. O app envia um PUT com a nova situação. | Falha no PUT: o app exibe o erro e a tarefa mantém a situação anterior. |
| **UC06 Filtrar e ordenar** | O usuário troca de aba (Todas, Pendentes, Concluídas) ou toca no ícone de ordenação. | Não se aplica. |
| **UC07 Ver detalhes** | O usuário toca no item e vê título, descrição, situação e código. | Não se aplica. |

### Diagrama de sequência: cadastro de tarefa

```mermaid
sequenceDiagram
    actor U as Usuário
    participant V as View
    participant VM as TarefaViewModel
    participant S as TarefaService
    participant A as API REST

    U->>V: Toca em "+" e preenche o formulário
    V->>V: validate() dos campos
    V->>VM: salvar(tarefa)
    VM->>S: criar(tarefa)
    S->>A: POST /tarefas (JSON)
    A-->>S: 201 Created + tarefa
    S-->>VM: Tarefa
    VM->>VM: adiciona na lista e chama notifyListeners()
    VM-->>V: null (sem erro)
    V-->>U: SnackBar "Tarefa criada!"
```

### Diagrama de classes

```mermaid
classDiagram
    class Tarefa {
        +id
        +titulo
        +descricao
        +concluida
        +fromJson(json)
        +toJson()
        +copyWith()
    }
    class TarefaService {
        +listar()
        +criar(tarefa)
        +atualizar(tarefa)
        +excluir(id)
    }
    class TarefaViewModel {
        +tarefas
        +carregando
        +erro
        +filtrar(filtro)
        +carregar()
        +salvar(tarefa)
        +removerLocal(tarefa)
        +restaurarLocal(tarefa, indice)
        +confirmarExclusao(tarefa)
    }
    class ChangeNotifier
    class ListaTarefasPage
    class FormTarefaPage
    class DetalheTarefaPage

    ChangeNotifier <|-- TarefaViewModel
    TarefaViewModel --> TarefaService : usa
    TarefaService ..> Tarefa : converte JSON
    TarefaViewModel o-- Tarefa
    ListaTarefasPage --> TarefaViewModel : observa via Provider
    FormTarefaPage --> TarefaViewModel : consulta títulos existentes
    ListaTarefasPage --> FormTarefaPage : push e pop
    ListaTarefasPage --> DetalheTarefaPage : push
```

---

## 3. Projeto

### Arquitetura

O app segue o padrão **MVVM** (Aula 15), com **Provider** ligando a View ao ViewModel. O estado flui da API para a tela; os eventos do usuário fazem o caminho inverso (fluxo de dados unidirecional).

```mermaid
flowchart TB
    subgraph UI["Camada de UI"]
        V["Views: widgets"]
        VM["ViewModel: ChangeNotifier"]
    end
    subgraph DADOS["Camada de dados"]
        S["Service: pacote http"]
        M["Model: Tarefa"]
    end
    API[("API REST Node.js")]

    V -- "eventos do usuário" --> VM
    VM -- "notifyListeners via Provider" --> V
    VM -- "comandos" --> S
    S -- "JSON em Tarefa" --> M
    S -- "HTTP JSON" --> API
```

| Camada | Responsabilidade | Arquivo(s) |
|---|---|---|
| **Model** | Representar a tarefa e converter JSON (`fromJson`/`toJson`). | `models/tarefa.dart` |
| **Service** | Encapsular os endpoints REST; não guarda estado. | `services/tarefa_service.dart` |
| **ViewModel** | Guardar o estado (lista, carregando, erro), aplicar filtros e regras e expor comandos. | `viewmodels/tarefa_viewmodel.dart` |
| **View** | Desenhar a interface e repassar eventos ao ViewModel; sem regra de negócio. | `views/*.dart` |

### Estrutura de pastas

```
gerenciador-tarefas/
├── README.md
├── LICENSE
├── .gitignore
├── .github/workflows/ci.yml      # testes automáticos (API e app)
├── docs/img/                     # capturas de tela usadas no README
├── api/                          # API REST (Node.js, sem dependências)
│   ├── package.json
│   ├── server.js                 # inicia o servidor (porta 3000)
│   ├── src/app.js                # rotas, validação e regras
│   └── test/api.test.js          # testes da API
└── app/                          # aplicativo Flutter
    ├── pubspec.yaml
    ├── analysis_options.yaml
    ├── lib/
    │   ├── main.dart             # MultiProvider + MaterialApp
    │   ├── config/api_config.dart
    │   ├── models/tarefa.dart
    │   ├── services/tarefa_service.dart
    │   ├── viewmodels/tarefa_viewmodel.dart
    │   └── views/
    │       ├── lista_tarefas_page.dart
    │       ├── form_tarefa_page.dart
    │       └── detalhe_tarefa_page.dart
    └── test/                     # testes do app
```

### Modelo de dados

| Campo | Tipo | Obrigatório | Regra |
|---|---|---|---|
| `id` | inteiro | gerado pela API | Único e crescente. |
| `titulo` | texto | sim | 3 a 100 caracteres; único (sem diferenciar maiúsculas). |
| `descricao` | texto | não | Até 500 caracteres; vazio por padrão. |
| `concluida` | booleano | não | `false` por padrão. |

Exemplo de JSON:

```json
{ "id": 1, "titulo": "Estudar Flutter", "descricao": "Revisar widgets", "concluida": false }
```

### Endpoints da API

| Método | Rota | Descrição | Sucesso | Erros |
|---|---|---|---|---|
| GET | `/tarefas` | Lista todas as tarefas | 200 | |
| GET | `/tarefas/{id}` | Busca uma tarefa | 200 | 404 |
| POST | `/tarefas` | Cria uma tarefa | 201 | 400, 409 |
| PUT | `/tarefas/{id}` | Substitui os dados de uma tarefa | 200 | 400, 404, 409 |
| DELETE | `/tarefas/{id}` | Remove uma tarefa | 204 | 404 |
| GET | `/health` | Verifica se a API está no ar | 200 | |

Os erros sempre têm o formato `{ "erro": "mensagem em português" }`, que o app exibe ao usuário. A API também responde às requisições de pré-verificação (`OPTIONS`) com cabeçalhos CORS, necessário para rodar o app no Chrome.

### Telas

| Lista de tarefas | Formulário | Detalhes |
|---|---|---|
| ![Lista](docs/img/lista.png) | ![Formulário](docs/img/formulario.png) | ![Detalhes](docs/img/detalhes.png) |

---

## 4. Explicação da implementação

### Tecnologias

| Item | Versão / pacote |
|---|---|
| Flutter / Dart | Flutter estável com Dart 3.4 ou superior |
| Node.js (API) | 18 ou superior (testado com 22) |
| `http` | ^1.2.2: requisições REST |
| `provider` | ^6.1.5: gerenciamento de estado |
| `flutter_lints` | ^4.0.0: análise estática |

### API (`api/`)
Servidor escrito com o módulo nativo `node:http`, sem dependências. O arquivo `src/app.js`:

- roteia `/tarefas` e `/tarefas/{id}` pelo método HTTP;
- lê e valida o JSON recebido (tipos, tamanhos e título duplicado) e devolve códigos de status adequados: 201, 204, 400, 404, 405, 409 e 413;
- mantém as tarefas em memória e gera os `id`;
- adiciona os cabeçalhos CORS em todas as respostas.

Há 10 testes automatizados (`npm test`) usando o executor nativo `node:test`.

### Model: `Tarefa`
Classe imutável. O construtor de fábrica `Tarefa.fromJson` usa **pattern matching** do Dart 3 para validar chaves e tipos ao converter o JSON; se o formato estiver errado, lança `FormatException`. O método `toJson` não envia o `id`, porque ele vai na URL (PUT) ou é gerado pela API (POST).

### Service: `TarefaService`
Cada método corresponde a um verbo HTTP e confere o código de status esperado:

```dart
Future<Tarefa> criar(Tarefa tarefa) async {
  final response = await _client
      .post(_colecao, headers: _headers, body: jsonEncode(tarefa.toJson()))
      .timeout(_timeout);
  if (response.statusCode == 201) {
    return Tarefa.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }
  throw ApiException(_mensagemDeErro(response, 'Falha ao criar a tarefa.'));
}
```

Quando o status não é o esperado, o service lança `ApiException` com a mensagem enviada pela API. O endereço base vem de `ApiConfig` (`10.0.2.2` no emulador Android, `localhost` nos demais casos, ou o valor de `--dart-define=API_URL`).

### ViewModel: `TarefaViewModel`
Estende `ChangeNotifier`. Guarda a lista, o indicador de carregamento, a mensagem de erro e a ordenação, e chama `notifyListeners()` a cada mudança. Principais comandos:

- `carregar()`: GET inicial e recarga;
- `salvar(tarefa)`: faz POST se não há `id` e PUT se há;
- `alternarConclusao(tarefa)`: PUT com a nova situação;
- `removerLocal`, `restaurarLocal` e `confirmarExclusao`: implementam a exclusão com "Desfazer";
- `filtrar(filtro)` e `existeTitulo(...)`: lógica de apresentação e regra de negócio.

Os comandos que podem falhar devolvem `String?` (`null` indica sucesso), o que deixa a View livre para decidir como mostrar o erro.

### Views
- **`ListaTarefasPage`**: `ListView.separated` com `Dismissible` (arrastar para a direita edita, para a esquerda exclui), `BottomNavigationBar` com as abas, botão flutuante, `SnackBar` e estados de carregamento, erro e lista vazia. A aba selecionada é estado local e usa `setState`.
- **`FormTarefaPage`**: `Form` com `GlobalKey<FormState>`, `TextFormField` com `validator`, controllers criados no `initState` e liberados no `dispose`, e `SingleChildScrollView`. Não chama a API: devolve a `Tarefa` com `Navigator.pop`.
- **`DetalheTarefaPage`**: recebe a `Tarefa` pelo construtor.

### Exclusão com "Desfazer"
O `Dismissible` exige que o item saia da lista assim que é arrastado. Por isso o fluxo tem três passos: (1) o ViewModel remove o item **só da lista local**; (2) o `SnackBar` oferece "Desfazer", que devolve o item à posição original; (3) se o aviso fechar sem desfazer, o ViewModel envia o `DELETE`. Se o `DELETE` falhar, a lista é recarregada, porque a API é a fonte da verdade.

### Conceitos da disciplina aplicados

| Aula | Conteúdo | Onde aparece |
|---|---|---|
| 01 a 03 | Android nativo, XML e Jetpack Compose (UI declarativa) | Base da comparação na [conclusão](#6-conclusão). |
| 04 | Estrutura do projeto Flutter, `MaterialApp`, `StatelessWidget` | `main.dart`, `pubspec.yaml`. |
| 05 | Dart: null safety, `async`/`await`, `Future`, exceções, coleções, pattern matching | Model, Service e ViewModel. |
| 06 | Widgets de estrutura e entrada, `Scaffold`, `ListTile`, botões, `SnackBar` | `views/`. |
| 07 | `StatefulWidget`, `setState`, ciclo de vida (`initState`/`dispose`) | Aba atual e controllers do formulário. |
| 08 | Navegação com `Navigator.push`/`pop`, dados pelo construtor e retorno de valores | Lista, formulário e detalhes. |
| 09 | Navegação por abas | `BottomNavigationBar`. |
| 10 e 11 | `ListView.separated`, botão flutuante, `Dismissible` com "Desfazer" | `lista_tarefas_page.dart`. |
| 12 | `Form`, `GlobalKey`, `TextFormField`, `validator`, controllers | `form_tarefa_page.dart`. |
| 13 | `ChangeNotifier`, `ChangeNotifierProvider`, `context.watch`/`read` | `main.dart` e views. |
| 14 | Consumo de API: `http`, `jsonEncode`/`jsonDecode`, `fromJson`, status HTTP | `tarefa_service.dart`. |
| 15 | MVVM: Model, View, ViewModel e Service | Estrutura geral do projeto. |

### Tratamento de erros
- **Validação**: no formulário (`validator`) e, de novo, na API (a API nunca confia no cliente).
- **Erros da API**: viram `ApiException` com a mensagem do servidor.
- **Falhas de rede e tempo esgotado**: o ViewModel converte qualquer exceção em texto amigável; a View não precisa tratar exceções.
- **Interface**: carregamento (`CircularProgressIndicator`), erro com "Tentar novamente" e avisos em `SnackBar`.

### Testes

| Projeto | Comando | O que cobre |
|---|---|---|
| API | `cd api && npm test` | CRUD completo, validações, duplicidade, 404, 405, JSON inválido e CORS. |
| App | `cd app && flutter test` | `Tarefa` (JSON), `TarefaViewModel` (com `MockClient`: carregar, filtros, duplicidade, erros e desfazer) e a tela de detalhes. |

---

## 5. Como executar

### Pré-requisitos
- [Node.js](https://nodejs.org) 18 ou superior
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (estável) e um emulador Android ou o navegador Chrome

### 1) Subir a API

```bash
cd api
npm start        # http://localhost:3000
```

Teste rápido: `curl http://localhost:3000/tarefas`

### 2) Rodar o app

```bash
cd app

# Só na primeira vez, se as pastas android/ e web/ ainda não existirem:
flutter create . --project-name gerenciador_tarefas --org ifgoiano.urt --platforms=android,web

flutter pub get
flutter run -d chrome        # ou: flutter run  (emulador/dispositivo Android)
```

Verificações opcionais: `flutter analyze` e `flutter test`.

### Configuração por plataforma

| Onde o app roda | Endereço usado para a API |
|---|---|
| Chrome, desktop, simulador iOS | `http://localhost:3000` (automático) |
| Emulador Android | `http://10.0.2.2:3000` (automático) |
| Celular físico | Informe o IP do computador: `flutter run --dart-define=API_URL=http://192.168.0.10:3000` (celular e PC na mesma rede) |

**Android:** edite `app/android/app/src/main/AndroidManifest.xml`, adicionando a permissão de internet e liberando HTTP sem criptografia (somente para desenvolvimento; em produção use HTTPS):

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.INTERNET" />
    <application
        android:usesCleartextTraffic="true"
        ... >
```

---

## 6. Conclusão

O projeto atingiu os objetivos propostos: o aplicativo realiza o CRUD completo de tarefas consumindo uma API REST própria, com formulário validado, navegação, abas, lista dinâmica com exclusão reversível e tratamento de erros de rede. A separação em Model, Service, ViewModel e View deixou a interface enxuta: as telas apenas exibem o estado e disparam comandos, enquanto as regras ficam no ViewModel e podem ser testadas sem widgets. O Provider eliminou a necessidade de passar dados e callbacks manualmente entre as telas.

**Comparação com o Jetpack Compose.** Compose e Flutter compartilham a mesma ideia: a interface é uma função do estado, e quando o estado muda a tela é reconstruída. A diferença prática está no ecossistema: o Compose é específico para Android e usa Kotlin, enquanto o Flutter, com Dart, permitiu rodar a mesma base de código no Android e no navegador. Em ambos, concentrar a lógica fora da interface (como o ViewModel) foi decisivo para manter o código organizado.

### Limitações
- As tarefas ficam em memória: reiniciar a API apaga o que foi cadastrado.
- Não há autenticação nem usuários.
- Se o app for fechado enquanto o aviso "Desfazer" ainda está visível, a exclusão não chega a ser enviada e a tarefa reaparece na próxima carga.
- Não há cache local: sem conexão, a lista não é exibida.

### Trabalhos futuros
- Persistir os dados em um banco (SQLite, PostgreSQL ou MongoDB).
- Autenticação (Basic ou JWT, enviando o cabeçalho `Authorization`).
- Camada de *repository* entre o ViewModel e o Service, com cache local.
- Categorias, prazos e lembretes.
- Testes de integração e publicação da API em um servidor com HTTPS.

---

## 7. Demais informações

### Referências
- Material da disciplina de Desenvolvimento para Dispositivos Móveis (Aulas 01 a 15), IF Goiano, Campus Urutaí.
- Flutter: [documentação oficial](https://docs.flutter.dev), em especial *Cookbook* (formulários, listas e rede) e *App architecture*.
- Pacotes [`http`](https://pub.dev/packages/http) e [`provider`](https://pub.dev/packages/provider).
- Documentação do [Node.js](https://nodejs.org/docs/latest/api/): módulos `http` e `test`.

### Integração contínua
O arquivo `.github/workflows/ci.yml` executa, a cada *push* e *pull request*, os testes da API e `flutter analyze` e `flutter test` do app.

### Licença
Distribuído sob a licença MIT. Veja o arquivo [LICENSE](LICENSE).


## Capturas de tela

### Lista de tarefas

![Tela principal com a lista de tarefas](docs/img/lista.png)

### Cadastro de tarefa

![Formulário de cadastro de tarefa](docs/img/formulario.png)

### Detalhes da tarefa

![Tela de detalhes da tarefa](docs/img/detalhes.png)


## 🌐 Acesso ao Projeto

O projeto está publicado e pode ser acessado pelos seguintes endereços:

- **Aplicativo Web (Flutter):** [Acessar Gerenciador de Tarefas](https://fernandofilh0.github.io/gerenciador-tarefas/)
- **API REST (Render):** [Consultar API de Tarefas](https://gerenciador-tarefas-api-emax.onrender.com/tarefas)

O aplicativo Flutter consome a API REST hospedada no Render, permitindo realizar operações de cadastro, consulta, edição e exclusão de tarefas diretamente pela interface web.

**Observação:** a API utiliza armazenamento em memória, portanto os dados podem ser perdidos quando o serviço é reiniciado. Além disso, na hospedagem gratuita do Render, o primeiro acesso após um período de inatividade pode demorar alguns instantes.




