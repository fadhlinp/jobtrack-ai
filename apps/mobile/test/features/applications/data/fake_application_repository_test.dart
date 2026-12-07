import 'package:flutter_test/flutter_test.dart';
import 'package:jobtrack/features/applications/data/fake_application_repository.dart';
import 'package:jobtrack/features/applications/domain/application_repository.dart';

void main() {
  const repository = FakeApplicationRepository(delay: Duration.zero);

  test('fetchApplications returns all 5 mock applications', () async {
    final applications = await repository.fetchApplications();

    expect(applications, hasLength(5));
  });

  test('fetchApplication returns the application with that id', () async {
    final application = await repository.fetchApplication('3');

    expect(application.id, '3');
    expect(application.jobTitle, 'React Native Engineer');
  });

  test(
    'fetchApplication throws ApplicationNotFoundException for an unknown id',
    () {
      expect(
        repository.fetchApplication('999'),
        throwsA(isA<ApplicationNotFoundException>()),
      );
    },
  );
}
