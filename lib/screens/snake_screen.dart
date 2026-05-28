import 'dart:async';
import 'package:flutter/material.dart';
import '../games/snake/snake_game.dart';

class SnakeScreen extends StatefulWidget {
  const SnakeScreen({super.key});

  @override
  State<SnakeScreen> createState() => _SnakeScreenState();
}

class _SnakeScreenState extends State<SnakeScreen> {
  late SnakeGame _game;
  Timer? _gameLoop;
  int _speed = 200; // ms per tick

  @override
  void initState() {
    super.initState();
    _game = SnakeGame();
    _startLoop();
  }

  void _startLoop() {
    _gameLoop?.cancel();
    _gameLoop = Timer.periodic(Duration(milliseconds: _speed), (_) {
      if (!mounted) return;
      _game.tick();
      setState(() {});
    });
  }

  void _restart() {
    _gameLoop?.cancel();
    setState(() {
      _game = SnakeGame();
      _speed = 200;
    });
    _startLoop();
  }

  @override
  void dispose() {
    _gameLoop?.cancel();
    super.dispose();
  }

  void _onDirection(Direction dir) {
    _game.setDirection(dir);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0F0C29), Color(0xFF1A1A2E), Color(0xFF16213E)],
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
                    // 分数
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('分数', style: TextStyle(color: Colors.white38, fontSize: 11)),
                        Text('${_game.score}',
                            style: const TextStyle(
                                color: Color(0xFFFFD700),
                                fontSize: 22,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(width: 24),
                    // 最高分
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('最高', style: TextStyle(color: Colors.white38, fontSize: 11)),
                        Text('${SnakeGame.highScore}',
                            style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 22,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const Spacer(),
                    IconButton(
                      icon: Icon(
                        _game.isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                        color: Colors.white70, size: 26),
                      onPressed: () {
                        _game.togglePause();
                        setState(() {});
                      },
                      tooltip: _game.isPaused ? '继续' : '暂停',
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh_rounded,
                          color: Colors.white70, size: 26),
                      onPressed: _restart,
                      tooltip: '重新开始',
                    ),
                  ],
                ),
              ),

              // ---- 状态文字 ----
              if (_game.gameOver)
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF5252).withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('💀 游戏结束！点击重新开始',
                      style: TextStyle(
                          color: Color(0xFFFF5252),
                          fontSize: 15,
                          fontWeight: FontWeight.bold)),
                )
              else if (_game.isPaused)
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('⏸ 已暂停',
                      style: TextStyle(
                          color: Colors.white70,
                          fontSize: 15,
                          fontWeight: FontWeight.bold)),
                )
              else
                const SizedBox(height: 4),

              // ---- 游戏区域 ----
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final size = constraints.maxWidth < constraints.maxHeight
                          ? constraints.maxWidth
                          : constraints.maxHeight;
                      final cellSize =
                          size / SnakeGame.cols;

                      return GestureDetector(
                        onVerticalDragUpdate: (details) {
                          if (details.delta.dy.abs() >
                              details.delta.dx.abs()) {
                            _onDirection(details.delta.dy < 0
                                ? Direction.up
                                : Direction.down);
                          } else {
                            _onDirection(details.delta.dx > 0
                                ? Direction.right
                                : Direction.left);
                          }
                        },
                        child: SizedBox(
                          width: size,
                          height: size,
                          child: CustomPaint(
                            painter: _SnakeBoardPainter(
                              game: _game,
                              cellSize: cellSize,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              // ---- 虚拟方向键 ----
              Padding(
                padding: const EdgeInsets.only(bottom: 12, left: 16, right: 16),
                child: Column(
                  children: [
                    // 上
                    _directionButton(Icons.keyboard_arrow_up, () => _onDirection(Direction.up)),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _directionButton(Icons.keyboard_arrow_left, () => _onDirection(Direction.left)),
                        const SizedBox(width: 60),
                        _directionButton(Icons.keyboard_arrow_right, () => _onDirection(Direction.right)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    _directionButton(Icons.keyboard_arrow_down, () => _onDirection(Direction.down)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _directionButton(IconData icon, VoidCallback onTap) {
    return Material(
      color: Colors.white.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Icon(icon, color: Colors.white54, size: 28),
        ),
      ),
    );
  }
}

class _SnakeBoardPainter extends CustomPainter {
  final SnakeGame game;
  final double cellSize;

  _SnakeBoardPainter({required this.game, required this.cellSize});

  @override
  void paint(Canvas canvas, Size size) {
    // 背景
    final bgPaint = Paint()..color = const Color(0xFF1A1A2E);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height),
        const Radius.circular(8),
      ),
      bgPaint,
    );

    // 网格线
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.03)
      ..strokeWidth = 0.5;
    for (int x = 0; x <= SnakeGame.cols; x++) {
      canvas.drawLine(
          Offset(x * cellSize, 0),
          Offset(x * cellSize, size.height),
          gridPaint);
    }
    for (int y = 0; y <= SnakeGame.rows; y++) {
      canvas.drawLine(
          Offset(0, y * cellSize),
          Offset(size.width, y * cellSize),
          gridPaint);
    }

    // 食物
    final foodPaint = Paint()..color = const Color(0xFFFF5252);
    final foodCenter = Offset(
      game.food.x * cellSize + cellSize / 2,
      game.food.y * cellSize + cellSize / 2,
    );
    canvas.drawCircle(foodCenter, cellSize * 0.4, foodPaint);
    // 食物高光
    final foodHighlight = Paint()..color = const Color(0xFFFFCDD2);
    canvas.drawCircle(
      Offset(foodCenter.dx - cellSize * 0.1, foodCenter.dy - cellSize * 0.1),
      cellSize * 0.12,
      foodHighlight,
    );

    // 蛇身
    for (int i = 0; i < game.snake.length; i++) {
      final p = game.snake[i];
      final rect = Rect.fromLTWH(
        p.x * cellSize + 1,
        p.y * cellSize + 1,
        cellSize - 2,
        cellSize - 2,
      );
      if (i == 0) {
        // 蛇头
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(4)),
          Paint()..color = const Color(0xFF43E97B),
        );
        // 眼睛
        final eyePaint = Paint()..color = Colors.white;
        final headCenter = Offset(
          p.x * cellSize + cellSize / 2,
          p.y * cellSize + cellSize / 2,
        );
        canvas.drawCircle(
          Offset(headCenter.dx - cellSize * 0.15, headCenter.dy - cellSize * 0.15),
          cellSize * 0.08,
          eyePaint,
        );
        canvas.drawCircle(
          Offset(headCenter.dx + cellSize * 0.15, headCenter.dy - cellSize * 0.15),
          cellSize * 0.08,
          eyePaint,
        );
      } else {
        // 蛇身渐变
        final progress = i / game.snake.length;
        final color = Color.lerp(
          const Color(0xFF43E97B),
          const Color(0xFF38F9D7),
          progress,
        )!;
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(3)),
          Paint()..color = color,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SnakeBoardPainter oldDelegate) => true;
}
