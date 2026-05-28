import 'package:flutter/material.dart';

/// 单个小游戏的数据模型
class GameEntry {
  final String id;
  final String name;
  final String emoji;
  final String description;
  final Color startColor;
  final Color endColor;

  const GameEntry({
    required this.id,
    required this.name,
    required this.emoji,
    this.description = '',
    required this.startColor,
    required this.endColor,
  });
}
