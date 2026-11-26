# Saborê — Aplicativo de Receitas

Aplicativo Flutter para descobrir receitas, pesquisar por nome, ler ingredientes
e modo de preparo e salvar favoritos durante a sessão. Os dados vêm da API
pública [DummyJSON Recipes](https://dummyjson.com/docs/recipes).

## Funcionalidades

| Requisito | Como foi atendido |
|---|---|
| **RF01 – Tela principal** | Aba *Explorar* com a marca "Saborê", campo + botão de pesquisa e a listagem. O carregamento começa uma única vez, na primeira abertura (`AppShell.initState` → `RecipeListController.ensureLoaded`). |
| **RF02 – Listagem** | Cards com imagem, nome, tempo, dificuldade e avaliação. Se a imagem faltar ou falhar, aparece um ícone no lugar. Lista rolável, com "puxar para atualizar". |
| **RF03 – Pesquisa** | Pesquisa remota em `/recipes/search?q=`. O termo é normalizado (remove espaços externos e repetidos) e consultas vazias são recusadas com mensagem no campo. Botões **Limpar pesquisa**, **Alterar pesquisa** e **Ver todas as receitas**. |
| **RF04 – Detalhes** | Imagem, cozinha, dificuldade, avaliação, tempo total, porções, status de favorito, tempos separados, calorias, tipos de refeição, ingredientes e passos numerados em ordem. Tela rolável para conteúdo longo. |
| **RF05 – Favoritos** | Coração nos cards e no detalhe. Os favoritos ficam em memória, indexados por `id` (sem duplicatas), e são exibidos na aba *Favoritos*. |
| **RF06 – Carregamento** | Esqueleto dos cards + "Carregando receitas…". Botão de pesquisa desabilitado durante a busca; `load()` ignora chamadas repetidas. |
| **RF07 – Erros** | Falha de rede, status HTTP de erro e JSON incompatível viram exceções próprias com mensagens em português e botão **Tentar novamente**. |
| **RF08 – Ausência de resultados** | Telas diferentes para "Nenhum resultado" (busca), "Nenhum favorito" e erro de carregamento. |
| **RF09 – Navegação** | Cada aba tem seu próprio `Navigator`: abrir um detalhe e voltar preserva a pesquisa feita, e trocar de aba não perde o contexto. |

## Decisões técnicas

- **Detalhe sem nova requisição:** os objetos retornados por `/recipes` e
  `/recipes/search` já trazem todos os campos usados no detalhe. Por isso a tela
  de detalhe reaproveita o `Recipe` selecionado, em vez de chamar
  `/recipes/{id}`. Isso evita uma requisição extra e um segundo estado de
  carregamento.
- **Fonte única de verdade:** `FavoritesStore` (um `ChangeNotifier`) e
  `RecipeListController` são criados uma vez em `SaboreApp` e distribuídos pelo
  `AppScope` (um `InheritedWidget`). As telas escutam as mudanças com
  `ListenableBuilder`.
- **Consultas concorrentes:** a pesquisa guarda um `_requestId`. Respostas de
  consultas antigas são descartadas, e o botão fica desabilitado enquanto uma
  busca está em andamento.
- **Parse defensivo:** `Recipe.fromJson` aceita `rating` como `int` ou
  `double` (`num`) e `mealType` como lista ou texto. Também trata nome
  ausente, listas ausentes e tempos ausentes. O tempo total só é somado quando
  os dois tempos existem. Se faltar algum, a tela indica isso ("só preparo",
  "Tempo não informado") em vez de usar zero.

## Estrutura

```
lib/
  main.dart                    # SaboreApp: cria dependências e tema
  models/recipe.dart           # modelo + parse defensivo
  services/recipe_api.dart     # chamadas HTTP e tratamento de erros
  state/                       # FavoritesStore, RecipeListController, AppScope
  pages/                       # AppShell, Home, Pesquisa, Detalhe, Favoritos
  widgets/                     # card, imagem com fallback, estados (vazio/erro/carregando)
  theme/app_theme.dart         # cores e tema do guia visual
  utils/                       # validação da consulta e formatação
test/                          # testes de modelo, API, favoritos e telas
```

## Dependências

- [`http`](https://pub.dev/packages/http) `^1.2.2`: requisições GET e
  `MockClient` nos testes
- `cupertino_icons`
- Dev: `flutter_test`, `flutter_lints`

## SDK

- Dart SDK `^3.5.0` (Flutter 3.24 ou superior)

## Como executar

```bash
flutter pub get
flutter run
```

Para rodar os testes, que não acessam a rede porque usam `MockClient`:

```bash
flutter test
```
