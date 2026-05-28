import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TapFrenzyScreen extends StatefulWidget {
  const TapFrenzyScreen({super.key});

  @override
  State<TapFrenzyScreen> createState() => _TapFrenzyScreenState();
}

class _TapFrenzyScreenState extends State<TapFrenzyScreen>
    with SingleTickerProviderStateMixin {
  static const int _gameDuration = 10;
  static const int _rounds = 3;

  int _score = 0;
  int _remainingSeconds = _gameDuration;
  Timer? _timer;
  bool _isPlaying = false;
  bool _isFinished = false;
  int _currentRound = 1;
  final List<int> _roundScores = [];
  int _highScore = 0;

  late AnimationController _animController;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.92).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
  }

  void _startGame() {
    setState(() {
      _score = 0;
      _remainingSeconds = _gameDuration;
      _isPlaying = true;
      _isFinished = false;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _remainingSeconds--;
        if (_remainingSeconds <= 0) {
          timer.cancel();
          _endRound();
        }
      });
    });
  }

  void _endRound() {
    _isPlaying = false;
    _roundScores.add(_score);
    if (_score > _highScore) _highScore = _score;

    if (_currentRound >= _rounds) {
      setState(() => _isFinished = true);
    }
  }

  void _nextRound() {
    setState(() {
      _currentRound++;
    });
    _startGame();
  }

  void _tap() {
    if (!_isPlaying) return;
    setState(() => _score++);
    _animController.forward().then((_) => _animController.reverse());
    HapticFeedback.lightImpact();
  }

  void _restart() {
    _timer?.cancel();
    setState(() {
      _score = 0;
      _remainingSeconds = _gameDuration;
      _isPlaying = false;
      _isFinished = false;
      _currentRound = 1;
      _roundScores.clear();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animController.dispose();
    super.dispose();
  }

  Color _bgColor() {
    if (!_isPlaying && !_isFinished) {
      return const Color(0xFF0F0C29);
    }
    final progress = 1 - _remainingSeconds / _gameDuration;
    return Color.lerp(
      const Color(0xFF6A11CB),
      const Color(0xFF2575FC),
      progress,
    )!;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_bgColor(), const Color(0xFF0F0C29)],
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
                    if (_isFinished || !_isPlaying)
                      IconButton(
                        icon: const Icon(Icons.refresh_rounded,
                            color: Colors.white70, size: 26),
                        onPressed: _restart,
                        tooltip: '重新开始',
                      ),
                  ],
                ),
              ),

              if (_isFinished)
                // ---- 结束结果 ----
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('🏆', style: TextStyle(fontSize: 72)),
                          const SizedBox(height: 16),
                          const Text('游戏结束',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold)),
                          const SizedBox(height: 24),
                          ...List.generate(_roundScores.length, (i) {
                            return Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 4),
                              child: Text(
                                '第 ${i + 1} 轮:  ${_roundScores[i]} 次',
                                style: const TextStyle(
                                    color: Colors.white70, fontSize: 18),
                              ),
                            );
                          }),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFD700)
                                  .withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: const Color(0xFFFFD700), width: 1.5),
                            ),
                            child: Text(
                              '最高: $_highScore 次 / 轮',
                              style: const TextStyle(
                                  color: Color(0xFFFFD700),
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(height: 32),
                          Material(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(16),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: _restart,
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 40, vertical: 14),
                                child: Text('再来一次',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                Expanded(
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      // ---- 轮次与倒计时 ----
                      Text(
                        '第 $_currentRound / $_rounds 轮',
                        style:
                            const TextStyle(color: Colors.white54, fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$_remainingSeconds',
                        style: TextStyle(
                          color: _remainingSeconds <= 3
                              ? const Color(0xFFFF5252)
                              : Colors.white,
                          fontSize: 52,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // ---- 分数 ----
                      Text(
                        '$_score 次',
                        style: const TextStyle(
                          color: Color(0xFFFFD700),
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const Spacer(),

                      // ---- 点击按钮 ----
                      GestureDetector(
                        onTap: _isPlaying ? _tap : _startGame,
                        onLongPress: _isPlaying ? _tap : null,
                        child: AnimatedBuilder(
                          animation: _scaleAnim,
                          builder: (context, child) => Transform.scale(
                            scale: _scaleAnim.value,
                            child: child,
                          ),
                          child: Container(
                            width: _isPlaying ? 200 : 180,
                            height: _isPlaying ? 200 : 180,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFFFA709A),
                                  Color(0xFFFEE140),
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFFA709A)
                                      .withValues(alpha: 0.5),
                                  blurRadius: 30,
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                _isPlaying ? '👆' : '开始',
                                style: TextStyle(
                                  fontSize: _isPlaying ? 64 : 32,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      const Spacer(),

                      // ---- 提示 ----
                      Padding(
                        padding: const EdgeInsets.only(bottom: 32),
                        child: Text(
                          _isPlaying ? '疯狂点击！' : '点击圆形开始',
                          style: const TextStyle(
                              color: Colors.white38, fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
