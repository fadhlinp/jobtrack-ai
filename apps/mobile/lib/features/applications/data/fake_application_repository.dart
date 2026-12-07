import 'package:jobtrack/features/applications/data/mock_applications.dart';
import 'package:jobtrack/features/applications/domain/application_repository.dart';
import 'package:jobtrack/features/applications/domain/job_application.dart';

class FakeApplicationRepository implements ApplicationRepository {
  @override
  Future<List<JobApplication>> fetchApplications() async {
    await Future.delayed(const Duration(seconds: 2));
    return mockApplications;
  }
}
