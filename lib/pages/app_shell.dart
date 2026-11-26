import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/recipe_api.dart';
import '../state/app_scope.dart';
import '../state/favorites_store.dart';
import '../state/recipe_list_controller.dart';
import '../theme/app_theme.dart';
import 'favorites_page.dart';
import 'home_page.dart';

/// Estrutura com barra inferior (Explorar / Favoritos).
///
/// Cada aba tem seu próprio [Navigator], então abrir detalhes ou pesquisar
/// mantém a barra visível e, ao trocar de aba e voltar, a pilha (com a
/// pesquisa feita) continua lá — RF09.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.api,
    required this.favorites,
    required this.recipeList,
  });

  final RecipeApi api;
  final FavoritesStore favorites;
  final RecipeListController recipeList;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final _navigatorKeys = {
    AppTab.explore: GlobalKey<NavigatorState>(),
    AppTab.favorites: GlobalKey<NavigatorState>(),
  };

  AppTab _current = AppTab.explore;

  @override
  void initState() {
    super.initState();
    // RF01: inicia o carregamento uma única vez, na primeira abertura.
    widget.recipeList.ensureLoaded();
  }

  void _selectTab(AppTab tab) {
    if (tab == _current) {
      // Tocar na aba ativa volta para a tela raiz dela.
      _navigatorKeys[tab]!.currentState?.popUntil((r) => r.isFirst);
      return;
    }
    setState(() => _current = tab);
  }

  void _handleBack() {
    final nav = _navigatorKeys[_current]!.currentState;
    if (nav != null && nav.canPop()) {
      nav.pop();
    } else if (_current != AppTab.explore) {
      setState(() => _current = AppTab.explore);
    } else {
      SystemNavigator.pop();
    }
  }

  Widget _buildTabNavigator(AppTab tab, Widget root) {
    final active = tab == _current;
    return TickerMode(
      enabled: active,
      child: Navigator(
        key: _navigatorKeys[tab],
        onGenerateRoute: (settings) => MaterialPageRoute(
          settings: settings,
          builder: (_) => root,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      api: widget.api,
      favorites: widget.favorites,
      recipeList: widget.recipeList,
      selectTab: _selectTab,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _handleBack();
        },
        child: Scaffold(
          body: IndexedStack(
            index: _current.index,
            children: [
              _buildTabNavigator(AppTab.explore, const HomePage()),
              _buildTabNavigator(AppTab.favorites, const FavoritesPage()),
            ],
          ),
          bottomNavigationBar: DecoratedBox(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: ListenableBuilder(
              listenable: widget.favorites,
              builder: (context, _) => NavigationBar(
                selectedIndex: _current.index,
                onDestinationSelected: (i) => _selectTab(AppTab.values[i]),
                destinations: [
                  const NavigationDestination(
                    key: Key('tabExplore'),
                    icon: Icon(Icons.search, color: AppColors.ink),
                    label: 'Explorar',
                  ),
                  NavigationDestination(
                    key: const Key('tabFavorites'),
                    icon: Badge(
                      isLabelVisible: !widget.favorites.isEmpty,
                      backgroundColor: AppColors.accent,
                      label: Text('${widget.favorites.length}'),
                      child: const Icon(
                        Icons.favorite_border,
                        color: AppColors.ink,
                      ),
                    ),
                    selectedIcon: const Icon(
                      Icons.favorite,
                      color: AppColors.accent,
                    ),
                    label: 'Favoritos',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
