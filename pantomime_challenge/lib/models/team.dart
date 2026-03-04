import 'package:flutter/material.dart';
import 'player_data.dart';

class Team {
  final String name;
  final Color color;
  final List<PlayerData> players;
  int score = 0;

  Team({
    required this.name,
    required this.color,
    required this.players,
    this.score = 0,
  });
}

