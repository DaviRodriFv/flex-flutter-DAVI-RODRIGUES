import 'package:flutter/widgets.dart';

import '../services/recipe_api.dart';
import 'favorites_store.dart';
import 'recipe_list_controller.dart';

enum AppTab { explore, favorites }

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

  final void Function(AppTab tab) selectTab;

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope não encontrado na árvore.');
    return scope!;
  }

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
