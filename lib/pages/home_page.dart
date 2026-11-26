import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/app_scope.dart';
import '../state/recipe_list_controller.dart';
import '../widgets/recipe_card.dart';
import '../widgets/status_views.dart';
import 'recipe_detail_page.dart';
import 'recipe_search_page.dart';

/// RF01/RF02 — Tela principal (aba Explorar): identidade, acesso à pesquisa
/// e listagem das receitas carregadas da API.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openSearch() {
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RecipeSearchPage(initialQuery: _searchController.text),
      ),
    );
  }

  void _openDetail(Recipe recipe) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => RecipeDetailPage(recipe: recipe)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context).recipeList;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) => switch (controller.status) {
            // Recarga com dados na tela (puxar para atualizar): mantém a lista.
            LoadStatus.loading when controller.recipes.isNotEmpty =>
              RefreshIndicator(
                onRefresh: controller.load,
                child: _buildLoaded(context, controller.recipes),
              ),
            LoadStatus.idle || LoadStatus.loading => _scroll([
                const BrandHeader(),
                const SizedBox(height: 28),
                Text(
                  'Explorar receitas',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 28),
                const RecipeListSkeleton(),
              ]),
            LoadStatus.failure => _scroll([
                const BrandHeader(),
                const SizedBox(height: 56),
                ErrorStatusView(
                  message: controller.errorMessage ??
                      'Verifique sua conexão e tente novamente.',
                  onRetry: controller.load,
                ),
              ]),
            LoadStatus.success => RefreshIndicator(
                onRefresh: controller.load,
                child: _buildLoaded(context, controller.recipes),
              ),
          },
        ),
      ),
    );
  }

  Widget _scroll(List<Widget> children) => ListView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        children: children,
      );

  Widget _buildLoaded(BuildContext context, List<Recipe> recipes) {
    final textTheme = Theme.of(context).textTheme;

    return CustomScrollView(
      key: const PageStorageKey('homeList'),
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          sliver: SliverList.list(
            children: [
              const BrandHeader(),
              const SizedBox(height: 28),
              Text('Receitas', style: textTheme.headlineSmall),
              const SizedBox(height: 12),
              Text(
                'Pesquise uma receita pelo nome.',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              TextField(
                key: const Key('homeSearchField'),
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _openSearch(),
                decoration: const InputDecoration(
                  hintText: 'Buscar pelo nome',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                key: const Key('homeSearchButton'),
                onPressed: _openSearch,
                child: const Text('Buscar receitas'),
              ),
              const SizedBox(height: 32),
              Text('Receitas disponíveis', style: textTheme.titleLarge),
              const SizedBox(height: 6),
              Text(
                'Selecione uma receita para ver o preparo.',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: 20),
              if (recipes.isEmpty)
                Text(
                  'Nenhuma receita disponível no momento.',
                  style: textTheme.bodyMedium,
                ),
            ],
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          sliver: SliverList.separated(
            itemCount: recipes.length,
            separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (_, i) => RecipeCard(
              recipe: recipes[i],
              onTap: () => _openDetail(recipes[i]),
            ),
          ),
        ),
      ],
    );
  }
}
