import 'package:jobtrack/features/applications/data/mock_applications.dart';
import 'package:jobtrack/features/applications/domain/application_repository.dart';
import 'package:jobtrack/features/applications/domain/job_application.dart';

class FakeApplicationRepository implements ApplicationRepository {
  const FakeApplicationRepository({this.delay = const Duration(seconds: 2)});

  /// Pretend network delay. Tests pass [Duration.zero].
  final Duration delay;

  @override
  Future<List<JobApplication>> fetchApplications() async {
    await Future<void>.delayed(delay);
    return mockApplications;
  }

  @override
  Future<JobApplication> fetchApplication(String id) async {
    await Future<void>.delayed(delay);
    final application = mockApplications
        .where((application) => application.id == id)
        .firstOrNull;
    if (application == null) {
      throw ApplicationNotFoundException(id);
    }
    return application;
  }
}
