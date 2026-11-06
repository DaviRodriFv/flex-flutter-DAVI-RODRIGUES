import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:saia_da_5a_serie/pages/recipe_search_page.dart';
import 'package:saia_da_5a_serie/utils/recipe_query.dart';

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
      final r = validateRecipeQuery('   bolo    de   cenoura  ');
      expect(r.isValid, isTrue);
      expect(r.term, 'bolo de cenoura');
    });
  });

  group('RecipeSearchPage', () {
    Future<void> pumpPage(WidgetTester tester) =>
        tester.pumpWidget(const MaterialApp(home: RecipeSearchPage()));

    final field = find.byKey(const Key('recipeSearchField'));
    final button = find.byKey(const Key('recipeSearchButton'));

    testWidgets('campo tem rótulo', (tester) async {
      await pumpPage(tester);
      expect(find.text('Nome da receita'), findsOneWidget);
    });

    testWidgets('consulta só com espaços mostra erro e não pesquisa',
        (tester) async {
      await pumpPage(tester);
      await tester.enterText(field, '   ');
      await tester.tap(button);
      await tester.pump();

      expect(find.text(emptyQueryMessage), findsOneWidget);
      expect(find.byKey(const Key('recipeSearchedTerm')), findsNothing);
    });

    testWidgets('consulta válida mostra o termo normalizado e resultados',
        (tester) async {
      await pumpPage(tester);
      await tester.enterText(field, '  bolo  ');
      await tester.tap(button);
      await tester.pump();

      expect(find.text('Pesquisando por: "bolo"'), findsOneWidget);
      expect(find.text('Bolo de cenoura'), findsOneWidget);
      expect(find.text(emptyQueryMessage), findsNothing);
    });

    testWidgets('permite corrigir após erro e pesquisar de novo',
        (tester) async {
      await pumpPage(tester);
      await tester.enterText(field, '');
      await tester.tap(button);
      await tester.pump();
      expect(find.text(emptyQueryMessage), findsOneWidget);

      await tester.enterText(field, 'feijoada');
      await tester.pump();
      expect(find.text(emptyQueryMessage), findsNothing);

      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();
      expect(find.text('Pesquisando por: "feijoada"'), findsOneWidget);

      await tester.enterText(field, 'torta');
      await tester.tap(button);
      await tester.pump();
      expect(find.text('Pesquisando por: "torta"'), findsOneWidget);
      expect(find.text('Torta de limão'), findsOneWidget);
    });

    testWidgets('consulta inválida após uma válida mantém o resultado anterior',
        (tester) async {
      await pumpPage(tester);
      await tester.enterText(field, 'bolo');
      await tester.tap(button);
      await tester.pump();

      await tester.enterText(field, '   ');
      await tester.tap(button);
      await tester.pump();

      expect(find.text(emptyQueryMessage), findsOneWidget);
      expect(find.text('Pesquisando por: "bolo"'), findsOneWidget);
    });
  });
}
