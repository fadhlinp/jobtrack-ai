import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobtrack/features/applications/data/fake_application_repository.dart';
import 'package:jobtrack/features/applications/domain/application_repository.dart';

final applicationRepositoryProvider = Provider<ApplicationRepository>((ref) {
  return const FakeApplicationRepository();
});
