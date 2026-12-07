import 'package:jobtrack/features/applications/domain/job_application.dart';

abstract class ApplicationRepository {
  Future<List<JobApplication>> fetchApplications();

  /// Throws [ApplicationNotFoundException] when no application has [id].
  Future<JobApplication> fetchApplication(String id);
}

class ApplicationNotFoundException implements Exception {
  const ApplicationNotFoundException(this.id);

  final String id;

  @override
  String toString() => 'Lamaran dengan id $id tidak ditemukan';
}
