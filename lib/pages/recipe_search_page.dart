import 'package:flutter/material.dart';

import '../utils/recipe_query.dart';

/// Receitas provisórias usadas até existir uma fonte de dados real.
const List<String> provisionalRecipes = [
  'Bolo de cenoura',
  'Bolo de chocolate',
  'Brigadeiro',
  'Feijoada',
  'Lasanha à bolonhesa',
  'Pão de queijo',
  'Torta de limão',
];

class RecipeSearchPage extends StatefulWidget {
  const RecipeSearchPage({super.key});

  @override
  State<RecipeSearchPage> createState() => _RecipeSearchPageState();
}

class _RecipeSearchPageState extends State<RecipeSearchPage> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  String? _errorText;
  String? _searchedTerm;
  List<String> _results = const [];

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _search() {
    final result = validateRecipeQuery(_controller.text);

    if (!result.isValid) {
      // Consulta inválida: mostra o erro e NÃO inicia a pesquisa.
      setState(() => _errorText = result.error);
      _focusNode.requestFocus();
      return;
    }

    final term = result.term!;
    final lower = term.toLowerCase();
    setState(() {
      _errorText = null;
      _searchedTerm = term;
      _results = provisionalRecipes
          .where((r) => r.toLowerCase().contains(lower))
          .toList();
    });
  }

  void _clear() {
    _controller.clear();
    setState(() {
      _errorText = null;
      _searchedTerm = null;
      _results = const [];
    });
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pesquisar receitas'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const Key('recipeSearchField'),
              controller: _controller,
              focusNode: _focusNode,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              onChanged: (_) {
                // Ao corrigir a entrada, remove o erro anterior.
                if (_errorText != null) setState(() => _errorText = null);
              },
              decoration: InputDecoration(
                labelText: 'Nome da receita',
                hintText: 'Ex.: bolo de cenoura',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.search),
                errorText: _errorText,
                errorMaxLines: 3,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    key: const Key('recipeSearchButton'),
                    onPressed: _search,
                    icon: const Icon(Icons.search),
                    label: const Text('Pesquisar'),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  key: const Key('recipeClearButton'),
                  onPressed: _clear,
                  child: const Text('Nova pesquisa'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(child: _buildResults(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildResults(BuildContext context) {
    final term = _searchedTerm;
    if (term == null) {
      return const Center(
        child: Text(
          'Digite o nome de uma receita e toque em "Pesquisar".',
          textAlign: TextAlign.center,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pesquisando por: "$term"',
          key: const Key('recipeSearchedTerm'),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(
          'Resultados provisórios (${_results.length})',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        Expanded(
          child: _results.isEmpty
              ? const Center(
                  child: Text(
                    'Nenhuma receita encontrada. '
                    'Tente outro nome e pesquise novamente.',
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView.separated(
                  itemCount: _results.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) => ListTile(
                    leading: const Icon(Icons.restaurant_menu),
                    title: Text(_results[i]),
                  ),
                ),
        ),
      ],
    );
  }
}
