import 'package:flutter/material.dart';
import 'game_score.dart';

class PlayerData {
  final String name;
  final String avatar;
  final Color color;
  final GameScore score;
  final TextEditingController controller;

  PlayerData({
    required this.name,
    required this.avatar,
    required this.color,
    required this.controller,
  }) : score = GameScore();
}

