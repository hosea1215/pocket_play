import 'package:flutter/material.dart';
import '../models/game_entry.dart';

/// 口袋游趣 — 所有小游戏的注册清单
/// 未来每加一个新游戏，只需在这里添加一条记录，主页会自动更新。
final List<GameEntry> allGames = [
  GameEntry(
    id: 'guess_number',
    name: '猜数字',
    emoji: '🔢',
    description: '猜一个 1~100 之间的数字，看谁最快猜中！',
    startColor: const Color(0xFF6A11CB),
    endColor: const Color(0xFF2575FC),
  ),
  GameEntry(
    id: 'gomoku',
    name: '五子棋',
    emoji: '⚫',
    description: '15×15 棋盘，人机对战，三档 AI 难度可选！',
    startColor: const Color(0xFF1A1A2E),
    endColor: const Color(0xFF16213E),
  ),
  GameEntry(
    id: 'sudoku',
    name: '数独',
    emoji: '🧩',
    description: '9×9 逻辑填数游戏，三档难度随机盘面！',
    startColor: const Color(0xFF0D47A1),
    endColor: const Color(0xFF00BCD4),
  ),
  GameEntry(
    id: 'memory_match',
    name: '记忆翻牌',
    emoji: '🃏',
    description: '翻开卡片，记住图案位置，配成一对！',
    startColor: const Color(0xFFFF6B6B),
    endColor: const Color(0xFF845EC2),
  ),
  GameEntry(
    id: 'reaction_test',
    name: '反应力测试',
    emoji: '⚡',
    description: '屏幕变色瞬间点击，测测你的反应速度！',
    startColor: const Color(0xFFF093FB),
    endColor: const Color(0xFFF5576C),
  ),
  GameEntry(
    id: 'tic_tac_toe',
    name: '井字棋',
    emoji: '❌',
    description: '经典三连棋，单人 vs AI 或双人对战。',
    startColor: const Color(0xFF4FACFE),
    endColor: const Color(0xFF00F2FE),
  ),
  GameEntry(
    id: 'snake',
    name: '贪吃蛇',
    emoji: '🐍',
    description: '控制小蛇吃食物，别撞墙也别咬到自己！',
    startColor: const Color(0xFF43E97B),
    endColor: const Color(0xFF38F9D7),
  ),
  GameEntry(
    id: 'tap_frenzy',
    name: '疯狂连击',
    emoji: '👆',
    description: '限时 10 秒内疯狂点击，挑战最高分！',
    startColor: const Color(0xFFFA709A),
    endColor: const Color(0xFFFEE140),
  ),
];
