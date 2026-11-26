import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/recipe_card.dart';
import '../widgets/status_views.dart';
import 'recipe_detail_page.dart';

/// RF05 — Receitas favoritas da sessão (lidas da fonte única de favoritos).
class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  void _openDetail(BuildContext context, Recipe recipe) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => RecipeDetailPage(recipe: recipe)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final favorites = scope.favorites;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: favorites,
          builder: (context, _) {
            final items = favorites.items;
            return ListView(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              children: [
                const BrandHeader(),
                if (items.isEmpty) ...[
                  const SizedBox(height: 56),
                  StatusView(
                    key: const Key('noFavoritesView'),
                    badge: const Icon(
                      Icons.favorite_border,
                      size: 40,
                      color: AppColors.ink,
                    ),
                    title: 'Nenhum favorito',
                    message: 'Marque uma receita como favorita para '
                        'encontrá-la aqui.',
                    primaryLabel: 'Explorar receitas',
                    onPrimary: () => scope.selectTab(AppTab.explore),
                  ),
                ] else ...[
                  const SizedBox(height: 28),
                  Text('Favoritos', style: textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Text(
                    'Receitas salvas nesta sessão.',
                    style: textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 28),
                  for (final recipe in items) ...[
                    RecipeCard(
                      recipe: recipe,
                      onTap: () => _openDetail(context, recipe),
                    ),
                    const SizedBox(height: 16),
                  ],
                  const SizedBox(height: 24),
                  Text(
                    'Toque no coração para remover.',
                    style: textTheme.bodySmall,
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
