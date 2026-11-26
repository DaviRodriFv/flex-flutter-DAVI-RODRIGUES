import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/favorite_button.dart';
import '../widgets/recipe_image.dart';

/// RF04 — Detalhes da receita selecionada.
///
/// Reaproveita o objeto completo já recebido na listagem/pesquisa (ele contém
/// ingredientes, instruções e demais campos), sem nova chamada à API.
class RecipeDetailPage extends StatelessWidget {
  const RecipeDetailPage({super.key, required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final meta = [
      recipe.cuisine,
      formatDifficulty(recipe.difficulty),
      formatRating(recipe.rating),
    ].whereType<String>().join('  •  ');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Receita'),
        actions: [
          FavoriteButton(recipe: recipe),
          const SizedBox(width: 8),
        ],
      ),
      body: Scrollbar(
        child: ListView(
          key: Key('recipeDetail-${recipe.id}'),
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
          children: [
            AspectRatio(
              aspectRatio: 16 / 11,
              child: RecipeImage(
                url: recipe.image,
                borderRadius: BorderRadius.circular(18),
                iconSize: 56,
              ),
            ),
            const SizedBox(height: 24),
            Text(recipe.displayName, style: textTheme.headlineSmall),
            if (meta.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(meta, style: textTheme.bodySmall?.copyWith(fontSize: 13)),
            ],
            const SizedBox(height: 20),
            _StatsRow(recipe: recipe),
            ..._buildExtraInfo(context),
            const SizedBox(height: 28),
            Text('Ingredientes', style: textTheme.titleLarge),
            const SizedBox(height: 12),
            if (recipe.ingredients.isEmpty)
              Text('Ingredientes não informados.', style: textTheme.bodyMedium)
            else
              for (final item in recipe.ingredients) _Bullet(text: item),
            const SizedBox(height: 28),
            Text('Modo de preparo', style: textTheme.titleLarge),
            const SizedBox(height: 12),
            if (recipe.instructions.isEmpty)
              Text(
                'Modo de preparo não informado.',
                style: textTheme.bodyMedium,
              )
            else
              for (var i = 0; i < recipe.instructions.length; i++)
                _Step(number: i + 1, text: recipe.instructions[i]),
          ],
        ),
      ),
    );
  }

  /// Tempos separados, calorias e tipos de refeição, quando existirem.
  List<Widget> _buildExtraInfo(BuildContext context) {
    final lines = <String>[
      if (recipe.prepTimeMinutes case final p?) 'Preparo: ${formatMinutes(p)}',
      if (recipe.cookTimeMinutes case final c?)
        'Cozimento: ${formatMinutes(c)}',
      if (recipe.caloriesPerServing case final k?) '$k kcal por porção',
    ];
    if (lines.isEmpty && recipe.mealType.isEmpty) return const [];

    final textTheme = Theme.of(context).textTheme;
    return [
      const SizedBox(height: 16),
      if (lines.isNotEmpty)
        Text(lines.join('  •  '), style: textTheme.bodySmall),
      if (recipe.mealType.isNotEmpty) ...[
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final type in recipe.mealType)
              Chip(
                label: Text(type),
                labelStyle: textTheme.bodySmall?.copyWith(
                  color: AppColors.ink,
                ),
                backgroundColor: AppColors.softGreen,
                side: BorderSide.none,
                visualDensity: VisualDensity.compact,
              ),
          ],
        ),
      ],
    ];
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.recipe});
  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final favorites = AppScope.of(context).favorites;

    final (String timeValue, String timeLabel) = switch (recipe) {
      Recipe(totalMinutes: final t?) => (formatMinutes(t), 'tempo total'),
      Recipe(prepTimeMinutes: final p?) => (formatMinutes(p), 'só preparo'),
      Recipe(cookTimeMinutes: final c?) => (formatMinutes(c), 'só cozimento'),
      _ => ('—', 'tempo não informado'),
    };

    return ListenableBuilder(
      listenable: favorites,
      builder: (context, _) {
        final saved = favorites.contains(recipe.id);
        return Row(
          children: [
            Expanded(child: _StatTile(value: timeValue, label: timeLabel)),
            if (recipe.servings case final s?) ...[
              const SizedBox(width: 10),
              Expanded(child: _StatTile(value: '$s', label: 'porções')),
            ],
            const SizedBox(width: 10),
            Expanded(
              child: _StatTile(
                key: const Key('favoriteStatus'),
                value: saved ? 'Salva' : 'Não salva',
                label: saved ? 'nos favoritos' : 'toque no ♡',
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({super.key, required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.softGreen,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 8, right: 12),
            child: CircleAvatar(radius: 2.5, backgroundColor: AppColors.primary),
          ),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.text});
  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: AppColors.primary,
            child: Text(
              '$number',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
            ),
          ),
        ],
      ),
    );
  }
}
