import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Imagem da receita com alternativa visual quando a URL falta ou falha.
class RecipeImage extends StatelessWidget {
  const RecipeImage({
    super.key,
    required this.url,
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
    this.iconSize = 36,
  });

  final String? url;
  final BorderRadius borderRadius;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final placeholder = _Placeholder(iconSize: iconSize);
    final src = url;

    return ClipRRect(
      borderRadius: borderRadius,
      child: ColoredBox(
        color: AppColors.placeholder,
        child: src == null
            ? placeholder
            : Image.network(
                src,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                semanticLabel: 'Foto da receita',
                errorBuilder: (_, __, ___) => placeholder,
                loadingBuilder: (_, child, progress) =>
                    progress == null ? child : placeholder,
              ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.iconSize});
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: Center(
        child: Icon(
          Icons.restaurant,
          size: iconSize,
          color: AppColors.muted,
          semanticLabel: 'Imagem indisponível',
        ),
      ),
    );
  }
}
