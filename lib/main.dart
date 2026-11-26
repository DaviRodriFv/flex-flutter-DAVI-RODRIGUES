import 'package:flutter/material.dart';

import 'pages/app_shell.dart';
import 'services/recipe_api.dart';
import 'state/favorites_store.dart';
import 'state/recipe_list_controller.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const SaboreApp());
}

/// Raiz do app. Cria as dependências uma única vez e as entrega ao shell.
class SaboreApp extends StatefulWidget {
  const SaboreApp({super.key, this.api});

  /// Permite injetar uma API falsa nos testes.
  final RecipeApi? api;

  @override
  State<SaboreApp> createState() => _SaboreAppState();
}

class _SaboreAppState extends State<SaboreApp> {
  late final RecipeApi _api = widget.api ?? RecipeApi();
  late final FavoritesStore _favorites = FavoritesStore();
  late final RecipeListController _recipeList = RecipeListController(_api);

  @override
  void dispose() {
    _recipeList.dispose();
    _favorites.dispose();
    if (widget.api == null) _api.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Saborê',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: AppShell(
        api: _api,
        favorites: _favorites,
        recipeList: _recipeList,
      ),
    );
  }
}
