import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'favorite_button.dart';
import 'recipe_image.dart';

/// Card da receita usado na listagem, na pesquisa e nos favoritos.
class RecipeCard extends StatelessWidget {
  const RecipeCard({super.key, required this.recipe, required this.onTap});

  final Recipe recipe;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final meta = [
      formatTimeSummary(recipe),
      if (formatDifficulty(recipe.difficulty) case final d?) d,
    ].join('  •  ');
    final rating = formatRating(recipe.rating);

    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 104,
                height: 114,
                child: RecipeImage(url: recipe.image),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: SizedBox(
                  height: 114,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 6),
                      Text(
                        recipe.displayName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium,
                      ),
                      const Spacer(),
                      Text(meta, style: textTheme.bodySmall),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              rating ?? 'Sem avaliação',
                              style: textTheme.bodySmall?.copyWith(
                                color: rating == null
                                    ? AppColors.muted
                                    : AppColors.primary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          FavoriteButton(recipe: recipe, size: 22),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
