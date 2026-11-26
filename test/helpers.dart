import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:saia_da_5a_serie/services/recipe_api.dart';

final Map<String, dynamic> pizzaJson = {
  'id': 1,
  'name': 'Classic Margherita Pizza',
  'ingredients': ['Pizza dough', 'Tomato sauce', 'Fresh mozzarella'],
  'instructions': ['Preheat the oven to 475°F.', 'Bake for 12-15 minutes.'],
  'prepTimeMinutes': 20,
  'cookTimeMinutes': 15,
  'servings': 4,
  'difficulty': 'Easy',
  'cuisine': 'Italian',
  'rating': 4.6,
  'mealType': ['Dinner'],
};

final Map<String, dynamic> stirFryJson = {
  'id': 2,
  'name': 'Vegetarian Stir-Fry',
  'ingredients': ['Tofu', 'Broccoli'],
  'instructions': ['Cook everything.'],
  'prepTimeMinutes': 15,
  'servings': 3,
  'difficulty': 'Medium',
  'rating': 4,
  'mealType': 'Lunch',
};

final allRecipes = [pizzaJson, stirFryJson];

http.Response jsonResponse(Object body, [int status = 200]) => http.Response(
      jsonEncode(body),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

/// API falsa: `/recipes` devolve tudo, `/recipes/search` filtra pelo nome.
/// [requests] registra as URLs chamadas.
RecipeApi fakeApi({
  List<Uri>? requests,
  Future<http.Response> Function(http.Request)? override,
}) {
  return RecipeApi(
    client: MockClient((request) async {
      requests?.add(request.url);
      if (override != null) return override(request);
      if (request.url.path == '/recipes/search') {
        final q = request.url.queryParameters['q']!.toLowerCase();
        final found = allRecipes
            .where((r) => (r['name'] as String).toLowerCase().contains(q))
            .toList();
        return jsonResponse({'recipes': found, 'total': found.length});
      }
      return jsonResponse({'recipes': allRecipes, 'total': allRecipes.length});
    }),
  );
}

/// Tela de celular (360x800) para os testes de widget.
void usePhoneScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}
