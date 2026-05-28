import 'dart:math';

/// 猜数字游戏状态
class GuessNumberGame {
  final int target;
  final List<int> guesses;
  final int maxNumber;
  bool _isFinished;

  GuessNumberGame({this.maxNumber = 100})
      : target = Random().nextInt(100) + 1,
        guesses = [],
        _isFinished = false;

  bool get isFinished => _isFinished;
  int get guessCount => guesses.length;

  /// 返回 -1 太小，0 正确，1 太大
  int guess(int number) {
    if (_isFinished) return 0;
    guesses.add(number);
    if (number == target) {
      _isFinished = true;
      return 0;
    }
    return number < target ? -1 : 1;
  }

  int get lastGuess => guesses.isNotEmpty ? guesses.last : -1;
}
