import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobtrack/features/applications/data/application_repository_provider.dart';
import 'package:jobtrack/features/applications/data/fake_application_repository.dart';
import 'package:jobtrack/features/applications/presentation/application_detail_page.dart';
import 'package:material_ui/material_ui.dart';

/// The detail page inside a ProviderScope whose repository has no delay.
Widget buildPage(String id) {
  return ProviderScope(
    overrides: [
      applicationRepositoryProvider.overrideWithValue(
        const FakeApplicationRepository(delay: Duration.zero),
      ),
    ],
    child: MaterialApp(home: ApplicationDetailPage(id: id)),
  );
}

void main() {
  testWidgets('shows a spinner, then the application details', (tester) async {
    await tester.pumpWidget(buildPage('1'));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();

    expect(find.text('Flutter Developer'), findsOneWidget);
    expect(find.text('Acme'), findsOneWidget);
    expect(find.text('Interviewing'), findsOneWidget);
    expect(find.text('5 Des 2026'), findsOneWidget);
  });

  testWidgets('shows "Belum diisi" for empty fields', (tester) async {
    // Application 3 has no location, description, notes or link.
    await tester.pumpWidget(buildPage('3'));
    await tester.pumpAndSettle();

    expect(find.text('Belum diisi'), findsNWidgets(4));
  });

  testWidgets('shows an error for an unknown id', (tester) async {
    await tester.pumpWidget(buildPage('999'));
    await tester.pumpAndSettle();

    expect(find.textContaining('tidak ditemukan'), findsOneWidget);
  });
}
