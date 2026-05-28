import 'dart:math';

/// 数独棋盘状态
class SudokuBoard {
  static const int size = 9;
  static const int boxSize = 3;

  /// 当前数字 (0 = 空)
  final List<List<int>> cells;

  /// 初始预填数字 (不可编辑)
  final List<List<bool>> fixed;

  /// 铅笔标记 (候选数)
  final List<List<Set<int>>> pencilMarks;

  SudokuBoard()
      : cells = List.generate(size, (_) => List.filled(size, 0)),
        fixed = List.generate(size, (_) => List.filled(size, false)),
        pencilMarks = List.generate(
          size,
          (_) => List.generate(size, (_) => <int>{}),
        );

  SudokuBoard.clone(SudokuBoard other)
      : cells = other.cells.map((r) => List<int>.from(r)).toList(),
        fixed = other.fixed.map((r) => List<bool>.from(r)).toList(),
        pencilMarks = other.pencilMarks
            .map((r) => r.map((s) => Set<int>.from(s)).toList())
            .toList();

  /// 从解谜数据加载 (0=空格)
  void loadPuzzle(List<List<int>> puzzle) {
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        cells[r][c] = puzzle[r][c];
        fixed[r][c] = puzzle[r][c] != 0;
        pencilMarks[r][c].clear();
      }
    }
  }

  /// 写入数字 (只允许空格)
  bool setCell(int row, int col, int num) {
    if (row < 0 || row >= size || col < 0 || col >= size) return false;
    if (fixed[row][col]) return false;
    if (num < 0 || num > 9) return false;
    cells[row][col] = num;
    pencilMarks[row][col].clear();
    return true;
  }

  /// 擦除数字
  bool eraseCell(int row, int col) {
    if (fixed[row][col]) return false;
    cells[row][col] = 0;
    return true;
  }

  /// 切换铅笔标记
  bool togglePencilMark(int row, int col, int num) {
    if (fixed[row][col]) return false;
    if (cells[row][col] != 0) return false; // 有数字时不能标候选
    if (pencilMarks[row][col].contains(num)) {
      pencilMarks[row][col].remove(num);
    } else {
      pencilMarks[row][col].add(num);
    }
    return true;
  }

  /// 检查当前数字是否与同行/列/宫冲突
  bool isConflicting(int row, int col) {
    final val = cells[row][col];
    if (val == 0) return false;

    // 同行
    for (int c = 0; c < size; c++) {
      if (c != col && cells[row][c] == val) return true;
    }
    // 同列
    for (int r = 0; r < size; r++) {
      if (r != row && cells[r][col] == val) return true;
    }
    // 同宫
    final br = row ~/ boxSize * boxSize;
    final bc = col ~/ boxSize * boxSize;
    for (int r = br; r < br + boxSize; r++) {
      for (int c = bc; c < bc + boxSize; c++) {
        if ((r != row || c != col) && cells[r][c] == val) return true;
      }
    }
    return false;
  }

  /// 棋盘是否全部填完且无冲突
  bool isComplete() {
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        if (cells[r][c] == 0) return false;
        if (isConflicting(r, c)) return false;
      }
    }
    return true;
  }

  /// 获取某格的候选数
  Set<int> getCandidates(int row, int col) {
    if (cells[row][col] != 0) return {};
    final used = <int>{};
    // 同行
    for (int c = 0; c < size; c++) {
      if (cells[row][c] != 0) used.add(cells[row][c]);
    }
    // 同列
    for (int r = 0; r < size; r++) {
      if (cells[r][col] != 0) used.add(cells[r][col]);
    }
    // 同宫
    final br = row ~/ boxSize * boxSize;
    final bc = col ~/ boxSize * boxSize;
    for (int r = br; r < br + boxSize; r++) {
      for (int c = bc; c < bc + boxSize; c++) {
        if (cells[r][c] != 0) used.add(cells[r][c]);
      }
    }
    return {1, 2, 3, 4, 5, 6, 7, 8, 9}.difference(used);
  }
}

/// 回溯求解器
class SudokuSolver {
  /// 找到一个解
  static bool solve(SudokuBoard board) {
    return _solve(board, 1) > 0;
  }

  /// 计算解的个数 (最多搜到 maxCount)
  static int countSolutions(SudokuBoard board, {int maxCount = 2}) {
    return _solve(board, maxCount);
  }

  static int _solve(SudokuBoard board, int maxCount) {
    // 找候选数最少的空格
    int targetRow = -1;
    int targetCol = -1;
    int minCandidates = 10;
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        if (board.cells[r][c] == 0) {
          final candidates = board.getCandidates(r, c);
          if (candidates.length < minCandidates) {
            minCandidates = candidates.length;
            targetRow = r;
            targetCol = c;
            if (candidates.length == 1) break;
          }
        }
      }
      if (minCandidates == 1) break;
    }

    // 没有空格 → 找到一个完整解
    if (targetRow == -1) return 1;

    int count = 0;
    final candidates = board.getCandidates(targetRow, targetCol);
    final shuffled = candidates.toList()..shuffle(Random());

    for (final num in shuffled) {
      board.cells[targetRow][targetCol] = num;
      count += _solve(board, maxCount - count);
      board.cells[targetRow][targetCol] = 0;
      if (count >= maxCount) break;
    }
    return count;
  }

  /// 获取一个提示 (随机选一个空格填上正确数字)
  static bool getHint(SudokuBoard board) {
    // 先保存当前状态
    final snapshot = SudokuBoard.clone(board);
    if (!solve(snapshot)) return false; // 没有解
    
    // 找一个空格填解
    final empties = <int>[];
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        if (board.cells[r][c] == 0) {
          empties.add(r * 9 + c);
        }
      }
    }
    if (empties.isEmpty) return false;
    
    final idx = empties[Random().nextInt(empties.length)];
    final r = idx ~/ 9;
    final c = idx % 9;
    board.cells[r][c] = snapshot.cells[r][c];
    board.pencilMarks[r][c].clear();
    return true;
  }
}
