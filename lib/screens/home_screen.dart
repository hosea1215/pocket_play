import 'package:flutter/material.dart';
import '../data/games.dart';
import '../models/game_entry.dart';
import 'game_placeholder_screen.dart';
import 'gomoku_screen.dart';
import 'sudoku_screen.dart';
import 'guess_number_screen.dart';
import 'memory_match_screen.dart';
import 'reaction_test_screen.dart';
import 'tic_tac_toe_screen.dart';
import 'snake_screen.dart';
import 'tap_frenzy_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0F0C29),
              Color(0xFF302B63),
              Color(0xFF24243E),
            ],
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              // ---- 顶部标题栏 ----
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 40, 20, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '🎮 口袋游趣',
                        style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 32,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '轻量小游戏合集 · 选一个玩吧！',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ---- 游戏列表顶部间距 ----
              const SliverToBoxAdapter(child: SizedBox(height: 10)),

              // ---- 游戏卡片网格 ----
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.8,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _GameCard(
                      game: allGames[index],
                      onTap: () => _openGame(context, allGames[index]),
                    ),
                    childCount: allGames.length,
                  ),
                ),
              ),

              // ---- 底部留白 ----
              const SliverToBoxAdapter(child: SizedBox(height: 30)),
            ],
          ),
        ),
      ),
    );
  }

  void _openGame(BuildContext context, GameEntry game) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            _buildGameScreen(game),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.92, end: 1.0).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOut),
              ),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  /// 根据游戏 ID 路由到对应页面
  Widget _buildGameScreen(GameEntry game) {
    switch (game.id) {
      case 'gomoku':
        return const GomokuScreen();
      case 'sudoku':
        return const SudokuScreen();
      case 'guess_number':
        return const GuessNumberScreen();
      case 'memory_match':
        return const MemoryMatchScreen();
      case 'reaction_test':
        return const ReactionTestScreen();
      case 'tic_tac_toe':
        return const TicTacToeScreen();
      case 'snake':
        return const SnakeScreen();
      case 'tap_frenzy':
        return const TapFrenzyScreen();
      default:
        return GamePlaceholderScreen(game: game);
    }
  }
}

/// 单个游戏卡片
class _GameCard extends StatelessWidget {
  final GameEntry game;
  final VoidCallback onTap;

  const _GameCard({required this.game, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [game.startColor, game.endColor],
          ),
          boxShadow: [
            BoxShadow(
              color: game.startColor.withValues(alpha: 0.4),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // emoji 图标
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(game.emoji, style: const TextStyle(fontSize: 28)),
                ),
              ),
              const Spacer(),
              // 游戏名称
              Text(
                game.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              // 描述
              Text(
                game.description,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 12,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
