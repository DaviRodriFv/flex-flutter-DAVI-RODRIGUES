import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Círculo verde-claro com ícone/texto, usado nos estados vazios e de erro.
class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 108,
        height: 108,
        decoration: const BoxDecoration(
          color: AppColors.softGreen,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}

/// Estado genérico: badge, título, mensagem e ações.
class StatusView extends StatelessWidget {
  const StatusView({
    super.key,
    required this.badge,
    required this.title,
    required this.message,
    this.primaryLabel,
    this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
  });

  final Widget badge;
  final String title;
  final String message;
  final String? primaryLabel;
  final VoidCallback? onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 24),
        _StatusBadge(child: badge),
        const SizedBox(height: 36),
        Text(title, style: textTheme.headlineSmall),
        const SizedBox(height: 16),
        Text(message, style: textTheme.bodyMedium),
        const SizedBox(height: 40),
        if (primaryLabel != null)
          FilledButton(onPressed: onPrimary, child: Text(primaryLabel!)),
        if (secondaryLabel != null) ...[
          const SizedBox(height: 8),
          TextButton(onPressed: onSecondary, child: Text(secondaryLabel!)),
        ],
      ],
    );
  }
}

/// RF07 — falha de rede, status HTTP ou corpo incompatível.
class ErrorStatusView extends StatelessWidget {
  const ErrorStatusView({
    super.key,
    required this.message,
    required this.onRetry,
    this.title = 'Não foi possível carregar as receitas.',
  });

  final String title;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return StatusView(
      key: const Key('errorView'),
      badge: const Text(
        '!',
        style: TextStyle(
          fontSize: 40,
          fontWeight: FontWeight.w900,
          color: AppColors.ink,
        ),
      ),
      title: title,
      message: message,
      primaryLabel: 'Tentar novamente',
      onPrimary: onRetry,
    );
  }
}

/// RF06 — esqueleto de carregamento no formato dos cards.
class RecipeListSkeleton extends StatelessWidget {
  const RecipeListSkeleton({super.key, this.count = 2, this.showSearchBar = true});

  final int count;
  final bool showSearchBar;

  @override
  Widget build(BuildContext context) {
    Widget bar(double width, double height) => Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: AppColors.skeleton,
            borderRadius: BorderRadius.circular(height / 2),
          ),
        );

    Widget card() => Container(
          height: 128,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                width: 96,
                decoration: BoxDecoration(
                  color: AppColors.skeleton,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    bar(double.infinity, 12),
                    const SizedBox(height: 12),
                    bar(128, 12),
                    const SizedBox(height: 26),
                    bar(84, 10),
                  ],
                ),
              ),
            ],
          ),
        );

    return Semantics(
      label: 'Carregando receitas',
      child: Column(
        key: const Key('loadingView'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showSearchBar) ...[
            Container(
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.skeleton,
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            const SizedBox(height: 36),
          ],
          for (var i = 0; i < count; i++) ...[
            card(),
            const SizedBox(height: 20),
          ],
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Carregando receitas…',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Cabeçalho "Saborê" com a linha divisória, usado nas telas raiz.
class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        Semantics(
          header: true,
          child: Text(
            'Saborê',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
        const SizedBox(height: 20),
        const Divider(),
      ],
    );
  }
}
