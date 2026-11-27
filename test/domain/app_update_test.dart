import 'package:ielts_learning_2027/core/services/app_update_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('isVersionOutdated', () {
    test('returns false when versions are equal', () {
      expect(isVersionOutdated('1.0.0', '1.0.0'), isFalse);
      expect(isVersionOutdated('1.0.0+5', '1.0.0'), isFalse);
    });

    test('returns true when current is older than minimum', () {
      expect(isVersionOutdated('1.0.0', '1.0.1'), isTrue);
      expect(isVersionOutdated('1.0.9', '1.1.0'), isTrue);
      expect(isVersionOutdated('1.2.0', '1.10.0'), isTrue);
      expect(isVersionOutdated('1.9.9', '2.0.0'), isTrue);
    });

    test('returns false when current is newer than minimum', () {
      expect(isVersionOutdated('1.0.2', '1.0.1'), isFalse);
      expect(isVersionOutdated('2.0.0', '1.9.9'), isFalse);
      expect(isVersionOutdated('1.10.0', '1.2.0'), isFalse);
    });
  });
}
