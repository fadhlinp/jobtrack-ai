import 'package:null_safety/salary_label.dart';
import 'package:test/test.dart';

void main() {
  group('salaryLabel', () {
    test('should return Salary not specified when min and max are null', () {
      expect(
        salaryLabel(currency: 'IDR'),
        'Salary not specified',
      );
    });

    test('should return minimum salary when max is null', () {
      expect(
        salaryLabel(currency: 'IDR', min: 5000000),
        'IDR >= 5000000',
      );
    });

    test('should return maximum salary when only max is provided', () {
      expect(
        salaryLabel(currency: 'IDR', max: 10000000),
        'IDR <= 10000000',
      );
    });

    test('should handle zero as minimum salary', () {
      expect(
        salaryLabel(currency: 'IDR', min: 0),
        'IDR >= 0',
      );
    });

    test('should handle zero as maximum salary', () {
      expect(
        salaryLabel(currency: 'IDR', max: 0),
        'IDR <= 0',
      );
    });

    test('should return salary range when min and max are provided', () {
      // Arrange & Act
      final result = salaryLabel(
        currency: 'IDR',
        min: 5000000,
        max: 10000000,
      );

      // Assert
      expect(result, 'IDR 5000000-10000000');
    });
  });
}