import 'package:null_safety/job_application.dart';
import 'package:test/test.dart';

void main() {
  group('JobApplication', () {
    test('should return no interview scheduled when interviewDate is null', () {
      // Arrange
      final job = JobApplication(company: 'Google');

      // Act
      final result = job.interviewSummary();

      // Assert
      expect(result, 'Google: no interview scheduled');
    });

    test('should return interview date when interviewDate is provided', () {
      // Arrange
      final job = JobApplication(
        company: 'Google',
        interviewDate: '2026-12-10',
      );

      // Act
      final result = job.interviewSummary();

      // Assert
      expect(result, 'Google: interview on 2026-12-10');
    });

    test('should use updated interviewDate when changed', () {
      // Arrange
      final job = JobApplication(company: 'Google');

      // Act
      job.interviewDate = '2026-12-15';
      final result = job.interviewSummary();

      // Assert
      expect(result, 'Google: interview on 2026-12-15');
    });
  });
}
