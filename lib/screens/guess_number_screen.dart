import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../games/guess_number/guess_number_game.dart';

class GuessNumberScreen extends StatefulWidget {
  const GuessNumberScreen({super.key});

  @override
  State<GuessNumberScreen> createState() => _GuessNumberScreenState();
}

class _GuessNumberScreenState extends State<GuessNumberScreen> {
  late GuessNumberGame _game;
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  String _hint = '输入一个 1~100 之间的数字';
  int? _lastResult;

  @override
  void initState() {
    super.initState();
    _game = GuessNumberGame();
  }

  void _restart() {
    setState(() {
      _game = GuessNumberGame();
      _hint = '输入一个 1~100 之间的数字';
      _lastResult = null;
      _controller.clear();
    });
    _focusNode.requestFocus();
  }

  void _submitGuess() {
    final text = _controller.text.trim();
    final number = int.tryParse(text);
    if (number == null || number < 1 || number > 100) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入 1~100 之间的整数')),
      );
      return;
    }

    final result = _game.guess(number);
    setState(() {
      _lastResult = result;
      switch (result) {
        case -1:
          _hint = '⬆️ 小了，再大一点！';
          break;
        case 1:
          _hint = '⬇️ 大了，再小一点！';
          break;
        case 0:
          _hint = '🎉 恭喜！猜中了！共用了 ${_game.guessCount} 次';
          break;
      }
      _controller.clear();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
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
                    IconButton(
                      icon: const Icon(Icons.refresh_rounded,
                          color: Colors.white70, size: 26),
                      onPressed: _restart,
                      tooltip: '重新开始',
                    ),
                  ],
                ),
              ),

              // ---- 标题区域 ----
              Padding(
                padding: const EdgeInsets.only(top: 20, bottom: 12),
                child: Column(
                  children: [
                    const Text('🔢', style: TextStyle(fontSize: 64)),
                    const SizedBox(height: 8),
                    Text(
                      '猜数字',
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      '1 ~ 100',
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                  ],
                ),
              ),

              // ---- 输入区域 ----
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        focusNode: _focusNode,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        style: const TextStyle(
                            color: Colors.white, fontSize: 22),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white.withValues(alpha: 0.12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                          hintText: '输入数字',
                          hintStyle:
                              TextStyle(color: Colors.white.withValues(alpha: 0.4)),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 14),
                        ),
                        onSubmitted: (_) => _submitGuess(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Material(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: _game.isFinished ? null : _submitGuess,
                        child: const Padding(
                          padding: EdgeInsets.all(14),
                          child: Icon(Icons.send_rounded,
                              color: Colors.white, size: 26),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ---- 提示信息 ----
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
                child: Text(
                  _hint,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _game.isFinished
                        ? const Color(0xFFFFD700)
                        : Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              // ---- 已猜次数 ----
              if (_game.guessCount > 0 && !_game.isFinished)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '已猜 ${_game.guessCount} 次',
                    style: const TextStyle(color: Colors.white54, fontSize: 14),
                  ),
                ),

              // ---- 猜测历史 ----
              Expanded(
                child: _game.guesses.isEmpty
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 40, vertical: 12),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                    16, 12, 16, 4),
                                child: Text(
                                  '猜测记录',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.6),
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              const Divider(
                                  color: Colors.white12, height: 1),
                              Expanded(
                                child: ListView.builder(
                                  padding: const EdgeInsets.all(8),
                                  itemCount: _game.guesses.length,
                                  itemBuilder: (context, index) {
                                    final g = _game.guesses[index];
                                    final isLast =
                                        index == _game.guesses.length - 1;
                                    String icon;
                                    if (g == _game.target) {
                                      icon = '🎯';
                                    } else if (g < _game.target) {
                                      icon = '⬆️';
                                    } else {
                                      icon = '⬇️';
                                    }
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 2),
                                      child: Row(
                                        children: [
                                          SizedBox(
                                            width: 30,
                                            child: Text(
                                              '${index + 1}.',
                                              style: const TextStyle(
                                                  color: Colors.white38,
                                                  fontSize: 14),
                                            ),
                                          ),
                                          Text('$icon  $g',
                                              style: TextStyle(
                                                color: isLast
                                                    ? Colors.white
                                                    : Colors.white70,
                                                fontSize: 15,
                                                fontWeight: isLast
                                                    ? FontWeight.bold
                                                    : FontWeight.normal,
                                              )),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
