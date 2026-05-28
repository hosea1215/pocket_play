import 'dart:math';
import 'gomoku_game.dart';

/// 五子棋 AI 难度
enum AIDifficulty {
  easy('🟢 简单'),
  medium('🟡 中等'),
  hard('🔴 困难');

  final String label;
  const AIDifficulty(this.label);
}

/// 五子棋 AI 引擎
class GomokuAI {
  final AIDifficulty difficulty;
  final Random _random = Random();

  GomokuAI(this.difficulty);

  /// 计算 AI 下一步最佳落子位置
  Position? getBestMove(GomokuGame game) {
    final empties = game.getEmptyPositions();
    if (empties.isEmpty) return null;

    // 首步策略：AI 先手走中心，AI 后手如果中心空则走中心附近
    if (game.moveCount <= 1) {
      return _firstMove(empties);
    }

    // 紧急检查：对方是否差一步赢 — 所有难度都要堵
    final opponent = game.currentPlayer == Piece.black ? Piece.white : Piece.black;
    for (final pos in empties) {
      final score = game.evaluatePosition(pos.row, pos.col, opponent);
      if (score >= 1000000) return pos; // 对手五连威胁，必须堵
    }

    // AI 自己是否有必胜点
    for (final pos in empties) {
      final score = game.evaluatePosition(pos.row, pos.col, game.currentPlayer);
      if (score >= 1000000) return pos; // 自己五连，直接赢
    }

    switch (difficulty) {
      case AIDifficulty.easy:
        return _easyMove(game, empties);
      case AIDifficulty.medium:
        return _mediumMove(game, empties);
      case AIDifficulty.hard:
        return _hardMove(game, empties);
    }
  }

  /// 第一步：走中心或中心附近
  Position _firstMove(List<Position> empties) {
    const center = boardSize ~/ 2;
    // 如果中心空就走中心
    for (final pos in empties) {
      if (pos.row == center && pos.col == center) return pos;
    }
    // 否则走中心周围的 3×3 区域
    final nearby = <Position>[];
    for (final pos in empties) {
      final dist = (pos.row - center).abs() + (pos.col - center).abs();
      if (dist <= 3) nearby.add(pos);
    }
    if (nearby.isNotEmpty) {
      return nearby[_random.nextInt(nearby.length)];
    }
    return empties[_random.nextInt(empties.length)];
  }

  /// 🟢 简单：基础评分 + 扰动
  Position _easyMove(GomokuGame game, List<Position> empties) {
    // 只看自己的进攻分 + 少量防守
    final scored = <_ScoredPos>[];
    final opponent = game.currentPlayer == Piece.black ? Piece.white : Piece.black;

    for (final pos in empties) {
      final attack = game.evaluatePosition(pos.row, pos.col, game.currentPlayer);
      final defense = game.evaluatePosition(pos.row, pos.col, opponent);
      // 简单模式只重视自己的进攻，防守权重很低，加入随机扰动
      final noise = _random.nextInt(200);
      scored.add(_ScoredPos(pos, attack + defense ~/ 3 + noise));
    }

    scored.sort((a, b) => b.score.compareTo(a.score));
    // 从 Top-5 中随机选（增加不确定性）
    final topN = scored.length > 5 ? 5 : scored.length;
    return scored[_random.nextInt(topN)].pos;
  }

  /// 🟡 中等：进攻防守平衡
  Position _mediumMove(GomokuGame game, List<Position> empties) {
    final opponent = game.currentPlayer == Piece.black ? Piece.white : Piece.black;
    final scored = <_ScoredPos>[];

    for (final pos in empties) {
      final attack = game.evaluatePosition(pos.row, pos.col, game.currentPlayer);
      final defense = game.evaluatePosition(pos.row, pos.col, opponent);
      // 防守权重略高于进攻（安全第一）
      final total = attack + defense * 3 ~/ 2;
      scored.add(_ScoredPos(pos, total));
    }

    scored.sort((a, b) => b.score.compareTo(a.score));
    return scored.first.pos;
  }

  /// 🔴 困难：深度评估 + 关键点优先级
  Position _hardMove(GomokuGame game, List<Position> empties) {
    final opponent = game.currentPlayer == Piece.black ? Piece.white : Piece.black;
    final scored = <_ScoredPos>[];

    for (final pos in empties) {
      final attack = game.evaluatePosition(pos.row, pos.col, game.currentPlayer);
      final defense = game.evaluatePosition(pos.row, pos.col, opponent);

      // 困难模式：极高权重防守对手的活三/冲四及以上
      double total = attack + defense * 2.0;

      // 对手有活三或冲四 → 紧急防守权重翻倍
      if (defense >= 10000) {
        total += defense * 2.0;
      }
      // 自己有活三或冲四 → 进攻优先级提升
      if (attack >= 10000) {
        total += attack * 1.5;
      }

      scored.add(_ScoredPos(pos, total.round()));
    }

    // 对同分段按中心倾向排序（中央控制）
    scored.sort((a, b) {
      final diff = b.score.compareTo(a.score);
      if (diff != 0) return diff;
      // 同分：靠近中心优先
      final center = boardSize ~/ 2;
      final distA = (a.pos.row - center).abs() + (a.pos.col - center).abs();
      final distB = (b.pos.row - center).abs() + (b.pos.col - center).abs();
      return distA.compareTo(distB);
    });

    return scored.first.pos;
  }
}

/// 带分值的坐标
class _ScoredPos {
  final Position pos;
  final int score;
  const _ScoredPos(this.pos, this.score);
}
