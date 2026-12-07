import 'package:jobtrack/features/applications/domain/job_application.dart';

abstract class ApplicationRepository {
  Future<List<JobApplication>> fetchApplications();
}
