import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobtrack/router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'JobTrack',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0B5D57)),
        scaffoldBackgroundColor: const Color(0xFFF1F4F6),
      ),
      routerConfig: router,
    );
  }
}
