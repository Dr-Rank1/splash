import 'package:flutter_test/flutter_test.dart';
import 'package:splash_arcade/live/force_update.dart';

void main() {
  test('isBelowMinVersion compares semver', () {
    expect(isBelowMinVersion('1.0.0', '1.1.0'), isTrue);
    expect(isBelowMinVersion('1.1.0', '1.1.0'), isFalse);
    expect(isBelowMinVersion('1.2.0', '1.1.9'), isFalse);
    expect(isBelowMinVersion('1.1.0+2', '1.1.1'), isTrue);
  });
}
