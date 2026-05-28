import 'tic_tac_toe_game.dart';

/// 井字棋 AI（使用 Minimax 算法）
class TicTacToeAI {
  final TicTacToePiece aiPiece;

  TicTacToeAI(this.aiPiece);

  TicTacToePiece get _opponent =>
      aiPiece == TicTacToePiece.x ? TicTacToePiece.o : TicTacToePiece.x;

  /// 计算最佳走法
  (int, int)? getBestMove(TicTacToeGame game) {
    final empties = game.getEmptyPositions();
    if (empties.isEmpty) return null;

    int bestScore = -1000;
    (int, int)? bestMove;

    for (final (r, c) in empties) {
      final g = TicTacToeGame.clone(game);
      g.placePiece(r, c);
      final score = _minimax(g, 0, false);

      if (score > bestScore) {
        bestScore = score;
        bestMove = (r, c);
      }
    }

    return bestMove;
  }

  int _minimax(TicTacToeGame game, int depth, bool isMaximizing) {
    // 终止条件
    if (game.winner == aiPiece) return 10 - depth;
    if (game.winner == _opponent) return depth - 10;
    if (game.isFull) return 0;

    if (isMaximizing) {
      int best = -1000;
      for (final (r, c) in game.getEmptyPositions()) {
        final g = TicTacToeGame.clone(game);
        g.placePiece(r, c);
        best = best > _minimax(g, depth + 1, false) ? best : _minimax(g, depth + 1, false);
      }
      return best;
    } else {
      int best = 1000;
      for (final (r, c) in game.getEmptyPositions()) {
        final g = TicTacToeGame.clone(game);
        g.placePiece(r, c);
        best = best < _minimax(g, depth + 1, true) ? best : _minimax(g, depth + 1, true);
      }
      return best;
    }
  }
}
