import 'difficulty.dart';

class PointsSystem {
  static const int basePoints = 10;
  static const int speedBonus = 5;
  static const int difficultyBonus = 15;
  static const int challengeBonus = 20;
  
  static int calculatePoints({
    required bool correct,
    required int timeLeft,
    required Difficulty difficulty,
    required bool challengeCompleted,
    required String category,
  }) {
    if (!correct) return 0;
    
    int points = basePoints;
    
    // Speed bonus (mehr Zeit = mehr Punkte)
    points += (timeLeft ~/ 10) * speedBonus;
    
    // Difficulty bonus
    switch (difficulty) {
      case Difficulty.easy:
        points += 0;
        break;
      case Difficulty.medium:
        points += difficultyBonus;
        break;
      case Difficulty.hard:
        points += difficultyBonus * 2;
        break;
    }
    
    // Challenge completion bonus
    if (challengeCompleted) {
      points += challengeBonus;
    }
    
    return points;
  }
  
  static String getAward(int points, int correctGuesses, int fastestGuess) {
    if (points >= 100) return '🏆 Pantomime-Meister';
    if (correctGuesses >= 10) return '🎯 Präzisions-Schütze';
    if (fastestGuess <= 5) return '⚡ Blitz-Schnell';
    if (points >= 50) return '🥉 Bronze-Star';
    return '🎭 Pantomime-Anfänger';
  }
}

