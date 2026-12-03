
import 'package:null_safety/null_assertion.dart';
import 'package:test/test.dart';

void main() {
  group('unsafeLength', () {
    test('should return string length when value is not null', () {
      // Arrange
      const value = 'Dart';

      // Act
      final result = unsafeLength(value);

      // Assert
      expect(result, 4);
    });

    test('should throw TypeError when value is null', () {
      // Arrange
      String? value;

      // Act & Assert
      expect(
        () => unsafeLength(value),
        throwsA(isA<TypeError>()),
      );
    });
  });

  group('safeLength', () {
    test('should return string length when value is not null', () {
      // Arrange
      const value = 'Dart';

      // Act
      final result = safeLength(value);

      // Assert
      expect(result, 4);
    });

    test('should return 0 when value is null', () {
      // Arrange
      String? value;

      // Act
      final result = safeLength(value);

      // Assert
      expect(result, 0);
    });

    test('should return 0 when value is empty', () {
      // Arrange
      const value = '';

      // Act
      final result = safeLength(value);

      // Assert
      expect(result, 0);
    });
  });

  group('withDefaultTags', () {
    test('should return default tag when extra is null', () {
      // Arrange
      List<String>? extra;

      // Act
      final result = withDefaultTags(extra);

      // Assert
      expect(result, ['applied']);
    });

    test('should return default tag and extra tags when provided', () {
      // Arrange
      final extra = ['remote', 'fulltime'];

      // Act
      final result = withDefaultTags(extra);

      // Assert
      expect(result, ['applied', 'remote', 'fulltime']);
    });

    test('should return default tag when extra is empty', () {
      // Arrange
      final extra = <String>[];

      // Act
      final result = withDefaultTags(extra);

      // Assert
      expect(result, ['applied']);
    });
  });
}
