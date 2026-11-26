import '../models/recipe.dart';

/// "4.6" -> "4,6 / 5". Aceita int ou double.
String? formatRating(num? rating) {
  if (rating == null) return null;
  return '${rating.toStringAsFixed(1).replaceAll('.', ',')} / 5';
}

/// Traduz a dificuldade conhecida; valores desconhecidos passam como vieram.
String? formatDifficulty(String? difficulty) {
  switch (difficulty?.toLowerCase()) {
    case null:
      return null;
    case 'easy':
      return 'Fácil';
    case 'medium':
      return 'Médio';
    case 'hard':
      return 'Difícil';
    default:
      return difficulty;
  }
}

String formatMinutes(int minutes) {
  if (minutes < 60) return '$minutes min';
  final h = minutes ~/ 60;
  final m = minutes % 60;
  return m == 0 ? '$h h' : '$h h $m min';
}

/// Texto curto de tempo para os cards.
/// Quando falta um dos tempos, deixa claro que o valor é parcial.
String formatTimeSummary(Recipe r) {
  final total = r.totalMinutes;
  if (total != null) return formatMinutes(total);
  if (r.prepTimeMinutes != null) {
    return 'Preparo ${formatMinutes(r.prepTimeMinutes!)}';
  }
  if (r.cookTimeMinutes != null) {
    return 'Cozimento ${formatMinutes(r.cookTimeMinutes!)}';
  }
  return 'Tempo não informado';
}
