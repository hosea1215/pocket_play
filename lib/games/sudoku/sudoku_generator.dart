import 'dart:math';
import 'sudoku_game.dart';

/// 数独难度
enum SudokuDifficulty {
  easy('🟢 简单', 36, 40),
  medium('🟡 中等', 30, 34),
  hard('🔴 困难', 24, 28);

  final String label;
  final int minClues;
  final int maxClues;
  const SudokuDifficulty(this.label, this.minClues, this.maxClues);
}

/// 数独盘面生成器
class SudokuGenerator {
  final Random _random = Random();

  /// 生成一个随机数独谜题
  /// 返回 (解谜盘面, 完整解答)
  (List<List<int>> puzzle, List<List<int>> solution) generate(
      SudokuDifficulty difficulty) {
    // 1. 生成完整解
    final solution = _generateSolution();

    // 2. 按难度的目标空格数挖洞
    final targetClues =
        difficulty.minClues +
        _random.nextInt(difficulty.maxClues - difficulty.minClues + 1);
    final targetEmpties = 81 - targetClues;

    // 3. 创建谜盘并挖洞（验证唯一解）
    final puzzle = solution.map((r) => List<int>.from(r)).toList();
    _carveHoles(puzzle, solution, targetEmpties);

    return (puzzle, solution);
  }

  /// 回溯法生成一个完整有效解
  List<List<int>> _generateSolution() {
    final board = SudokuBoard();
    // 随机填入几个数字加速求解
    _seedBoard(board);
    SudokuSolver.solve(board);
    return board.cells.map((r) => List<int>.from(r)).toList();
  }

  /// 随机预填几个数字来种子化
  void _seedBoard(SudokuBoard board) {
    // 随机填 9~12 个互不冲突的数字
    final positions = <int>[];
    for (int i = 0; i < 81; i++) { positions.add(i); }
    positions.shuffle(_random);

    int placed = 0;
    for (final idx in positions) {
      if (placed >= 12) break;
      final r = idx ~/ 9;
      final c = idx % 9;
      final candidates = board.getCandidates(r, c);
      if (candidates.isNotEmpty) {
        final num = candidates.elementAt(_random.nextInt(candidates.length));
        board.cells[r][c] = num;
        placed++;
      }
    }
  }

  /// 挖洞：逐个移除数字并验证唯一解
  void _carveHoles(List<List<int>> puzzle, List<List<int>> solution,
      int targetEmpties) {
    final indices = <int>[];
    for (int i = 0; i < 81; i++) { indices.add(i); }
    indices.shuffle(_random);

    int removed = 0;
    for (final idx in indices) {
      if (removed >= targetEmpties) break;
      final r = idx ~/ 9;
      final c = idx % 9;
      if (puzzle[r][c] == 0) continue;

      // 暂时挖掉
      puzzle[r][c] = 0;

      // 验证唯一解
      final temp = SudokuBoard();
      temp.loadPuzzle(puzzle);
      final count = SudokuSolver.countSolutions(temp, maxCount: 2);
      if (count == 1) {
        removed++;
        // 保留挖空
      } else {
        // 恢复（多解或无解）
        puzzle[r][c] = solution[r][c];
      }
    }
  }
}
