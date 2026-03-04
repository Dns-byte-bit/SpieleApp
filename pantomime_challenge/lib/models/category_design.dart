import 'package:flutter/material.dart';

class CategoryDesign {
  final String name;
  final IconData icon;
  final Color primaryColor;
  final Color accentColor;
  final String description;
  final bool premium;
  final int wordCount;

  const CategoryDesign({
    required this.name,
    required this.icon,
    required this.primaryColor,
    required this.accentColor,
    required this.description,
    this.premium = false,
    required this.wordCount,
  });
}

