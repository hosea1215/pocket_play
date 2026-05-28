import 'package:flutter/material.dart';
import '../games/tic_tac_toe/tic_tac_toe_game.dart';
import '../games/tic_tac_toe/tic_tac_toe_ai.dart';

class TicTacToeScreen extends StatefulWidget {
  const TicTacToeScreen({super.key});

  @override
  State<TicTacToeScreen> createState() => _TicTacToeScreenState();
}

class _TicTacToeScreenState extends State<TicTacToeScreen> {
  late TicTacToeGame _game;
  TicTacToeAI? _ai;
  bool _isAiMode = true;
  bool _isAiThinking = false;
  int _scoreX = 0, _scoreO = 0, _draws = 0;

  @override
  void initState() {
    super.initState();
    _newGame();
  }

  void _newGame() {
    setState(() {
      _game = TicTacToeGame();
      _ai = _isAiMode ? TicTacToeAI(TicTacToePiece.o) : null;
      _isAiThinking = false;
    });
  }

  void _toggleMode() {
    setState(() {
      _isAiMode = !_isAiMode;
      _newGame();
    });
  }

  void _onCellTap(int row, int col) {
    if (_game.gameOver || _isAiThinking) return;
    if (_isAiMode && _game.currentPlayer != TicTacToePiece.x) return;

    if (_game.placePiece(row, col)) {
      setState(() {});
      _checkEnd();

      if (_isAiMode && !_game.gameOver) {
        _doAiMove();
      }
    }
  }

  Future<void> _doAiMove() async {
    setState(() => _isAiThinking = true);
    await Future.delayed(const Duration(milliseconds: 400));

    if (!mounted) return;
    final move = _ai!.getBestMove(_game);
    if (move != null) {
      _game.placePiece(move.$1, move.$2);
      setState(() {});
      _checkEnd();
    }
    setState(() => _isAiThinking = false);
  }

  void _checkEnd() {
    if (_game.winner == TicTacToePiece.x) _scoreX++;
    else if (_game.winner == TicTacToePiece.o) _scoreO++;
    else if (_game.isFull) _draws++;
  }

  void _resetScores() {
    setState(() { _scoreX = 0; _scoreO = 0; _draws = 0; });
    _newGame();
  }

  String _statusText() {
    if (_game.winner != null) {
      if (_isAiMode) {
        return _game.winner == TicTacToePiece.x ? '🎉 你赢了！' : '🤖 AI 赢了！';
      }
      return _game.winner == TicTacToePiece.x ? '❌ 赢了！' : '⭕ 赢了！';
    }
    if (_game.isFull) return '🤝 平局！';
    if (_isAiThinking) return '🤔 AI 思考中...';
    if (_isAiMode) {
      return _game.currentPlayer == TicTacToePiece.x ? '❌ 你的回合' : '⭕ AI 思考中...';
    }
    return _game.currentPlayer == TicTacToePiece.x ? '❌ 回合' : '⭕ 回合';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF4FACFE), Color(0xFF00F2FE), Color(0xFF0F0C29)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // ---- 顶部栏 ----
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_rounded,
                          color: Colors.white, size: 28),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const Spacer(),
                    // 模式切换
                    GestureDetector(
                      onTap: _toggleMode,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(_isAiMode ? Icons.computer : Icons.people,
                                color: Colors.white70, size: 18),
                            const SizedBox(width: 4),
                            Text(
                              _isAiMode ? '人机' : '双人',
                              style: const TextStyle(
                                  color: Colors.white70,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.refresh_rounded,
                          color: Colors.white70, size: 26),
                      onPressed: _newGame,
                      tooltip: '重新开始',
                    ),
                  ],
                ),
              ),

              // ---- 比分 ----
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _scoreBadge('❌', _scoreX),
                    const SizedBox(width: 20),
                    _scoreBadge('🤝', _draws),
                    const SizedBox(width: 20),
                    _scoreBadge('⭕', _scoreO),
                  ],
                ),
              ),

              // ---- 状态文字 ----
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  _statusText(),
                  style: TextStyle(
                    color: _game.gameOver
                        ? const Color(0xFFFFD700)
                        : Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              // ---- 棋盘 ----
              Expanded(
                child: Center(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final size = constraints.maxWidth < constraints.maxHeight
                          ? constraints.maxWidth
                          : constraints.maxHeight;
                      final boardSize = size - 40;
                      final cellSize = boardSize / 3;

                      return SizedBox(
                        width: boardSize,
                        height: boardSize,
                        child: CustomPaint(
                          painter: _TicTacToeBoardPainter(
                            game: _game,
                            cellSize: cellSize,
                          ),
                          child: GestureDetector(
                            onTapDown: (details) {
                              final col = (details.localPosition.dx / cellSize)
                                  .floor();
                              final row = (details.localPosition.dy / cellSize)
                                  .floor();
                              if (row >= 0 &&
                                  row < 3 &&
                                  col >= 0 &&
                                  col < 3) {
                                _onCellTap(row, col);
                              }
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              // ---- 长按重置比分 ----
              GestureDetector(
                onLongPress: _resetScores,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    '长按重置比分',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.3),
                        fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _scoreBadge(String label, int score) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: const TextStyle(fontSize: 20)),
        Text('$score',
            style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class _TicTacToeBoardPainter extends CustomPainter {
  final TicTacToeGame game;
  final double cellSize;

  _TicTacToeBoardPainter({
    required this.game,
    required this.cellSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final boardPaint = Paint()
      ..color = const Color(0xFF1A1A2E)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height),
          const Radius.circular(16)),
      boardPaint,
    );

    // 网格线
    final linePaint = Paint()
      ..color = Colors.white24
      ..strokeWidth = 2;
    for (int i = 1; i < 3; i++) {
      final x = i * cellSize;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), linePaint);
      canvas.drawLine(Offset(0, x), Offset(size.width, x), linePaint);
    }

    // 棋子
    for (int r = 0; r < 3; r++) {
      for (int c = 0; c < 3; c++) {
        final center = Offset(
          c * cellSize + cellSize / 2,
          r * cellSize + cellSize / 2,
        );
        final piece = game.board[r][c];
        if (piece == TicTacToePiece.x) {
          _drawX(canvas, center, cellSize * 0.3);
        } else if (piece == TicTacToePiece.o) {
          _drawO(canvas, center, cellSize * 0.3);
        }
      }
    }

    // 胜利连线
    _drawWinLine(canvas, size);
  }

  void _drawX(Canvas canvas, Offset center, double size) {
    final paint = Paint()
      ..color = const Color(0xFF4FC3F7)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center - Offset(size, size),
        center + Offset(size, size), paint);
    canvas.drawLine(center + Offset(-size, size),
        center - Offset(-size, size), paint);
  }

  void _drawO(Canvas canvas, Offset center, double radius) {
    final paint = Paint()
      ..color = const Color(0xFFFF8A65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawCircle(center, radius, paint);
  }

  void _drawWinLine(Canvas canvas, Size size) {
    if (game.winner == null) return;

    final paint = Paint()
      ..color = const Color(0xFFFFD700)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    // 检查行
    for (int r = 0; r < 3; r++) {
      if (game.board[r].every(
          (p) => p == game.winner)) {
        final y = r * cellSize + cellSize / 2;
        canvas.drawLine(
            Offset(8, y), Offset(size.width - 8, y), paint);
      }
    }
    // 检查列
    for (int c = 0; c < 3; c++) {
      if (game.board.every((r) => r[c] == game.winner)) {
        final x = c * cellSize + cellSize / 2;
        canvas.drawLine(
            Offset(x, 8), Offset(x, size.height - 8), paint);
      }
    }
    // 对角线
    if (game.board.every((r) => r[game.board.indexOf(r)] == game.winner)) {
      canvas.drawLine(Offset(8, 8),
          Offset(size.width - 8, size.height - 8), paint);
    }
    // 反对角线
    if (game.board.every(
        (r) => r[2 - game.board.indexOf(r)] == game.winner)) {
      canvas.drawLine(Offset(size.width - 8, 8),
          Offset(8, size.height - 8), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _TicTacToeBoardPainter oldDelegate) => true;
}
