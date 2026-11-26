import 'package:flutter_test/flutter_test.dart';

import 'package:saia_da_5a_serie/models/recipe.dart';
import 'package:saia_da_5a_serie/state/favorites_store.dart';

import 'helpers.dart';

void main() {
  test('não duplica a mesma receita (mesmo id)', () {
    final store = FavoritesStore();
    store.add(Recipe.fromJson(pizzaJson));
    store.add(Recipe.fromJson(pizzaJson));
    expect(store.length, 1);
  });

  test('toggle adiciona e remove, notificando ouvintes', () {
    final store = FavoritesStore();
    var notified = 0;
    store.addListener(() => notified++);
    final pizza = Recipe.fromJson(pizzaJson);

    expect(store.toggle(pizza), isTrue);
    expect(store.contains(1), isTrue);
    expect(store.toggle(pizza), isFalse);
    expect(store.isEmpty, isTrue);
    expect(notified, 2);
  });
}
