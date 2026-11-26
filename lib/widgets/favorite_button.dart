import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';

/// Coração que lê e altera a fonte única de favoritos.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.recipe, this.size = 24});

  final Recipe recipe;
  final double size;

  @override
  Widget build(BuildContext context) {
    final favorites = AppScope.of(context).favorites;
    return ListenableBuilder(
      listenable: favorites,
      builder: (context, _) {
        final saved = favorites.contains(recipe.id);
        return IconButton(
          key: Key('favorite-${recipe.id}'),
          tooltip: saved ? 'Remover dos favoritos' : 'Adicionar aos favoritos',
          onPressed: () => favorites.toggle(recipe),
          iconSize: size,
          icon: Icon(
            saved ? Icons.favorite : Icons.favorite_border,
            color: saved ? AppColors.accent : AppColors.ink,
          ),
        );
      },
    );
  }
}
