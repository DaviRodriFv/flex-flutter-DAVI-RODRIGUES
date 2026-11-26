/// Receita vinda da API DummyJSON (https://dummyjson.com/docs/recipes).
///
/// O parse é defensivo: campos ausentes ou com tipo inesperado viram `null`
/// (ou lista vazia) em vez de quebrar o app. Somente o `id` é obrigatório,
/// pois é a identidade estável usada na seleção e nos favoritos.
class Recipe {
  const Recipe({
    required this.id,
    this.name,
    this.ingredients = const [],
    this.instructions = const [],
    this.image,
    this.prepTimeMinutes,
    this.cookTimeMinutes,
    this.servings,
    this.rating,
    this.difficulty,
    this.cuisine,
    this.caloriesPerServing,
    this.mealType = const [],
    this.tags = const [],
  });

  final int id;
  final String? name;
  final List<String> ingredients;
  final List<String> instructions;
  final String? image;
  final int? prepTimeMinutes;
  final int? cookTimeMinutes;
  final int? servings;

  /// A API pode enviar `4` (int) ou `4.6` (double): guardamos como [num].
  final num? rating;
  final String? difficulty;
  final String? cuisine;
  final int? caloriesPerServing;
  final List<String> mealType;
  final List<String> tags;

  /// Nome para exibição, com alternativa se vier ausente ou vazio.
  String get displayName {
    final n = name?.trim();
    return (n == null || n.isEmpty) ? 'Receita sem nome' : n;
  }

  /// Tempo total só é calculado quando AMBOS os tempos existem.
  /// Ausência não é tratada como zero.
  int? get totalMinutes {
    final prep = prepTimeMinutes;
    final cook = cookTimeMinutes;
    if (prep == null || cook == null) return null;
    return prep + cook;
  }

  /// Lança [FormatException] se o objeto não tiver um `id` inteiro válido.
  factory Recipe.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const FormatException('Receita não é um objeto JSON.');
    }
    final id = _asInt(json['id']);
    if (id == null) {
      throw const FormatException('Receita sem id válido.');
    }
    return Recipe(
      id: id,
      name: _asString(json['name']),
      ingredients: _asStringList(json['ingredients']),
      instructions: _asStringList(json['instructions']),
      image: _asString(json['image']),
      prepTimeMinutes: _asNonNegativeInt(json['prepTimeMinutes']),
      cookTimeMinutes: _asNonNegativeInt(json['cookTimeMinutes']),
      servings: _asPositiveInt(json['servings']),
      rating: json['rating'] is num ? json['rating'] as num : null,
      difficulty: _asString(json['difficulty']),
      cuisine: _asString(json['cuisine']),
      caloriesPerServing: _asPositiveInt(json['caloriesPerServing']),
      mealType: _asStringList(json['mealType']),
      tags: _asStringList(json['tags']),
    );
  }

  @override
  bool operator ==(Object other) => other is Recipe && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

String? _asString(Object? v) {
  if (v is! String) return null;
  final t = v.trim();
  return t.isEmpty ? null : t;
}

int? _asInt(Object? v) {
  if (v is int) return v;
  if (v is num && v == v.roundToDouble()) return v.toInt();
  return null;
}

int? _asNonNegativeInt(Object? v) {
  final i = _asInt(v);
  return (i != null && i >= 0) ? i : null;
}

int? _asPositiveInt(Object? v) {
  final i = _asInt(v);
  return (i != null && i > 0) ? i : null;
}

/// Mantém a ordem original e descarta itens que não sejam texto.
/// Aceita também uma String única (ex.: `mealType: "Dinner"`).
List<String> _asStringList(Object? v) {
  if (v is String) {
    final s = _asString(v);
    return s == null ? const [] : [s];
  }
  if (v is! List) return const [];
  return v.map(_asString).whereType<String>().toList(growable: false);
}
