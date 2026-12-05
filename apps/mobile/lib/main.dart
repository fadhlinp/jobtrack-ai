import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'JobTrack',
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: const Color(0xFF0B5D57)),
        scaffoldBackgroundColor: const Color(0xFFF1F4F6),
      ),
      home: const Scaffold(body: SafeArea(child: Text('JobTrack'))),
    );
  }
}
