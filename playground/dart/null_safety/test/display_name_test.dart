import 'package:test/test.dart';
import 'package:null_safety/display_name.dart';

void main() {
  group('displayName', () {
    test('should return nickname when nickname is provided', () {
      expect(displayName('John Doe', 'John'), 'John');
    });

    test('should return fullname when nickname is null', () {
      expect(displayName('John Doe', null), 'John Doe');
    });

    test('should return fullname when nickname is empty', () {
      expect(displayName('John Doe', ''), 'John Doe');
    });

    test(
      'should return Anonymous when both fullname and nickname are null',
      () {
        expect(displayName(null, null), 'Anonymous');
      },
    );

    test(
      'should return Anonymous when both fullname and nickname are empty',
      () {
        expect(displayName('', ''), 'Anonymous');
      },
    );

    test(
      'should return Anonymous when fullname is null and nickname is empty',
      () {
        expect(displayName(null, ''), 'Anonymous');
      },
    );

    test('should return nickname when fullname is null', () {
      expect(displayName(null, 'John'), 'John');
    });
  });
}
