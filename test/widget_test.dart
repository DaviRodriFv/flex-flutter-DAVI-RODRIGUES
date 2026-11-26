import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:saia_da_5a_serie/main.dart';

import 'helpers.dart';

void main() {
  testWidgets('RF01/RF02: carrega e lista as receitas na abertura',
      (tester) async {
    usePhoneScreen(tester);
    final requests = <Uri>[];
    await tester.pumpWidget(SaboreApp(api: fakeApi(requests: requests)));

    // RF06: feedback enquanto carrega.
    expect(find.byKey(const Key('loadingView')), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Saborê'), findsOneWidget);
    expect(find.text('Receitas disponíveis'), findsOneWidget);
    expect(find.text('Classic Margherita Pizza'), findsOneWidget);
    expect(find.text('4,6 / 5'), findsOneWidget);
    // Sem imagem: alternativa visual.
    expect(find.byIcon(Icons.restaurant), findsWidgets);
    expect(requests, hasLength(1));
  });

  testWidgets('RF07: erro mostra mensagem e "Tentar novamente" recarrega',
      (tester) async {
    usePhoneScreen(tester);
    var calls = 0;
    final api = fakeApi(override: (_) async {
      calls++;
      if (calls == 1) return http.Response('falhou', 503);
      return jsonResponse({'recipes': allRecipes});
    });

    await tester.pumpWidget(SaboreApp(api: api));
    await tester.pumpAndSettle();

    expect(find.text('Não foi possível carregar as receitas.'), findsOneWidget);
    await tester.tap(find.text('Tentar novamente'));
    await tester.pumpAndSettle();

    expect(find.text('Classic Margherita Pizza'), findsOneWidget);
    expect(calls, 2);
  });

  testWidgets('RF07: falha de rede usa linguagem compreensível',
      (tester) async {
    usePhoneScreen(tester);
    final api = fakeApi(
      override: (_) async => throw http.ClientException('offline'),
    );
    await tester.pumpWidget(SaboreApp(api: api));
    await tester.pumpAndSettle();

    expect(
      find.text('Verifique sua conexão e tente novamente.'),
      findsOneWidget,
    );
  });

  testWidgets('RF04: detalhe mostra ingredientes e passos em ordem',
      (tester) async {
    usePhoneScreen(tester);
    await tester.pumpWidget(SaboreApp(api: fakeApi()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Classic Margherita Pizza'));
    await tester.pumpAndSettle();

    expect(find.text('Italian  •  Fácil  •  4,6 / 5'), findsOneWidget);
    expect(find.text('35 min'), findsOneWidget);
    expect(find.text('Fresh mozzarella'), findsOneWidget);

    final step2 = find.text('Bake for 12-15 minutes.');
    await tester.scrollUntilVisible(step2, 200);
    expect(step2, findsOneWidget);
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('RF05: favoritar, consultar e remover sem duplicar',
      (tester) async {
    usePhoneScreen(tester);
    await tester.pumpWidget(SaboreApp(api: fakeApi()));
    await tester.pumpAndSettle();

    // Favoritos vazio é diferente de busca sem resultado.
    await tester.tap(find.byKey(const Key('tabFavorites')));
    await tester.pumpAndSettle();
    expect(find.text('Nenhum favorito'), findsOneWidget);

    // "Explorar receitas" volta para a aba Explorar.
    await tester.tap(find.text('Explorar receitas'));
    await tester.pumpAndSettle();
    expect(find.text('Receitas disponíveis'), findsOneWidget);

    // Favorita pelo card e pelo detalhe (mesma fonte de verdade).
    await tester.tap(find.byKey(const Key('favorite-1')));
    await tester.pump();
    await tester.tap(find.text('Classic Margherita Pizza'));
    await tester.pumpAndSettle();
    expect(find.text('Salva'), findsOneWidget);

    await tester.tap(find.byKey(const Key('tabFavorites')));
    await tester.pumpAndSettle();
    expect(find.text('Favoritos'), findsWidgets);
    expect(find.text('Classic Margherita Pizza'), findsOneWidget);

    // Remove tocando no coração.
    await tester.tap(find.byKey(const Key('favorite-1')));
    await tester.pumpAndSettle();
    expect(find.text('Nenhum favorito'), findsOneWidget);
  });
}
