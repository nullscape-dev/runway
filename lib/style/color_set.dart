import 'package:flutter/material.dart';

enum ColorSet {
  runway(
    positive: Color.fromARGB(255, 108, 92, 224),
    neutral: Color.fromARGB(255, 82, 115, 255),
    negative: Color(0xFFCF4F6D),
  ),
  aqua(
    positive: Color(0xFF27B7CE),
    neutral: Color(0xFF00ACE0),
    negative: Color(0xFFCF534F),
  );

  final Color positive;
  final Color neutral;
  final Color negative;

  const ColorSet({
    required this.positive,
    required this.neutral,
    required this.negative,
  });
}
