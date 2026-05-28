import 'dart:math';
import 'dart:collection';

enum Direction { up, down, left, right }

/// 贪吃蛇游戏状态
class SnakeGame {
  static const int cols = 15;
  static const int rows = 15;

  final List<Point<int>> _snake;
  Point<int> _food;
  Direction _direction;
  Direction _nextDirection;
  bool _gameOver;
  bool _isPaused;
  int _score;
  final Random _random;

  SnakeGame()
      : _snake = [Point(7, 7), Point(6, 7), Point(5, 7)],
        _food = const Point(0, 0),
        _direction = Direction.right,
        _nextDirection = Direction.right,
        _gameOver = false,
        _isPaused = false,
        _score = 0,
        _random = Random() {
    _spawnFood();
  }

  List<Point<int>> get snake => UnmodifiableListView(_snake);
  Point<int> get food => _food;
  Direction get direction => _direction;
  bool get gameOver => _gameOver;
  bool get isPaused => _isPaused;
  int get score => _score;
  static int highScore = 0;

  void setDirection(Direction dir) {
    // 不允许反向
    if ((_direction == Direction.up && dir == Direction.down) ||
        (_direction == Direction.down && dir == Direction.up) ||
        (_direction == Direction.left && dir == Direction.right) ||
        (_direction == Direction.right && dir == Direction.left)) {
      return;
    }
    _nextDirection = dir;
  }

  void togglePause() {
    if (!_gameOver) _isPaused = !_isPaused;
  }

  /// 执行一步
  bool tick() {
    if (_gameOver || _isPaused) return false;

    _direction = _nextDirection;

    final head = _snake.first;
    Point<int> newHead;
    switch (_direction) {
      case Direction.up:
        newHead = Point(head.x, head.y - 1);
        break;
      case Direction.down:
        newHead = Point(head.x, head.y + 1);
        break;
      case Direction.left:
        newHead = Point(head.x - 1, head.y);
        break;
      case Direction.right:
        newHead = Point(head.x + 1, head.y);
        break;
    }

    // 检查撞墙
    if (newHead.x < 0 || newHead.x >= cols ||
        newHead.y < 0 || newHead.y >= rows) {
      _gameOver = true;
      if (_score > highScore) highScore = _score;
      return true;
    }

    // 检查撞自己
    if (_snake.contains(newHead)) {
      _gameOver = true;
      if (_score > highScore) highScore = _score;
      return true;
    }

    _snake.insert(0, newHead);

    // 检查吃到食物
    if (newHead == _food) {
      _score++;
      _spawnFood();
    } else {
      _snake.removeLast();
    }

    return true;
  }

  void _spawnFood() {
    final occupied = _snake.toSet();
    final available = <Point<int>>[];
    for (int x = 0; x < cols; x++) {
      for (int y = 0; y < rows; y++) {
        final p = Point(x, y);
        if (!occupied.contains(p)) available.add(p);
      }
    }
    if (available.isNotEmpty) {
      _food = available[_random.nextInt(available.length)];
    }
  }
}
