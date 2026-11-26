import 'package:flutter/widgets.dart';

import '../services/recipe_api.dart';
import 'favorites_store.dart';
import 'recipe_list_controller.dart';

/// Abas da barra inferior.
enum AppTab { explore, favorites }

/// Disponibiliza as dependências compartilhadas para todas as telas.
///
/// As referências não mudam durante a vida do app; as telas escutam as
/// mudanças com `ListenableBuilder` em [favorites] / [recipeList].
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.api,
    required this.favorites,
    required this.recipeList,
    required this.selectTab,
    required super.child,
  });

  final RecipeApi api;
  final FavoritesStore favorites;
  final RecipeListController recipeList;

  /// Troca de aba (preserva a pilha dela). Se já for a aba atual,
  /// volta para a tela raiz.
  final void Function(AppTab tab) selectTab;

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope não encontrado na árvore.');
    return scope!;
  }

  /// Leitura sem registrar dependência — para usar em callbacks/eventos.
  static AppScope read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope não encontrado na árvore.');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      api != oldWidget.api ||
      favorites != oldWidget.favorites ||
      recipeList != oldWidget.recipeList;
}
