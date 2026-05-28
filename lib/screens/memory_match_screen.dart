import 'dart:async';
import 'package:flutter/material.dart';
import '../games/memory_match/memory_match_game.dart';

class MemoryMatchScreen extends StatefulWidget {
  const MemoryMatchScreen({super.key});

  @override
  State<MemoryMatchScreen> createState() => _MemoryMatchScreenState();
}

class _MemoryMatchScreenState extends State<MemoryMatchScreen>
    with SingleTickerProviderStateMixin {
  late MemoryMatchGame _game;
  int _flipBackIndex = -1;
  bool _showMismatch = false;
  int _timerSeconds = 0;
  Timer? _timer;
  late AnimationController _flipAnimController;
  late Animation<double> _flipAnim;

  @override
  void initState() {
    super.initState();
    _game = MemoryMatchGame();
    _flipAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _flipAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _flipAnimController, curve: Curves.easeInOut),
    );
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timerSeconds = 0;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_game.isWon) setState(() => _timerSeconds++);
    });
  }

  void _restart() {
    _timer?.cancel();
    setState(() {
      _game = MemoryMatchGame();
      _flipBackIndex = -1;
      _showMismatch = false;
    });
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _flipAnimController.dispose();
    super.dispose();
  }

  void _onCardTap(int index) {
    if (_game.isWon) return;

    final needsCheck = _game.flipCard(index);
    if (needsCheck) {
      setState(() {});
      _checkMatch();
    } else {
      setState(() {});
    }
  }

  Future<void> _checkMatch() async {
    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted) return;
    if (_game.checkMatch()) {
      setState(() {});
    } else {
      // 不匹配，显示红色闪烁后翻回
      setState(() => _showMismatch = true);
      await Future.delayed(const Duration(milliseconds: 400));
      if (mounted) {
        setState(() {
          _showMismatch = false;
          _game.resetFlipped();
        });
      }
    }
  }

  String _formatTime(int secs) {
    final m = secs ~/ 60;
    final s = secs % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFF6B6B), Color(0xFF845EC2), Color(0xFF0F0C29)],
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
                    // 计时
                    Icon(Icons.timer_outlined,
                        color: Colors.white54, size: 18),
                    const SizedBox(width: 4),
                    Text(
                      _formatTime(_timerSeconds),
                      style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 15,
                          fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(width: 16),
                    // 尝试次数
                    Text(
                      '${_game.attempts} 次',
                      style: const TextStyle(
                          color: Colors.white54, fontSize: 14),
                    ),
                    const SizedBox(width: 8),
                    // 配对进度
                    Text(
                      '${_game.matchedPairs}/${_game.totalPairs}',
                      style: const TextStyle(
                          color: Color(0xFFFFD700),
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.refresh_rounded,
                          color: Colors.white70, size: 26),
                      onPressed: _restart,
                      tooltip: '重新开始',
                    ),
                  ],
                ),
              ),

              // ---- 完成提示 ----
              if (_game.isWon)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFD700).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: const Color(0xFFFFD700), width: 1.5),
                    ),
                    child: Text(
                      '🎉 完成！用时 ${_formatTime(_timerSeconds)}，尝试 ${_game.attempts} 次',
                      style: const TextStyle(
                          color: Color(0xFFFFD700),
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),

              // ---- 卡片网格 ----
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final spacing = 8.0;
                      final totalSpacing =
                          spacing * (MemoryMatchGame.gridCols - 1);
                      final cardSize =
                          (constraints.maxWidth - totalSpacing) /
                              MemoryMatchGame.gridCols;

                      return GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: MemoryMatchGame.gridCols,
                          mainAxisSpacing: spacing,
                          crossAxisSpacing: spacing,
                          childAspectRatio: 1,
                        ),
                        itemCount: MemoryMatchGame.totalCards,
                        itemBuilder: (context, index) {
                          return _buildCard(index, cardSize);
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard(int index, double size) {
    final card = _game.cards[index];
    final isFlipped = card.isFlipped || card.isMatched;

    return GestureDetector(
      onTap: () => _onCardTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: isFlipped ? Colors.white : Colors.white.withValues(alpha: 0.15),
          border: _showMismatch &&
                  card.isFlipped &&
                  !card.isMatched
              ? Border.all(color: Colors.redAccent, width: 3)
              : null,
          boxShadow: [
            if (isFlipped)
              BoxShadow(
                color: Colors.white.withValues(alpha: 0.2),
                blurRadius: 8,
              ),
          ],
        ),
        child: Center(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: isFlipped
                ? Text(card.emoji,
                    key: ValueKey('$index-${card.emoji}'),
                    style: TextStyle(fontSize: size * 0.4))
                : const Icon(Icons.help_outline,
                    color: Colors.white38, size: 28),
          ),
        ),
      ),
    );
  }
}
