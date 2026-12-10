import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/utils/motion.dart';
import 'package:mockito/mockito.dart';

import '../test_utils/stubbed_managers.dart';

void main() {
  late StubbedManagers managers;

  setUp(() => managers = StubbedManagers());

  test("Motion isn't reduced by default", () {
    expect(isMotionReduced, isFalse);
  });

  test("Motion is reduced by iOS Reduce Motion", () {
    when(managers.accessibilityFeatures.reduceMotion).thenReturn(true);
    expect(isMotionReduced, isTrue);
  });

  test("Motion is reduced when animations are turned off", () {
    when(managers.accessibilityFeatures.disableAnimations).thenReturn(true);
    expect(isMotionReduced, isTrue);
  });
}
