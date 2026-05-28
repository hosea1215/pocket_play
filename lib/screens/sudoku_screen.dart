import 'dart:async';
import 'package:flutter/material.dart';
import '../games/sudoku/sudoku_game.dart';
import '../games/sudoku/sudoku_generator.dart';

class SudokuScreen extends StatefulWidget {
  const SudokuScreen({super.key});

  @override
  State<SudokuScreen> createState() => _SudokuScreenState();
}

class _SudokuScreenState extends State<SudokuScreen> {
  late SudokuBoard _board;
  final SudokuGenerator _generator = SudokuGenerator();
  SudokuDifficulty _difficulty = SudokuDifficulty.medium;

  int? _selectedRow;
  int? _selectedCol;
  bool _pencilMode = false;
  final bool _showConflicts = true;

  int _timerSeconds = 0;
  Timer? _timer;
  bool _isCompleted = false;
  int _hintCount = 0;
  int _errorCount = 0;

  // 撤销栈
  final List<_UndoEntry> _undoStack = [];

  @override
  void initState() {
    super.initState();
    _startNewGame();
  }

  void _startNewGame() {
    final (puzzle, _) = _generator.generate(_difficulty);
    _board = SudokuBoard();
    _board.loadPuzzle(puzzle);
    _selectedRow = null;
    _selectedCol = null;
    _pencilMode = false;
    _isCompleted = false;
    _hintCount = 0;
    _errorCount = 0;
    _undoStack.clear();
    _timer?.cancel();
    _timerSeconds = 0;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_isCompleted) setState(() => _timerSeconds++);
    });
    setState(() {});
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _onCellTap(int row, int col) {
    if (_isCompleted) return;
    if (_board.fixed[row][col]) {
      // 选中预填格也能看到行列宫高亮
      setState(() {
        _selectedRow = row;
        _selectedCol = col;
      });
      return;
    }
    setState(() {
      _selectedRow = row;
      _selectedCol = col;
    });
  }

  void _onNumberPress(int num) {
    if (_selectedRow == null || _selectedCol == null) return;
    if (_isCompleted) return;

    final r = _selectedRow!;
    final c = _selectedCol!;
    if (_board.fixed[r][c]) return;

    setState(() {
      if (_pencilMode) {
        _board.togglePencilMark(r, c, num);
      } else {
        // 保存撤销
        _undoStack.add(_UndoEntry(r, c, _board.cells[r][c],
            Set.from(_board.pencilMarks[r][c])));

        _board.setCell(r, c, num);

        // 检查冲突
        if (_showConflicts && _board.isConflicting(r, c)) {
          _errorCount++;
        }

        // 检查完成
        if (_board.isComplete()) {
          _isCompleted = true;
          _timer?.cancel();
        }
      }
    });
  }

  void _onErase() {
    if (_selectedRow == null || _selectedCol == null) return;
    if (_isCompleted) return;
    final r = _selectedRow!;
    final c = _selectedCol!;
    if (_board.fixed[r][c]) return;

    setState(() {
      _undoStack
          .add(_UndoEntry(r, c, _board.cells[r][c], Set.from(_board.pencilMarks[r][c])));
      _board.eraseCell(r, c);
    });
  }

  void _onUndo() {
    if (_undoStack.isEmpty) return;
    setState(() {
      final entry = _undoStack.removeLast();
      _board.cells[entry.row][entry.col] = entry.value;
      _board.pencilMarks[entry.row][entry.col] = entry.pencilMarks;
      _selectedRow = entry.row;
      _selectedCol = entry.col;
    });
  }

  void _onHint() {
    if (_isCompleted) return;
    if (_board.isComplete()) return;
    setState(() {
      if (SudokuSolver.getHint(_board)) {
        _hintCount++;
        if (_board.isComplete()) {
          _isCompleted = true;
          _timer?.cancel();
        }
      }
    });
  }

  void _showNewGameDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        title: const Text('新游戏', style: TextStyle(color: Colors.white)),
        content: const Text('确定要放弃当前进度开始新游戏吗？',
            style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _startNewGame();
            },
            child: const Text('确定', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  String _formatTime(int secs) {
    final m = secs ~/ 60;
    final s = secs % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0F0C29), Color(0xFF302B63), Color(0xFF24243E)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // ---- 顶部栏 ----
              _buildTopBar(),
              // ---- 状态信息 ----
              _buildStatusBar(),
              // ---- 棋盘 ----
              Expanded(child: _buildBoard()),
              // ---- 底部数字键盘 ----
              _buildNumberPad(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 26),
            onPressed: () {
              _timer?.cancel();
              Navigator.of(context).pop();
            },
          ),
          const SizedBox(width: 4),
          // 难度选择
          GestureDetector(
            onTap: _showDifficultyPicker,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: _difficultyColor().withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _difficultyColor(), width: 1.5),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.auto_awesome,
                      color: _difficultyColor(), size: 16),
                  const SizedBox(width: 4),
                  Text(
                    _difficulty.label,
                    style: TextStyle(
                        color: _difficultyColor(),
                        fontWeight: FontWeight.bold,
                        fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          // 计时器
          Icon(Icons.timer_outlined, color: Colors.white54, size: 18),
          const SizedBox(width: 4),
          Text(
            _formatTime(_timerSeconds),
            style: const TextStyle(color: Colors.white70, fontSize: 15, fontWeight: FontWeight.w500),
          ),
          const SizedBox(width: 12),
          // 提示按钮
          _iconBtn(Icons.lightbulb_outline, '提示', _onHint),
          // 撤销按钮
          _iconBtn(Icons.undo_rounded, '撤销', _onUndo),
          // 新游戏
          _iconBtn(Icons.refresh_rounded, '重置', _showNewGameDialog),
        ],
      ),
    );
  }

  Widget _iconBtn(IconData icon, String tooltip, VoidCallback onTap) {
    return Tooltip(
      message: tooltip,
      child: IconButton(
        icon: Icon(icon, color: Colors.white60, size: 22),
        onPressed: onTap,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
      ),
    );
  }

  Color _difficultyColor() {
    switch (_difficulty) {
      case SudokuDifficulty.easy: return Colors.green;
      case SudokuDifficulty.medium: return Colors.orange;
      case SudokuDifficulty.hard: return Colors.redAccent;
    }
  }

  Widget _buildStatusBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          if (_isCompleted)
            const Expanded(
              child: Text('🎉 完成！', style: TextStyle(color: Color(0xFFFFD700), fontSize: 16, fontWeight: FontWeight.bold)),
            )
          else ...[
            if (_hintCount > 0)
              Text('💡$_hintCount  ', style: const TextStyle(color: Colors.white38, fontSize: 13)),
            if (_errorCount > 0)
              Text('❌$_errorCount  ', style: const TextStyle(color: Colors.white38, fontSize: 13)),
            Text('${_board.fixed.expand((r) => r).where((b) => b).length} 格预填',
                style: const TextStyle(color: Colors.white24, fontSize: 13)),
          ],
          const Spacer(),
          // 铅笔模式切换
          if (!_isCompleted)
            GestureDetector(
              onTap: () => setState(() => _pencilMode = !_pencilMode),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _pencilMode
                      ? Colors.white.withValues(alpha: 0.15)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _pencilMode ? Colors.white54 : Colors.white24,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.edit_note, color: _pencilMode ? Colors.white : Colors.white38, size: 16),
                    const SizedBox(width: 4),
                    Text('铅笔', style: TextStyle(color: _pencilMode ? Colors.white : Colors.white38, fontSize: 13)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBoard() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxSize = constraints.maxWidth < constraints.maxHeight
            ? constraints.maxWidth
            : constraints.maxHeight;
        final cellSize = (maxSize - 16) / 9;
        final boardSize = cellSize * 9 + 8; // 8px padding each side

        return Center(
          child: SizedBox(
            width: boardSize + 16,
            height: boardSize + 16,
            child: CustomPaint(
              painter: _SudokuBoardPainter(
                board: _board,
                cellSize: cellSize,
                selectedRow: _selectedRow,
                selectedCol: _selectedCol,
                showConflicts: _showConflicts,
              ),
              child: GestureDetector(
                onTapDown: (details) {
                  final local = details.localPosition;
                  final col = ((local.dx - 8) / cellSize).floor();
                  final row = ((local.dy - 8) / cellSize).floor();
                  if (row >= 0 && row < 9 && col >= 0 && col < 9) {
                    _onCellTap(row, col);
                  }
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildNumberPad() {
    return Container(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 数字行 1-9
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: List.generate(9, (i) {
                final num = i + 1;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(3),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: () => _onNumberPress(num),
                        child: Container(
                          height: 40,
                          decoration: BoxDecoration(
                            color: _pencilMode
                                ? Colors.white.withValues(alpha: 0.08)
                                : Colors.white.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '$num',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 4),
          // 功能按钮行
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Row(
              children: [
                Expanded(
                  child: _functionBtn(
                    Icons.backspace_outlined,
                    '擦除',
                    _onErase,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _functionBtn(IconData icon, String label, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.all(3),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Container(
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: Colors.white54, size: 18),
                const SizedBox(width: 6),
                Text(label,
                    style: const TextStyle(color: Colors.white54, fontSize: 14)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDifficultyPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E2E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('选择难度',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                ...SudokuDifficulty.values.map((d) => Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        Navigator.pop(ctx);
                        if (_difficulty != d) {
                          _difficulty = d;
                          _startNewGame();
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: _difficulty == d
                              ? _difficultyColor().withValues(alpha: 0.3)
                              : Colors.white.withValues(alpha: 0.05),
                          border: _difficulty == d
                              ? Border.all(color: _difficultyColor(), width: 2)
                              : null,
                        ),
                        child: Row(
                          children: [
                            Text(d.label,
                                style: TextStyle(
                                    color: _difficulty == d
                                        ? _difficultyColor()
                                        : Colors.white70,
                                    fontSize: 18,
                                    fontWeight: _difficulty == d
                                        ? FontWeight.bold
                                        : FontWeight.normal)),
                            const Spacer(),
                            if (_difficulty == d)
                              Icon(Icons.check_circle,
                                  color: _difficultyColor(), size: 22),
                          ],
                        ),
                      ),
                    ),
                  ),
                )),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// 撤销条目
class _UndoEntry {
  final int row, col;
  final int value;
  final Set<int> pencilMarks;
  _UndoEntry(this.row, this.col, this.value, this.pencilMarks);
}

/// 棋盘绘制器
class _SudokuBoardPainter extends CustomPainter {
  final SudokuBoard board;
  final double cellSize;
  final int? selectedRow;
  final int? selectedCol;
  final bool showConflicts;

  _SudokuBoardPainter({
    required this.board,
    required this.cellSize,
    this.selectedRow,
    this.selectedCol,
    this.showConflicts = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const padding = 8.0;

    // ---- 棋盘底色 ----
    final boardRect = Rect.fromLTWH(0, 0, cellSize * 9 + padding * 2, cellSize * 9 + padding * 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(boardRect, const Radius.circular(8)),
      Paint()..color = const Color(0xFFF5F0E8),
    );

    // ---- 选中高亮 ----
    if (selectedRow != null && selectedCol != null) {
      // 同行/列/宫淡色高亮
      final highlightPaint = Paint()..color = const Color(0x4081D4FA);
      for (int r = 0; r < 9; r++) {
        for (int c = 0; c < 9; c++) {
          bool highlight = false;
          if (r == selectedRow || c == selectedCol) highlight = true;
          if (r ~/ 3 == selectedRow! ~/ 3 && c ~/ 3 == selectedCol! ~/ 3) highlight = true;
          if (highlight && !(r == selectedRow && c == selectedCol)) {
            canvas.drawRect(
              Rect.fromLTWH(
                padding + c * cellSize,
                padding + r * cellSize,
                cellSize,
                cellSize,
              ),
              highlightPaint,
            );
          }
        }
      }
      // 选中格
      canvas.drawRect(
        Rect.fromLTWH(
          padding + selectedCol! * cellSize,
          padding + selectedRow! * cellSize,
          cellSize,
          cellSize,
        ),
        Paint()..color = const Color(0x6081D4FA),
      );
    }

    // ---- 网格线 ----
    final thinPaint = Paint()
      ..color = const Color(0xFFBBBBBB)
      ..strokeWidth = 0.5;
    final thickPaint = Paint()
      ..color = const Color(0xFF333333)
      ..strokeWidth = 2.0;

    for (int i = 0; i <= 9; i++) {
      final isThick = i % 3 == 0;
      final p = isThick ? thickPaint : thinPaint;
      final x = padding + i * cellSize;
      final y = padding + i * cellSize;
      // 横线
      canvas.drawLine(Offset(padding, y), Offset(padding + 9 * cellSize, y), p);
      // 竖线
      canvas.drawLine(Offset(x, padding), Offset(x, padding + 9 * cellSize), p);
    }

    // ---- 数字 ----
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        final val = board.cells[r][c];
        final isFixed = board.fixed[r][c];
        final hasConflict = showConflicts && val != 0 && board.isConflicting(r, c);
        final isSelected = r == selectedRow && c == selectedCol;

        if (val != 0) {
          final text = TextPainter(
            text: TextSpan(
              text: '$val',
              style: TextStyle(
                color: hasConflict
                    ? const Color(0xFFE53935)
                    : isFixed
                        ? const Color(0xFF1A237E)
                        : const Color(0xFF1565C0),
                fontSize: cellSize * 0.5,
                fontWeight: isFixed ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          text.paint(
            canvas,
            Offset(
              padding + c * cellSize + (cellSize - text.width) / 2,
              padding + r * cellSize + (cellSize - text.height) / 2,
            ),
          );
        } else if (board.pencilMarks[r][c].isNotEmpty) {
          // 铅笔标记
          final marks = board.pencilMarks[r][c];
          final markSize = cellSize / 3.5;
          for (final m in marks) {
            final subR = (m - 1) ~/ 3;
            final subC = (m - 1) % 3;
            final text = TextPainter(
              text: TextSpan(
                text: '$m',
                style: TextStyle(
                  color: const Color(0xFF888888),
                  fontSize: markSize,
                ),
              ),
              textDirection: TextDirection.ltr,
            )..layout();
            text.paint(
              canvas,
              Offset(
                padding + c * cellSize + subC * cellSize / 3 + (cellSize / 3 - text.width) / 2,
                padding + r * cellSize + subR * cellSize / 3 + (cellSize / 3 - text.height) / 2,
              ),
            );
          }
        }

        // 选中边框
        if (isSelected) {
          canvas.drawRect(
            Rect.fromLTWH(
              padding + c * cellSize,
              padding + r * cellSize,
              cellSize,
              cellSize,
            ),
            Paint()
              ..color = const Color(0xFF2196F3)
              ..strokeWidth = 2.5
              ..style = PaintingStyle.stroke,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SudokuBoardPainter oldDelegate) => true;
}
