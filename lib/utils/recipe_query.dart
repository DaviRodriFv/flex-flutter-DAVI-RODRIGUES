/// Resultado da validação de uma consulta de receita.
class RecipeQueryResult {
  const RecipeQueryResult.valid(String this.term) : error = null;
  const RecipeQueryResult.invalid(String this.error) : term = null;

  /// Termo normalizado (sem espaços nas pontas e sem espaços repetidos).
  final String? term;

  /// Mensagem explicando como corrigir a entrada.
  final String? error;

  bool get isValid => term != null;
}

const String emptyQueryMessage =
    'Digite o nome de uma receita para pesquisar (ex.: bolo de cenoura). '
    'Apenas espaços não são aceitos.';

/// Normaliza e valida o texto digitado pelo usuário.
///
/// Remove espaços nas pontas e reduz espaços repetidos a um só.
/// Recusa consultas vazias ou compostas apenas por espaços.
RecipeQueryResult validateRecipeQuery(String? input) {
  final term = (input ?? '').trim().replaceAll(RegExp(r'\s+'), ' ');
  if (term.isEmpty) {
    return const RecipeQueryResult.invalid(emptyQueryMessage);
  }
  return RecipeQueryResult.valid(term);
}
