import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobtrack/features/applications/data/application_repository_provider.dart';
import 'package:jobtrack/features/applications/domain/application_repository.dart';
import 'package:jobtrack/features/applications/domain/job_application.dart';

/// One application by id: `ref.watch(applicationDetailProvider('3'))`.
///
/// `autoDispose`: the cached result is dropped when the detail page closes.
/// `family`: one provider instance per id.
final applicationDetailProvider = FutureProvider.autoDispose
    .family<JobApplication, String>(
      (ref, id) {
        final repository = ref.watch(applicationRepositoryProvider);
        return repository.fetchApplication(id);
      },
      // Retrying cannot fix an unknown id, so show the error right away.
      // Other errors (e.g. no network later) keep Riverpod's default retry.
      retry: (retryCount, error) => error is ApplicationNotFoundException
          ? null
          : ProviderContainer.defaultRetry(retryCount, error),
    );
