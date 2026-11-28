import 'package:go_router/go_router.dart';

import '../features/game/presentation/screens/game_screen.dart';
import '../features/game/presentation/screens/game_summary_screen.dart';
import '../features/game/presentation/screens/new_game_screen.dart';
import '../features/history/presentation/screens/history_screen.dart';
import '../features/history/presentation/screens/home_screen.dart';

final router = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (_, _) => const HomeScreen()),
    GoRoute(path: '/new', builder: (_, _) => const NewGameScreen()),
    GoRoute(path: '/history', builder: (_, _) => const HistoryScreen()),
    GoRoute(
      path: '/game/:id',
      builder: (_, s) => GameScreen(gameId: int.parse(s.pathParameters['id']!)),
      routes: [
        GoRoute(
          path: 'results',
          builder: (_, s) =>
              GameScreen(gameId: int.parse(s.pathParameters['id']!)),
        ),
        GoRoute(
          path: 'summary',
          builder: (_, s) =>
              GameSummaryScreen(gameId: int.parse(s.pathParameters['id']!)),
        ),
      ],
    ),
  ],
);
