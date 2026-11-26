class RecipeQueryResult {
  const RecipeQueryResult.valid(String this.term) : error = null;
  const RecipeQueryResult.invalid(String this.error) : term = null;

  final String? term;

  final String? error;

  bool get isValid => term != null;
}

const String emptyQueryMessage = 'Digite um nome para pesquisar.';

RecipeQueryResult validateRecipeQuery(String? input) {
  final term = (input ?? '').trim().replaceAll(RegExp(r'\s+'), ' ');
  if (term.isEmpty) {
    return const RecipeQueryResult.invalid(emptyQueryMessage);
  }
  return RecipeQueryResult.valid(term);
}
