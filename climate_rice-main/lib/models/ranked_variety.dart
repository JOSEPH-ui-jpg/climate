import 'package:flutter/material.dart';

class RankedVariety {
  final String name;
  final String tag;
  final double score;
  final Color color;

  const RankedVariety({
    required this.name,
    required this.tag,
    required this.score,
    required this.color,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'tag': tag,
        'score': score,
        'color': color.toARGB32(),
      };

  factory RankedVariety.fromJson(Map<String, dynamic> json) => RankedVariety(
        name: json['name'] as String,
        tag: json['tag'] as String,
        score: (json['score'] as num).toDouble(),
        color: Color(json['color'] as int),
      );
}
