import 'package:null_safety/application_report.dart';
import 'package:test/test.dart';

void main() {
  group('ApplicationReport', () {
    test('should initialize buildCount with 0', () {
      // Arrange
      final report = ApplicationReport();

      // Assert
      expect(report.buildCount, 0);
    });

    test('should build summary when summary is accessed', () {
      // Arrange
      final report = ApplicationReport();

      // Act
      final result = report.summary;

      // Assert
      expect(result, 'Report ready');
      expect(report.buildCount, 1);
    });

    test('should build summary only once', () {
      // Arrange
      final report = ApplicationReport();

      // Act
      final first = report.summary;
      final second = report.summary;

      // Assert
      expect(first, 'Report ready');
      expect(second, 'Report ready');
      expect(report.buildCount, 1);
    });

    test('should set startedAt when start is called', () {
      // Arrange
      final report = ApplicationReport();

      // Act
      report.start('09:00');

      // Assert
      expect(report.startedAt, '09:00');
    });

    test('should preserve startedAt after start is called', () {
      // Arrange
      final report = ApplicationReport();

      // Act
      report.start('09:00');

      // Assert
      expect(report.startedAt, '09:00');
    });

    test('should throw LateInitializationError when startedAt is accessed before start', () {
      // Arrange
      final report = ApplicationReport();

      // Act & Assert
      expect(() => report.startedAt, throwsA(isA<Error>()));
    });

    test('should throw LateInitializationError when start is called twice', () {
      // Arrange
      final report = ApplicationReport();

      // Act
      report.start('09:00');

      // Assertdart analyze
      expect(() => report.start('10:00'), throwsA(isA<Error>()));

      expect(report.startedAt, '09:00');
    });
  });
}
