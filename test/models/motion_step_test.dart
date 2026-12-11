import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_flow/motion_flow.dart';

void main() {
  group('MotionStep', () {
    test('defaults status to upcoming and isEnabled to true', () {
      const step = MotionStep(title: 'Account');
      expect(step.title, 'Account');
      expect(step.subtitle, isNull);
      expect(step.icon, isNull);
      expect(step.content, isNull);
      expect(step.status, MotionStepStatus.upcoming);
      expect(step.isEnabled, isTrue);
    });

    test('copyWith updates only provided fields', () {
      const original = MotionStep(
        title: 'Account',
        subtitle: 'User info',
        icon: Icons.person,
      );
      final updated = original.copyWith(
        status: MotionStepStatus.completed,
        isEnabled: false,
      );

      expect(updated.title, 'Account');
      expect(updated.subtitle, 'User info');
      expect(updated.icon, Icons.person);
      expect(updated.status, MotionStepStatus.completed);
      expect(updated.isEnabled, isFalse);
    });

    test('supports value equality and hashCode', () {
      const a = MotionStep(title: 'Step 1', status: MotionStepStatus.active);
      const b = MotionStep(title: 'Step 1', status: MotionStepStatus.active);
      const c = MotionStep(title: 'Step 2', status: MotionStepStatus.active);

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
    });
  });
}
