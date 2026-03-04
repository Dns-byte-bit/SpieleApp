import 'difficulty.dart';

class Challenge {
  final String text;
  final Difficulty difficulty;
  final List<String> categories;
  final int timeBonus;
  final String? specialRule;

  const Challenge({
    required this.text,
    required this.difficulty,
    required this.categories,
    this.timeBonus = 0,
    this.specialRule,
  });
}

