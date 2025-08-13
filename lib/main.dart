import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'src/app/app.dart';
import 'src/core/hive/hive_manager.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveManager.init();
  runApp(const ProviderScope(child: MainApp()));
}

// Uygulama girişini `src/app/app.dart` içinde tutuyoruz
