class GameScore {
  int points = 0;
  int correctGuesses = 0;
  int fastestGuess = 0;
  int totalTime = 0;
  List<String> awards = [];
  Map<String, int> categoryScores = {};

  void addPoints(int points, String category) {
    this.points += points;
    categoryScores[category] = (categoryScores[category] ?? 0) + points;
  }

  void addAward(String award) {
    if (!awards.contains(award)) {
      awards.add(award);
    }
  }
}

