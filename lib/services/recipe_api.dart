import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/recipe.dart';

/// Erro com mensagem compreensível para o usuário.
sealed class RecipeApiException implements Exception {
  const RecipeApiException(this.message);
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Sem conexão, DNS, timeout etc.
class NetworkException extends RecipeApiException {
  const NetworkException()
      : super('Verifique sua conexão e tente novamente.');
}

/// Servidor respondeu com status diferente de 2xx.
class HttpStatusException extends RecipeApiException {
  const HttpStatusException(this.statusCode)
      : super('O servidor respondeu com um erro ($statusCode). '
            'Tente novamente em instantes.');
  final int statusCode;
}

/// Corpo da resposta não é o JSON esperado.
class InvalidResponseException extends RecipeApiException {
  const InvalidResponseException()
      : super('Recebemos dados em um formato inesperado. '
            'Tente novamente mais tarde.');
}

/// Acesso à API DummyJSON Recipes.
///
/// Listagem e pesquisa são remotas. Os objetos retornados por elas já trazem
/// todos os campos usados no detalhe, então a tela de detalhe reaproveita o
/// [Recipe] recebido em vez de chamar `/recipes/{id}` (evita uma requisição
/// extra e um segundo estado de carregamento).
class RecipeApi {
  RecipeApi({http.Client? client, this.timeout = const Duration(seconds: 15)})
      : _client = client ?? http.Client();

  static const String baseUrl = 'https://dummyjson.com';

  final http.Client _client;
  final Duration timeout;

  /// Conjunto de receitas exibido na tela principal (`limit=0` = todas).
  Future<List<Recipe>> fetchRecipes() =>
      _getRecipes(Uri.parse('$baseUrl/recipes').replace(
        queryParameters: {'limit': '0'},
      ));

  /// Pesquisa remota por nome. [term] já deve vir validado/normalizado.
  Future<List<Recipe>> searchRecipes(String term) =>
      _getRecipes(Uri.parse('$baseUrl/recipes/search').replace(
        queryParameters: {'q': term},
      ));

  Future<List<Recipe>> _getRecipes(Uri uri) async {
    final http.Response response;
    try {
      response = await _client.get(uri).timeout(timeout);
    } on TimeoutException {
      throw const NetworkException();
    } on http.ClientException {
      throw const NetworkException();
    } catch (_) {
      // SocketException/HandshakeException etc. (dart:io não é usado
      // diretamente para manter compatibilidade com web).
      throw const NetworkException();
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw HttpStatusException(response.statusCode);
    }

    try {
      final body = jsonDecode(utf8.decode(response.bodyBytes));
      if (body is! Map<String, dynamic>) {
        throw const FormatException('Corpo não é um objeto.');
      }
      final list = body['recipes'];
      if (list is! List) {
        throw const FormatException('Campo "recipes" ausente.');
      }
      // Itens inválidos isolados são ignorados; o restante é exibido.
      final recipes = <Recipe>[];
      for (final item in list) {
        try {
          recipes.add(Recipe.fromJson(item));
        } on FormatException {
          continue;
        }
      }
      if (list.isNotEmpty && recipes.isEmpty) {
        throw const FormatException('Nenhuma receita válida.');
      }
      return recipes;
    } on FormatException {
      throw const InvalidResponseException();
    }
  }

  void dispose() => _client.close();
}
