import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:shape_merge/core/router/app_router.dart';
import 'package:shape_merge/core/theme/app_theme.dart';
import 'package:shape_merge/presentation/cubits/game_cubit.dart';

/// Korzeń aplikacji: dostarcza Cubity (nad routerem, żeby były widoczne
/// na każdym ekranie) oraz konfiguruje motyw i routing.
class ShapeMergeApp extends StatelessWidget {
  const ShapeMergeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GameCubit(),
      child: MaterialApp.router(
        title: 'Shape Merge',
        theme: AppTheme.dark,
        routerConfig: appRouter,
      ),
    );
  }
}
