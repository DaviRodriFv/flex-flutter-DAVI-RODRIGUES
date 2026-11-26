import 'package:flutter_test/flutter_test.dart';

import 'package:saia_da_5a_serie/models/recipe.dart';
import 'package:saia_da_5a_serie/utils/formatters.dart';

import 'helpers.dart';

void main() {
  group('Recipe.fromJson', () {
    test('lê os campos principais', () {
      final r = Recipe.fromJson(pizzaJson);
      expect(r.id, 1);
      expect(r.displayName, 'Classic Margherita Pizza');
      expect(r.ingredients, hasLength(3));
      expect(r.instructions.first, 'Preheat the oven to 475°F.');
      expect(r.totalMinutes, 35);
      expect(r.servings, 4);
      expect(r.mealType, ['Dinner']);
    });

    test('rating aceita int e double', () {
      expect(Recipe.fromJson(stirFryJson).rating, 4);
      expect(formatRating(Recipe.fromJson(stirFryJson).rating), '4,0 / 5');
      expect(formatRating(Recipe.fromJson(pizzaJson).rating), '4,6 / 5');
    });

    test('tempo ausente não vira zero', () {
      final r = Recipe.fromJson(stirFryJson);
      expect(r.cookTimeMinutes, isNull);
      expect(r.totalMinutes, isNull);
      expect(formatTimeSummary(r), 'Preparo 15 min');
    });

    test('mealType como String única vira lista', () {
      expect(Recipe.fromJson(stirFryJson).mealType, ['Lunch']);
    });

    test('nome e listas ausentes têm alternativa', () {
      final r = Recipe.fromJson({'id': 9, 'name': '   ', 'servings': 0});
      expect(r.displayName, 'Receita sem nome');
      expect(r.ingredients, isEmpty);
      expect(r.instructions, isEmpty);
      expect(r.servings, isNull);
      expect(formatTimeSummary(r), 'Tempo não informado');
    });

    test('preserva a ordem e ignora itens que não são texto', () {
      final r = Recipe.fromJson({
        'id': 3,
        'instructions': ['a', 2, null, 'b', 'c'],
      });
      expect(r.instructions, ['a', 'b', 'c']);
    });

    test('sem id válido lança FormatException', () {
      expect(() => Recipe.fromJson({'name': 'x'}), throwsFormatException);
      expect(() => Recipe.fromJson('texto'), throwsFormatException);
    });
  });
}
