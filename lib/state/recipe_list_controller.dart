import 'package:flutter/foundation.dart';

import '../models/recipe.dart';
import '../services/recipe_api.dart';

enum LoadStatus { idle, loading, success, failure }

/// Estado da listagem principal.
///
/// Vive fora da árvore de widgets da tela (criado uma vez no app), então
/// reconstruções não disparam novas requisições. [load] ignora chamadas
/// enquanto uma carga está em andamento, evitando cliques repetidos.
class RecipeListController extends ChangeNotifier {
  RecipeListController(this._api);

  final RecipeApi _api;

  LoadStatus _status = LoadStatus.idle;
  List<Recipe> _recipes = const [];
  String? _errorMessage;

  LoadStatus get status => _status;
  List<Recipe> get recipes => _recipes;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == LoadStatus.loading;

  /// Carrega apenas se ainda não carregou (usado na primeira abertura).
  Future<void> ensureLoaded() async {
    if (_status == LoadStatus.idle) await load();
  }

  Future<void> load() async {
    if (isLoading) return;
    _status = LoadStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _recipes = await _api.fetchRecipes();
      _status = LoadStatus.success;
    } on RecipeApiException catch (e) {
      _errorMessage = e.message;
      _status = LoadStatus.failure;
    }
    notifyListeners();
  }
}
