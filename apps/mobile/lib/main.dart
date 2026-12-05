import 'package:jobtrack/features/applications/data/mock_applications.dart';
import 'package:jobtrack/features/applications/presentation/application_card.dart';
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
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0B5D57)),
        scaffoldBackgroundColor: const Color(0xFFF1F4F6),
      ),
      home: const Homepage(),
    );
  }
}

class Homepage extends StatelessWidget {
  const Homepage({super.key});
  @override
  Widget build(BuildContext context) {
    final application = mockApplications.first;
    return Scaffold(
      body: SafeArea(
        minimum: EdgeInsets.all(16),
        child: ApplicationCard(jobApplication: application),
      ),
    );
  }
}
