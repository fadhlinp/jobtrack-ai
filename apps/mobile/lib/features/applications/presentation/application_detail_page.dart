import 'package:material_ui/material_ui.dart';

class ApplicationDetailPage extends StatelessWidget {
  const ApplicationDetailPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail')),
      body: Center(child: Text('ID: $id')),
    );
  }
}
