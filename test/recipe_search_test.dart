import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saia_da_5a_serie/main.dart';
import 'package:saia_da_5a_serie/utils/recipe_query.dart';

import 'helpers.dart';

void main() {
  group('validateRecipeQuery', () {
    test('recusa consulta vazia', () {
      final r = validateRecipeQuery('');
      expect(r.isValid, isFalse);
      expect(r.error, emptyQueryMessage);
    });

    test('recusa consulta só com espaços', () {
      expect(validateRecipeQuery('    ').isValid, isFalse);
      expect(validateRecipeQuery(' \t \n ').isValid, isFalse);
    });

    test('remove espaços das pontas e espaços repetidos', () {
      final r = validateRecipeQuery('   margherita    pizza  ');
      expect(r.isValid, isTrue);
      expect(r.term, 'margherita pizza');
    });
  });

  group('Pesquisa (RF03/RF08/RF09)', () {
    final homeField = find.byKey(const Key('homeSearchField'));
    final homeButton = find.byKey(const Key('homeSearchButton'));
    final searchField = find.byKey(const Key('recipeSearchField'));
    final searchButton = find.byKey(const Key('recipeSearchButton'));

    Future<List<Uri>> openApp(WidgetTester tester) async {
      usePhoneScreen(tester);
      final requests = <Uri>[];
      await tester.pumpWidget(SaboreApp(api: fakeApi(requests: requests)));
      await tester.pumpAndSettle();
      return requests;
    }

    testWidgets('pesquisa a partir da tela principal com termo normalizado',
        (tester) async {
      final requests = await openApp(tester);

      await tester.enterText(homeField, '   pizza   ');
      await tester.tap(homeButton);
      await tester.pumpAndSettle();

      expect(find.text('Resultados para “pizza”'), findsOneWidget);
      expect(find.text('Classic Margherita Pizza'), findsOneWidget);
      expect(requests.last.queryParameters['q'], 'pizza');
    });

    testWidgets('consulta vazia mostra erro e não chama a API',
        (tester) async {
      final requests = await openApp(tester);
      await tester.tap(homeButton);
      await tester.pumpAndSettle();

      expect(find.text('Qual receita você procura?'), findsOneWidget);
      await tester.enterText(searchField, '    ');
      await tester.tap(searchButton);
      await tester.pump();

      expect(find.text(emptyQueryMessage), findsOneWidget);
      expect(requests.where((u) => u.path == '/recipes/search'), isEmpty);

      // Ao corrigir, o erro some.
      await tester.enterText(searchField, 'stir');
      await tester.pump();
      expect(find.text(emptyQueryMessage), findsNothing);
    });

    testWidgets('sem resultados é diferente de erro e volta à listagem',
        (tester) async {
      await openApp(tester);
      await tester.enterText(homeField, 'zzzz987');
      await tester.tap(homeButton);
      await tester.pumpAndSettle();

      expect(find.text('Nenhum resultado'), findsOneWidget);
      expect(find.byKey(const Key('errorView')), findsNothing);

      await tester.tap(find.text('Ver todas as receitas'));
      await tester.pumpAndSettle();
      expect(find.text('Receitas disponíveis'), findsOneWidget);
    });

    testWidgets('limpar pesquisa volta ao formulário', (tester) async {
      await openApp(tester);
      await tester.enterText(homeField, 'pizza');
      await tester.tap(homeButton);
      await tester.pumpAndSettle();

      final clear = find.byKey(const Key('recipeClearButton'));
      await tester.ensureVisible(clear);
      await tester.tap(clear);
      await tester.pumpAndSettle();

      expect(find.text('Qual receita você procura?'), findsOneWidget);
      expect(find.text('Classic Margherita Pizza'), findsNothing);
    });

    testWidgets('voltar do detalhe mantém os resultados da pesquisa',
        (tester) async {
      await openApp(tester);
      await tester.enterText(homeField, 'pizza');
      await tester.tap(homeButton);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Classic Margherita Pizza'));
      await tester.pumpAndSettle();
      expect(find.text('Ingredientes'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Resultados para “pizza”'), findsOneWidget);
    });
  });
}
