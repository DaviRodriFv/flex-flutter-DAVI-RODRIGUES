import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../services/recipe_api.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../utils/recipe_query.dart';
import '../widgets/recipe_card.dart';
import '../widgets/status_views.dart';
import 'recipe_detail_page.dart';

enum _SearchStatus { initial, loading, results, empty, error }

/// RF03 — Pesquisa remota por nome (`/recipes/search?q=`).
class RecipeSearchPage extends StatefulWidget {
  const RecipeSearchPage({super.key, this.initialQuery});

  /// Texto vindo da tela principal. Se for válido, a pesquisa já inicia.
  final String? initialQuery;

  @override
  State<RecipeSearchPage> createState() => _RecipeSearchPageState();
}

class _RecipeSearchPageState extends State<RecipeSearchPage> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  _SearchStatus _status = _SearchStatus.initial;
  String? _fieldError;
  String? _term;
  List<Recipe> _results = const [];
  String? _errorMessage;

  /// Identifica a consulta mais recente; respostas antigas são descartadas.
  int _requestId = 0;

  bool get _isLoading => _status == _SearchStatus.loading;

  @override
  void initState() {
    super.initState();
    final initial = validateRecipeQuery(widget.initialQuery);
    if (initial.isValid) {
      _controller.text = initial.term!;
      // Depois do primeiro frame, para ter acesso ao AppScope.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _runSearch(initial.term!);
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _submit() {
    if (_isLoading) return; // RF06: evita consultas repetidas.

    final result = validateRecipeQuery(_controller.text);
    if (!result.isValid) {
      setState(() => _fieldError = result.error);
      _focusNode.requestFocus();
      return;
    }
    _controller.text = result.term!;
    _focusNode.unfocus();
    _runSearch(result.term!);
  }

  Future<void> _runSearch(String term) async {
    final api = AppScope.read(context).api;
    final requestId = ++_requestId;

    setState(() {
      _fieldError = null;
      _term = term;
      _status = _SearchStatus.loading;
    });

    try {
      final results = await api.searchRecipes(term);
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _results = results;
        _status = results.isEmpty ? _SearchStatus.empty : _SearchStatus.results;
      });
    } on RecipeApiException catch (e) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _errorMessage = e.message;
        _status = _SearchStatus.error;
      });
    }
  }

  /// Volta ao formulário vazio.
  void _clear() {
    _requestId++; // invalida uma resposta pendente
    _controller.clear();
    setState(() {
      _status = _SearchStatus.initial;
      _fieldError = null;
      _term = null;
      _results = const [];
    });
    _focusNode.requestFocus();
  }

  /// Mantém o texto, volta ao formulário e seleciona o termo para edição.
  void _editQuery() {
    setState(() => _status = _SearchStatus.initial);
    _controller.selection =
        TextSelection(baseOffset: 0, extentOffset: _controller.text.length);
    _focusNode.requestFocus();
  }

  void _openDetail(Recipe recipe) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => RecipeDetailPage(recipe: recipe)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pesquisar receitas'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: Divider(),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        children: [
          if (_status == _SearchStatus.initial) ...[
            Text(
              'Qual receita você procura?',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 24),
          ],
          ..._buildForm(context),
          ..._buildBody(context),
        ],
      ),
    );
  }

  List<Widget> _buildForm(BuildContext context) {
    final showLabelAndButton = _status != _SearchStatus.empty;
    return [
      if (showLabelAndButton) ...[
        Text('Nome da receita', style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 10),
      ],
      TextField(
        key: const Key('recipeSearchField'),
        controller: _controller,
        focusNode: _focusNode,
        enabled: !_isLoading,
        autofocus: widget.initialQuery?.trim().isEmpty ?? true,
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => _submit(),
        onChanged: (_) {
          if (_fieldError != null) setState(() => _fieldError = null);
        },
        decoration: InputDecoration(
          hintText: 'Buscar pelo nome',
          prefixIcon: const Icon(Icons.search),
          errorText: _fieldError,
        ),
      ),
      if (showLabelAndButton) ...[
        const SizedBox(height: 16),
        FilledButton(
          key: const Key('recipeSearchButton'),
          onPressed: _isLoading ? null : _submit,
          child: _isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.primary,
                  ),
                )
              : const Text('Pesquisar'),
        ),
      ],
    ];
  }

  List<Widget> _buildBody(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    switch (_status) {
      case _SearchStatus.initial:
        return [
          const SizedBox(height: 40),
          Text(
            'Você pode buscar por parte do nome da receita.',
            style: textTheme.bodyMedium,
          ),
        ];

      case _SearchStatus.loading:
        return const [
          SizedBox(height: 32),
          RecipeListSkeleton(showSearchBar: false),
        ];

      case _SearchStatus.error:
        return [
          const SizedBox(height: 16),
          ErrorStatusView(
            title: 'Não foi possível pesquisar as receitas.',
            message: _errorMessage ?? 'Tente novamente.',
            onRetry: () => _runSearch(_term!),
          ),
        ];

      case _SearchStatus.empty:
        return [
          const SizedBox(height: 24),
          StatusView(
            key: const Key('noResultsView'),
            badge: const Icon(Icons.search, color: AppColors.muted, size: 28),
            title: 'Nenhum resultado',
            message: 'Não encontramos receitas para esse nome.\n'
                'Tente outro termo.',
            primaryLabel: 'Alterar pesquisa',
            onPrimary: _editQuery,
            secondaryLabel: 'Ver todas as receitas',
            onSecondary: () => Navigator.of(context).maybePop(),
          ),
        ];

      case _SearchStatus.results:
        return [
          const SizedBox(height: 32),
          Text(
            'Resultados para “$_term”',
            key: const Key('recipeSearchedTerm'),
            style: textTheme.titleLarge?.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 8),
          Text(
            'Toque na receita para ver o preparo.',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: 20),
          for (final recipe in _results) ...[
            RecipeCard(recipe: recipe, onTap: () => _openDetail(recipe)),
            const SizedBox(height: 16),
          ],
          const SizedBox(height: 20),
          OutlinedButton(
            key: const Key('recipeClearButton'),
            onPressed: _clear,
            child: const Text('Limpar pesquisa'),
          ),
        ];
    }
  }
}
