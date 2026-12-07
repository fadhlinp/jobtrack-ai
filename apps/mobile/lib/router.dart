import 'package:go_router/go_router.dart';
import 'package:jobtrack/features/applications/presentation/application_detail_page.dart';
import 'package:jobtrack/features/applications/presentation/applications_page.dart';

final router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const ApplicationsPage(),
      routes: [
        GoRoute(
          path: 'applications/:id',
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            return ApplicationDetailPage(id: id);
          },
        ),
      ],
    ),
  ],
);
