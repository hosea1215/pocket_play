/// 棋子
enum TicTacToePiece { empty, x, o }

/// 井字棋游戏状态
class TicTacToeGame {
  static const int size = 3;

  final List<List<TicTacToePiece>> board;
  TicTacToePiece currentPlayer;
  TicTacToePiece? winner;
  int moveCount;
  bool _gameOver;

  TicTacToeGame()
      : board = List.generate(
          size,
          (_) => List.filled(size, TicTacToePiece.empty),
        ),
        currentPlayer = TicTacToePiece.x,
        moveCount = 0,
        _gameOver = false;

  TicTacToeGame.clone(TicTacToeGame other)
      : board = other.board
            .map((r) => List<TicTacToePiece>.from(r))
            .toList(),
        currentPlayer = other.currentPlayer,
        winner = other.winner,
        moveCount = other.moveCount,
        _gameOver = other._gameOver;

  bool get gameOver => _gameOver || winner != null || isFull;
  bool get isFull => moveCount >= size * size;

  /// 落子
  bool placePiece(int row, int col) {
    if (row < 0 || row >= size || col < 0 || col >= size) return false;
    if (board[row][col] != TicTacToePiece.empty || gameOver) return false;

    board[row][col] = currentPlayer;
    moveCount++;

    if (_checkWin(row, col, currentPlayer)) {
      winner = currentPlayer;
      _gameOver = true;
    } else if (isFull) {
      _gameOver = true;
    } else {
      currentPlayer =
          currentPlayer == TicTacToePiece.x ? TicTacToePiece.o : TicTacToePiece.x;
    }
    return true;
  }

  bool _checkWin(int row, int col, TicTacToePiece piece) {
    // 检查行
    if (board[row].every((p) => p == piece)) return true;
    // 检查列
    if (board.every((r) => r[col] == piece)) return true;
    // 检查对角线
    if (row == col && board.every((r) => r[board.indexOf(r)] == piece)) {
      return true;
    }
    // 检查反对角线
    if (row + col == size - 1 &&
        board.every((r) => r[size - 1 - board.indexOf(r)] == piece)) {
      return true;
    }
    return false;
  }

  /// 获取所有空位
  List<(int, int)> getEmptyPositions() {
    final positions = <(int, int)>[];
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        if (board[r][c] == TicTacToePiece.empty) {
          positions.add((r, c));
        }
      }
    }
    return positions;
  }
}
