import 'package:flutter_test/flutter_test.dart';
import 'package:motion_flow/motion_flow.dart';

void main() {
  group('MotionStepperController', () {
    test('initializes with valid step and statuses', () {
      final controller = MotionStepperController(totalSteps: 4);
      expect(controller.currentStep, 0);
      expect(controller.canGoNext, isTrue);
      expect(controller.canGoPrevious, isFalse);
      expect(controller.progress, 0.0);
      expect(controller.statusFor(0), MotionStepStatus.active);
      expect(controller.statusFor(1), MotionStepStatus.upcoming);
      controller.dispose();
    });

    test('next, previous, goTo, skip, and reset update state properly', () {
      final controller = MotionStepperController(totalSteps: 4);
      var notifications = 0;
      controller.addListener(() => notifications++);

      controller.next();
      expect(controller.currentStep, 1);
      expect(controller.statusFor(0), MotionStepStatus.completed);
      expect(controller.statusFor(1), MotionStepStatus.active);

      controller.skip();
      expect(controller.currentStep, 2);
      expect(controller.statusFor(1), MotionStepStatus.skipped);
      expect(controller.statusFor(2), MotionStepStatus.active);

      controller.goTo(3);
      expect(controller.currentStep, 3);
      expect(controller.progress, 1.0);
      expect(controller.statusFor(2), MotionStepStatus.completed);

      controller.previous();
      expect(controller.currentStep, 2);
      expect(controller.statusFor(2), MotionStepStatus.active);
      expect(controller.statusFor(3), MotionStepStatus.upcoming);

      controller.setStepStatus(2, MotionStepStatus.error);
      expect(controller.statusFor(2), MotionStepStatus.error);

      controller.reset();
      expect(controller.currentStep, 0);
      expect(controller.statusFor(0), MotionStepStatus.active);
      expect(controller.statusFor(2), MotionStepStatus.upcoming);
      expect(notifications, greaterThanOrEqualTo(6));

      controller.dispose();
    });

    test('throws on invalid bounds', () {
      expect(
        () => MotionStepperController(totalSteps: 0),
        throwsAssertionError,
      );
      final controller = MotionStepperController(totalSteps: 3);
      expect(() => controller.goTo(3), throwsRangeError);
      expect(() => controller.goTo(-1), throwsRangeError);
      controller.dispose();
    });
  });
}
