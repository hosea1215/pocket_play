import 'dart:math';
import 'package:flutter/material.dart';
import '../games/gomoku/gomoku_game.dart';
import '../games/gomoku/gomoku_ai.dart';

class GomokuScreen extends StatefulWidget {
  const GomokuScreen({super.key});

  @override
  State<GomokuScreen> createState() => _GomokuScreenState();
}

class _GomokuScreenState extends State<GomokuScreen> {
  late GomokuGame _game;
  late GomokuAI _ai;
  AIDifficulty _difficulty = AIDifficulty.medium;
  bool _isAiThinking = false;
  bool _gameOver = false;

  @override
  void initState() {
    super.initState();
    _game = GomokuGame();
    _ai = GomokuAI(_difficulty);

    // 如果 AI 先手（moveCount 为 0 且 AI 后手不需先走），不用处理
    // 玩家执黑先走
  }

  void _restartGame() {
    setState(() {
      _game = GomokuGame();
      _ai = GomokuAI(_difficulty);
      _isAiThinking = false;
      _gameOver = false;
    });
  }

  void _showDifficultyPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E2E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  '选择 AI 难度',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                ...AIDifficulty.values.map((d) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        Navigator.pop(context);
                        if (_difficulty != d) {
                          setState(() {
                            _difficulty = d;
                            _ai = GomokuAI(d);
                          });
                          _restartGame();
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: _difficulty == d
                              ? _difficultyColor(d).withValues(alpha: 0.3)
                              : Colors.white.withValues(alpha: 0.05),
                          border: _difficulty == d
                              ? Border.all(color: _difficultyColor(d), width: 2)
                              : null,
                        ),
                        child: Row(
                          children: [
                            Text(
                              d.label,
                              style: TextStyle(
                                color: _difficulty == d
                                    ? _difficultyColor(d)
                                    : Colors.white70,
                                fontSize: 18,
                                fontWeight: _difficulty == d
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                            const Spacer(),
                            if (_difficulty == d)
                              Icon(Icons.check_circle,
                                  color: _difficultyColor(d), size: 22),
                          ],
                        ),
                      ),
                    ),
                  ),
                )),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  Color _difficultyColor(AIDifficulty d) {
    switch (d) {
      case AIDifficulty.easy: return Colors.green;
      case AIDifficulty.medium: return Colors.orange;
      case AIDifficulty.hard: return Colors.redAccent;
    }
  }

  void _onBoardTap(int row, int col) {
    if (_isAiThinking || _gameOver) return;
    if (_game.winner != null) return;
    if (_game.currentPlayer != Piece.black) return; // 玩家执黑

    if (_game.placePiece(row, col)) {
      setState(() {});
      _checkGameEnd();

      if (!_gameOver) {
        _doAiMove();
      }
    }
  }

  Future<void> _doAiMove() async {
    setState(() => _isAiThinking = true);

    // 让 AI 思考有微小延迟，更有真实感
    await Future.delayed(const Duration(milliseconds: 300));

    final move = _ai.getBestMove(_game);
    if (move != null) {
      _game.placePiece(move.row, move.col);
      setState(() {});
      _checkGameEnd();
    }

    setState(() => _isAiThinking = false);
  }

  void _checkGameEnd() {
    if (_game.winner != null || _game.isFull) {
      _gameOver = true;
    }
  }

  String _statusText() {
    if (_game.winner != null) {
      return _game.winner == Piece.black ? '🎉 你赢了！' : '🤖 AI 赢了！';
    }
    if (_game.isFull) return '🤝 平局！';
    if (_isAiThinking) return '🤔 AI 思考中...';
    return '⚫ 你的回合（黑棋）';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0F0C29),
              Color(0xFF302B63),
              Color(0xFF24243E),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // ---- 顶部栏 ----
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_rounded,
                          color: Colors.white, size: 28),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const Spacer(),
                    // 难度按钮
                    TextButton.icon(
                      onPressed: _showDifficultyPicker,
                      icon: Icon(
                        _difficulty == AIDifficulty.easy
                            ? Icons.sentiment_satisfied_alt
                            : _difficulty == AIDifficulty.medium
                                ? Icons.sentiment_neutral
                                : Icons.sentiment_very_dissatisfied,
                        color: _difficultyColor(_difficulty),
                        size: 20,
                      ),
                      label: Text(
                        _difficulty.label,
                        style: TextStyle(
                          color: _difficultyColor(_difficulty),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    // 重新开始
                    IconButton(
                      icon: const Icon(Icons.refresh_rounded,
                          color: Colors.white70, size: 26),
                      onPressed: _restartGame,
                      tooltip: '重新开始',
                    ),
                  ],
                ),
              ),

              // ---- 游戏状态 ----
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  _statusText(),
                  style: TextStyle(
                    color: _game.winner != null
                        ? const Color(0xFFFFD700)
                        : Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              // ---- 棋盘 ----
              Expanded(
                child: Center(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final boardPixels = min(constraints.maxWidth, constraints.maxHeight);
                      return _BoardWidget(
                        size: boardPixels,
                        game: _game,
                        isAiThinking: _isAiThinking,
                        onTap: _onBoardTap,
                      );
                    },
                  ),
                ),
              ),

              // ---- 底部信息 ----
              Padding(
                padding: const EdgeInsets.only(bottom: 12, top: 4),
                child: Text(
                  '走棋数: ${_game.moveCount}  ·  执黑先行',
                  style: const TextStyle(color: Colors.white38, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 棋盘绘制组件
class _BoardWidget extends StatelessWidget {
  final double size;
  final GomokuGame game;
  final bool isAiThinking;
  final void Function(int row, int col) onTap;

  const _BoardWidget({
    required this.size,
    required this.game,
    required this.isAiThinking,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // 边距
    const padding = 20.0;
    final boardSizePx = size - padding * 2;
    final cellSize = boardSizePx / (boardSize - 1);

    return GestureDetector(
      onTapDown: (details) {
        if (isAiThinking) return;
        final localPos = (details.localPosition - const Offset(padding, padding));
        final col = (localPos.dx / cellSize).round();
        final row = (localPos.dy / cellSize).round();
        if (row >= 0 && row < boardSize && col >= 0 && col < boardSize) {
          onTap(row, col);
        }
      },
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _BoardPainter(
            game: game,
            padding: padding,
            cellSize: cellSize,
          ),
        ),
      ),
    );
  }
}

/// 棋盘绘制器
class _BoardPainter extends CustomPainter {
  final GomokuGame game;
  final double padding;
  final double cellSize;

  _BoardPainter({
    required this.game,
    required this.padding,
    required this.cellSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // ---- 棋盘底色 ----
    final boardRect = Rect.fromLTWH(
      padding - 8,
      padding - 8,
      cellSize * (boardSize - 1) + 16,
      cellSize * (boardSize - 1) + 16,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(boardRect, const Radius.circular(6)),
      Paint()..color = const Color(0xFFD4A96A), // 木色
    );

    // ---- 网格线 ----
    final linePaint = Paint()
      ..color = const Color(0xFF5D4037)
      ..strokeWidth = 1.0;

    for (int i = 0; i < boardSize; i++) {
      final x = padding + i * cellSize;
      final y = padding + i * cellSize;
      // 横线
      canvas.drawLine(
        Offset(padding, y),
        Offset(padding + (boardSize - 1) * cellSize, y),
        linePaint,
      );
      // 竖线
      canvas.drawLine(
        Offset(x, padding),
        Offset(x, padding + (boardSize - 1) * cellSize),
        linePaint,
      );
    }

    // ---- 星位（天元 + 四角星） ----
    final starPaint = Paint()..color = const Color(0xFF5D4037);
    const starPositions = [
      [3, 3], [3, 7], [3, 11],
      [7, 3], [7, 7], [7, 11],
      [11, 3], [11, 7], [11, 11],
    ];
    for (final pos in starPositions) {
      canvas.drawCircle(
        Offset(padding + pos[1] * cellSize, padding + pos[0] * cellSize),
        3.0,
        starPaint,
      );
    }

    // ---- 棋子 ----
    for (int r = 0; r < boardSize; r++) {
      for (int c = 0; c < boardSize; c++) {
        if (game.board[r][c] == Piece.empty) continue;

        final center = Offset(padding + c * cellSize, padding + r * cellSize);
        final radius = cellSize * 0.42;

        if (game.board[r][c] == Piece.black) {
          // 黑棋：黑色渐变 + 白色边框
          canvas.drawCircle(center, radius + 1, Paint()..color = Colors.white70);
          final gradient = RadialGradient(
            center: const Alignment(-0.3, -0.3),
            radius: 0.7,
            colors: [
              const Color(0xFF555555),
              const Color(0xFF111111),
            ],
          );
          final paint = Paint()
            ..shader = gradient.createShader(Rect.fromCircle(center: center, radius: radius));
          canvas.drawCircle(center, radius, paint);
        } else {
          // 白棋：白色渐变 + 灰色阴影
          canvas.drawCircle(center, radius + 1, Paint()..color = Colors.black26);
          final gradient = RadialGradient(
            center: const Alignment(-0.3, -0.3),
            radius: 0.7,
            colors: [
              Colors.white,
              const Color(0xFFDDDDDD),
            ],
          );
          final paint = Paint()
            ..shader = gradient.createShader(Rect.fromCircle(center: center, radius: radius));
          canvas.drawCircle(center, radius, paint);
        }

        // 最后一手标记
        if (game.lastMove != null &&
            game.lastMove!.row == r &&
            game.lastMove!.col == c) {
          canvas.drawCircle(
            center,
            4.0,
            Paint()..color = game.board[r][c] == Piece.black
                ? const Color(0xFFFF4444)
                : const Color(0xFFFF4444),
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BoardPainter oldDelegate) => true;
}
