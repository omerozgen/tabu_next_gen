import 'package:flutter/material.dart';
import 'app_theme.dart';
import '../features/home/presentation/home_screen.dart';
import 'splash_screen.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: appNavigatorKey,
      title: 'Tabu Next Gen',
      theme: buildAppTheme(),
      home: SplashScreen(
        onDone: () {
          appNavigatorKey.currentState?.pushReplacement(
            MaterialPageRoute(builder: (_) => const HomeScreen()),
          );
        },
      ),
    );
  }
}
