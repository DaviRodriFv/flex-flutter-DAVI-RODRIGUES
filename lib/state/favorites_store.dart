import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

/// Única fonte de verdade dos favoritos, mantida em memória durante a sessão.
///
/// Usa o `id` como chave, então a mesma receita nunca é duplicada.
/// A ordem de inserção é preservada (mais antigos primeiro).
class FavoritesStore extends ChangeNotifier {
  final Map<int, Recipe> _items = {};

  List<Recipe> get items => List.unmodifiable(_items.values);
  bool get isEmpty => _items.isEmpty;
  int get length => _items.length;

  bool contains(int id) => _items.containsKey(id);

  void add(Recipe recipe) {
    if (_items.containsKey(recipe.id)) return;
    _items[recipe.id] = recipe;
    notifyListeners();
  }

  void remove(int id) {
    if (_items.remove(id) != null) notifyListeners();
  }

  /// Retorna `true` se a receita ficou salva.
  bool toggle(Recipe recipe) {
    if (contains(recipe.id)) {
      remove(recipe.id);
      return false;
    }
    add(recipe);
    return true;
  }
}
