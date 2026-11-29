import 'package:go_router/go_router.dart';

import 'package:shape_merge/presentation/screens/game_screen.dart';
import 'package:shape_merge/presentation/screens/settings_screen.dart';

/// Trasy aplikacji. Później dojdzie /login i przekierowanie
/// zależne od stanu AuthCubit (parametr `redirect`).
final GoRouter appRouter = GoRouter(
  initialLocation: '/game',
  routes: [
    GoRoute(
      path: '/game',
      builder: (context, state) => const GameScreen(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
  ],
);
