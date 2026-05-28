import 'dart:math';

/// 单张卡片
class MemoryCard {
  final int id;       // 配对的 ID（相同 ID 表示一对）
  final String emoji;
  bool isFlipped;
  bool isMatched;

  MemoryCard({
    required this.id,
    required this.emoji,
    this.isFlipped = false,
    this.isMatched = false,
  });
}

/// 记忆翻牌游戏状态
class MemoryMatchGame {
  static const int gridCols = 4;
  static const int gridRows = 4;
  static const int totalCards = gridCols * gridRows;

  final List<MemoryCard> cards;
  final List<int> _flippedIndices;
  int _matchedPairs;
  int _attempts;
  bool _isProcessing;

  MemoryMatchGame()
      : cards = [],
        _flippedIndices = [],
        _matchedPairs = 0,
        _attempts = 0,
        _isProcessing = false {
    _initCards();
  }

  static const List<String> _emojis = [
    '🐶', '🐱', '🐼', '🦊',
    '🐸', '🐵', '🐧', '🐰',
  ];

  void _initCards() {
    cards.clear();
    // 每个 emoji 出现两次
    for (int i = 0; i < _emojis.length; i++) {
      cards.add(MemoryCard(id: i, emoji: _emojis[i]));
      cards.add(MemoryCard(id: i, emoji: _emojis[i]));
    }
    cards.shuffle(Random());
  }

  int get matchedPairs => _matchedPairs;
  int get totalPairs => totalCards ~/ 2;
  int get attempts => _attempts;
  bool get isProcessing => _isProcessing;
  bool get isWon => _matchedPairs == totalPairs;

  /// 翻开一张卡片，返回是否需要等待配对动画
  bool flipCard(int index) {
    if (index < 0 || index >= totalCards) return false;
    if (_isProcessing) return false;
    if (cards[index].isFlipped || cards[index].isMatched) return false;

    cards[index].isFlipped = true;
    _flippedIndices.add(index);

    if (_flippedIndices.length == 2) {
      _attempts++;
      _isProcessing = true;
      return true; // 需要检查配对
    }
    return false;
  }

  /// 检查当前两张卡片是否配对
  /// 返回 true = 配对成功
  bool checkMatch() {
    if (_flippedIndices.length != 2) return false;

    final first = cards[_flippedIndices[0]];
    final second = cards[_flippedIndices[1]];

    if (first.id == second.id) {
      first.isMatched = true;
      second.isMatched = true;
      _matchedPairs++;
      _flippedIndices.clear();
      _isProcessing = false;
      return true;
    }
    return false;
  }

  /// 翻转回背面
  void resetFlipped() {
    for (final i in _flippedIndices) {
      cards[i].isFlipped = false;
    }
    _flippedIndices.clear();
    _isProcessing = false;
  }
}
