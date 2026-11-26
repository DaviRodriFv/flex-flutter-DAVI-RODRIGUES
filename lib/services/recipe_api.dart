import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/recipe.dart';

sealed class RecipeApiException implements Exception {
  const RecipeApiException(this.message);
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

class NetworkException extends RecipeApiException {
  const NetworkException() : super('Verifique sua conexão e tente novamente.');
}

class HttpStatusException extends RecipeApiException {
  const HttpStatusException(this.statusCode)
      : super('O servidor respondeu com um erro ($statusCode). '
            'Tente novamente em instantes.');
  final int statusCode;
}

class InvalidResponseException extends RecipeApiException {
  const InvalidResponseException()
      : super('Recebemos dados em um formato inesperado. '
            'Tente novamente mais tarde.');
}

class RecipeApi {
  RecipeApi({http.Client? client, this.timeout = const Duration(seconds: 15)})
      : _client = client ?? http.Client();

  static const String baseUrl = 'https://dummyjson.com';

  final http.Client _client;
  final Duration timeout;

  Future<List<Recipe>> fetchRecipes() =>
      _getRecipes(Uri.parse('$baseUrl/recipes').replace(
        queryParameters: {'limit': '0'},
      ));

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
