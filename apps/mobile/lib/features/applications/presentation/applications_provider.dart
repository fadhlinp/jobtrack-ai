import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobtrack/features/applications/data/application_repository_provider.dart';
import 'package:jobtrack/features/applications/domain/job_application.dart';

final applicationsProvider = FutureProvider<List<JobApplication>>((ref) {
  final repository = ref.watch(applicationRepositoryProvider);
  return repository.fetchApplications();
});
