import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum _ReactionState { waiting, ready, tooSoon, success, result }

class ReactionTestScreen extends StatefulWidget {
  const ReactionTestScreen({super.key});

  @override
  State<ReactionTestScreen> createState() => _ReactionTestScreenState();
}

class _ReactionTestScreenState extends State<ReactionTestScreen> {
  static const int _totalRounds = 5;

  _ReactionState _state = _ReactionState.waiting;
  int _currentRound = 0;
  final List<int> _times = [];
  int _highScore = 0;
  Timer? _timer;
  final Stopwatch _stopwatch = Stopwatch();
  final Random _random = Random();

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startRound() {
    setState(() => _state = _ReactionState.waiting);
    final delay = _random.nextInt(3000) + 1500; // 1.5 ~ 4.5 秒

    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: delay), () {
      if (mounted) {
        setState(() => _state = _ReactionState.ready);
        _stopwatch.reset();
        _stopwatch.start();
      }
    });
  }

  void _onTap() {
    switch (_state) {
      case _ReactionState.waiting:
        // 还没变绿就点了 → 抢跑
        _timer?.cancel();
        setState(() => _state = _ReactionState.tooSoon);
        HapticFeedback.heavyImpact();
        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) _startRound();
        });
        break;

      case _ReactionState.ready:
        _stopwatch.stop();
        final ms = _stopwatch.elapsedMilliseconds;
        _currentRound++;
        _times.add(ms);
        if (ms < _highScore || _highScore == 0) _highScore = ms;

        HapticFeedback.lightImpact();
        setState(() => _state = _ReactionState.success);

        if (_currentRound >= _totalRounds) {
          Future.delayed(const Duration(milliseconds: 800), () {
            if (mounted) setState(() => _state = _ReactionState.result);
          });
        } else {
          Future.delayed(const Duration(milliseconds: 1200), () {
            if (mounted) _startRound();
          });
        }
        break;

      case _ReactionState.tooSoon:
      case _ReactionState.success:
      case _ReactionState.result:
        // 不做反应
        break;
    }
  }

  void _restart() {
    _timer?.cancel();
    setState(() {
      _state = _ReactionState.waiting;
      _currentRound = 0;
      _times.clear();
    });
    _startRound();
  }

  String _formatMs(int ms) {
    if (ms < 100) return '$ms';
    return '${ms ~/ 1000}.${(ms % 1000) ~/ 100}';
  }

  Color _bgColor() {
    switch (_state) {
      case _ReactionState.waiting:
        return const Color(0xFFE53935);
      case _ReactionState.ready:
        return const Color(0xFF43A047);
      case _ReactionState.tooSoon:
        return const Color(0xFFFF9800);
      case _ReactionState.success:
        return const Color(0xFF1E88E5);
      case _ReactionState.result:
        return const Color(0xFF0F0C29);
    }
  }

  String _statusText() {
    switch (_state) {
      case _ReactionState.waiting:
        return '等待绿色...';
      case _ReactionState.ready:
        return '点击！';
      case _ReactionState.tooSoon:
        return '抢跑了！等待重新开始...';
      case _ReactionState.success:
        final ms = _times.last;
        return '${_formatMs(ms)}ms';
      case _ReactionState.result:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: _onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [_bgColor(), _bgColor().withValues(alpha: 0.7)],
            ),
          ),
          child: SafeArea(
            child: _state == _ReactionState.result
                ? _buildResult()
                : Column(
                    children: [
                      // ---- 顶部栏 ----
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        child: Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.arrow_back_rounded,
                                  color: Colors.white, size: 28),
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                            const Spacer(),
                            if (_currentRound > 0)
                              IconButton(
                                icon: const Icon(Icons.refresh_rounded,
                                    color: Colors.white70, size: 26),
                                onPressed: _restart,
                                tooltip: '重新开始',
                              ),
                          ],
                        ),
                      ),

                      // ---- 顶部标题 ----
                      const Padding(
                        padding: EdgeInsets.only(top: 16),
                        child: Text('⚡ 反应力测试',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '第 ${_currentRound + 1} / $_totalRounds 轮',
                        style:
                            const TextStyle(color: Colors.white54, fontSize: 14),
                      ),

                      // ---- 状态文字 ----
                      Expanded(
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _statusText(),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: _state == _ReactionState.success
                                      ? Colors.white
                                      : Colors.white,
                                  fontSize: _state == _ReactionState.ready
                                      ? 40
                                      : 28,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (_state == _ReactionState.success) ...[
                                const SizedBox(height: 40),
                                // ---- 已经完成的轮次 ----
                                ...List.generate(_times.length, (i) {
                                  final isBest = _times[i] == _highScore;
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 2),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          '第 ${i + 1} 轮:  ${_formatMs(_times[i])}ms',
                                          style: TextStyle(
                                            color: isBest
                                                ? const Color(0xFFFFD700)
                                                : Colors.white70,
                                            fontSize: 16,
                                            fontWeight: isBest
                                                ? FontWeight.bold
                                                : FontWeight.normal,
                                          ),
                                        ),
                                        if (isBest)
                                          const Text(' 👑',
                                              style: TextStyle(fontSize: 16)),
                                      ],
                                    ),
                                  );
                                }),
                              ],
                            ],
                          ),
                        ),
                      ),

                      // ---- 底部提示 ----
                      Padding(
                        padding: const EdgeInsets.only(bottom: 32),
                        child: Text(
                          _state == _ReactionState.ready
                              ? '快点击！'
                              : '看屏幕变色后快速点击',
                          style: const TextStyle(
                              color: Colors.white38, fontSize: 14),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildResult() {
    final avg = _times.reduce((a, b) => a + b) ~/ _times.length;
    String grade;
    if (avg < 200) {
      grade = '🏆 闪电反应！';
    } else if (avg < 300) {
      grade = '🥇 非常快！';
    } else if (avg < 400) {
      grade = '🥈 不错！';
    } else if (avg < 600) {
      grade = '🥉 还可以';
    } else {
      grade = '🐢 需要多练习';
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          const SizedBox(height: 60),
          const Text('🎯', style: TextStyle(fontSize: 72)),
          const SizedBox(height: 16),
          Text(
            '测试完成',
            style: Theme.of(context)
                .textTheme
                .headlineMedium
                ?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 32),
          _statRow('平均反应', '${_formatMs(avg)}ms'),
          _statRow('最快', '${_formatMs(_highScore)}ms', highlight: true),
          _statRow('最慢', '${_formatMs(_times.reduce((a, b) => a > b ? a : b))}ms'),
          const SizedBox(height: 24),
          Text(grade,
              style: const TextStyle(
                  color: Color(0xFFFFD700),
                  fontSize: 24,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 40),
          Material(
            color: Colors.white.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: _restart,
              child: const Padding(
                padding:
                    EdgeInsets.symmetric(horizontal: 40, vertical: 14),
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
    );
  }

  Widget _statRow(String label, String value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label,
              style: const TextStyle(color: Colors.white54, fontSize: 16)),
          const SizedBox(width: 16),
          Text(value,
              style: TextStyle(
                color: highlight ? const Color(0xFFFFD700) : Colors.white,
                fontSize: 20,
                fontWeight: highlight ? FontWeight.bold : FontWeight.normal,
              )),
        ],
      ),
    );
  }
}
