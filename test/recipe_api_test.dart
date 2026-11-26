import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:saia_da_5a_serie/services/recipe_api.dart';

import 'helpers.dart';

void main() {
  test('fetchRecipes devolve as receitas', () async {
    final requests = <Uri>[];
    final recipes = await fakeApi(requests: requests).fetchRecipes();
    expect(recipes.map((r) => r.id), [1, 2]);
    expect(requests.single.path, '/recipes');
  });

  test('searchRecipes usa o endpoint remoto com o termo', () async {
    final requests = <Uri>[];
    final recipes =
        await fakeApi(requests: requests).searchRecipes('margherita pizza');
    expect(recipes.single.id, 1);
    expect(requests.single.path, '/recipes/search');
    expect(requests.single.queryParameters['q'], 'margherita pizza');
  });

  test('falha de rede vira NetworkException', () {
    final api = fakeApi(
      override: (_) async => throw http.ClientException('offline'),
    );
    expect(api.fetchRecipes(), throwsA(isA<NetworkException>()));
  });

  test('status de erro vira HttpStatusException', () {
    final api = fakeApi(override: (_) async => http.Response('erro', 500));
    expect(
      api.fetchRecipes(),
      throwsA(isA<HttpStatusException>()
          .having((e) => e.statusCode, 'statusCode', 500)),
    );
  });

  test('corpo incompatível vira InvalidResponseException', () async {
    for (final body in ['<html>', '[]', '{"recipes": "x"}', '{"foo": 1}']) {
      final api = fakeApi(override: (_) async => http.Response(body, 200));
      await expectLater(
        api.fetchRecipes(),
        throwsA(isA<InvalidResponseException>()),
        reason: body,
      );
    }
  });

  test('lista vazia é resultado válido (não é erro)', () async {
    final api =
        fakeApi(override: (_) async => jsonResponse({'recipes': []}));
    expect(await api.searchRecipes('zzzz987'), isEmpty);
  });
}
