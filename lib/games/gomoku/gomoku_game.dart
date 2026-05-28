library;

/// 棋盘大小
const int boardSize = 15;

/// 棋子类型
enum Piece { empty, black, white }

/// 坐标
class Position {
  final int row;
  final int col;
  const Position(this.row, this.col);
}

/// 方向
class Direction {
  final int dr;
  final int dc;
  const Direction(this.dr, this.dc);
}

/// 四个扫描方向（横、竖、正斜、反斜）
const List<Direction> directions = [
  Direction(0, 1),  // 水平
  Direction(1, 0),  // 垂直
  Direction(1, 1),  // 正斜 \
  Direction(1, -1), // 反斜 /
];

/// 五子棋游戏状态
class GomokuGame {
  final List<List<Piece>> board;
  Piece currentPlayer = Piece.black;
  Position? lastMove;
  Piece? winner;
  int moveCount = 0;

  GomokuGame()
      : board = List.generate(
          boardSize,
          (_) => List.filled(boardSize, Piece.empty),
        );

  /// 深拷贝
  GomokuGame copy() {
    final g = GomokuGame();
    for (int r = 0; r < boardSize; r++) {
      for (int c = 0; c < boardSize; c++) {
        g.board[r][c] = board[r][c];
      }
    }
    g.currentPlayer = currentPlayer;
    g.lastMove = lastMove;
    g.winner = winner;
    g.moveCount = moveCount;
    return g;
  }

  /// 落子
  bool placePiece(int row, int col) {
    if (row < 0 || row >= boardSize || col < 0 || col >= boardSize) {
      return false;
    }
    if (board[row][col] != Piece.empty || winner != null) {
      return false;
    }

    board[row][col] = currentPlayer;
    lastMove = Position(row, col);
    moveCount++;

    // 检查胜负
    if (checkWin(row, col, currentPlayer)) {
      winner = currentPlayer;
    } else {
      currentPlayer =
          currentPlayer == Piece.black ? Piece.white : Piece.black;
    }
    return true;
  }

  /// 检查当前位置是否五连
  bool checkWin(int row, int col, Piece piece) {
    for (final dir in directions) {
      int count = 1;

      // 正方向
      for (int i = 1; i < 5; i++) {
        final r = row + dir.dr * i;
        final c = col + dir.dc * i;
        if (r < 0 || r >= boardSize || c < 0 || c >= boardSize) break;
        if (board[r][c] != piece) break;
        count++;
      }

      // 反方向
      for (int i = 1; i < 5; i++) {
        final r = row - dir.dr * i;
        final c = col - dir.dc * i;
        if (r < 0 || r >= boardSize || c < 0 || c >= boardSize) break;
        if (board[r][c] != piece) break;
        count++;
      }

      if (count >= 5) return true;
    }
    return false;
  }

  /// 棋盘是否已满
  bool get isFull {
    return moveCount >= boardSize * boardSize;
  }

  /// 获取所有空位
  List<Position> getEmptyPositions() {
    final positions = <Position>[];
    for (int r = 0; r < boardSize; r++) {
      for (int c = 0; c < boardSize; c++) {
        if (board[r][c] == Piece.empty) {
          positions.add(Position(r, c));
        }
      }
    }
    return positions;
  }

  // ---------- AI 评分工具 ----------

  /// 在 [row][col] 模拟落子后，对 [piece] 在四方向上的连子进行评分
  /// [forPlayer] = true 时计算进攻分，false 时计算防守分（视为对方的棋子）
  int evaluatePosition(int row, int col, Piece piece) {
    if (board[row][col] != Piece.empty) return 0;

    int totalScore = 0;
    for (final dir in directions) {
      totalScore += _evaluateDirection(row, col, dir.dr, dir.dc, piece);
    }
    return totalScore;
  }

  /// 在四个方向上统计某个空位对某颜色棋子的评分
  /// 思路：在空位假设落子后，沿方向统计连续同色棋子数量 + 两端是否开放
  int _evaluateDirection(int row, int col, int dr, int dc, Piece piece) {
    // 沿方向统计
    int count = 1; // 假设落子
    int openEnds = 0;

    // 正方向
    bool forwardBlocked = false;
    for (int i = 1; i <= 5; i++) {
      final r = row + dr * i;
      final c = col + dc * i;
      if (r < 0 || r >= boardSize || c < 0 || c >= boardSize) {
        forwardBlocked = true;
        break;
      }
      if (board[r][c] == piece) {
        count++;
      } else if (board[r][c] == Piece.empty) {
        openEnds++;
        break;
      } else {
        forwardBlocked = true;
        break;
      }
    }

    // 反方向
    bool backwardBlocked = false;
    for (int i = 1; i <= 5; i++) {
      final r = row - dr * i;
      final c = col - dc * i;
      if (r < 0 || r >= boardSize || c < 0 || c >= boardSize) {
        backwardBlocked = true;
        break;
      }
      if (board[r][c] == piece) {
        count++;
      } else if (board[r][c] == Piece.empty) {
        openEnds++;
        break;
      } else {
        backwardBlocked = true;
        break;
      }
    }

    final blockedEnds = (forwardBlocked ? 1 : 0) + (backwardBlocked ? 1 : 0);
    final isOpen = openEnds;

    return _patternScore(count, blockedEnds, isOpen);
  }

  /// 评分表：连子数 + 堵头数 → 分数
  int _patternScore(int count, int blockedEnds, int openEnds) {
    // 五连及以上 → 赢
    if (count >= 5) return 1000000;

    if (blockedEnds == 0) {
      // 两端开放
      switch (count) {
        case 4: return 100000; // 活四
        case 3: return 10000;  // 活三
        case 2: return 1000;   // 活二
        case 1: return 100;    // 活一
      }
    } else if (blockedEnds == 1) {
      // 一端堵死
      switch (count) {
        case 4: return 10000;  // 冲四
        case 3: return 1000;   // 眠三
        case 2: return 100;    // 眠二
        case 1: return 10;
      }
    }
    // 两端堵死
    return 0;
  }
}
