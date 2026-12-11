import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_flow/motion_flow.dart';

void main() {
  group('MotionEvent', () {
    test('defaults status to pending', () {
      const event = MotionEvent(title: 'Order Placed');
      expect(event.title, 'Order Placed');
      expect(event.description, isNull);
      expect(event.timestamp, isNull);
      expect(event.icon, isNull);
      expect(event.status, MotionEventStatus.pending);
    });

    test('copyWith updates only provided fields', () {
      const original = MotionEvent(
        title: 'Shipped',
        description: 'Left warehouse',
        timestamp: '10:00 AM',
        icon: Icons.local_shipping,
      );
      final updated = original.copyWith(status: MotionEventStatus.completed);

      expect(updated.title, 'Shipped');
      expect(updated.description, 'Left warehouse');
      expect(updated.timestamp, '10:00 AM');
      expect(updated.icon, Icons.local_shipping);
      expect(updated.status, MotionEventStatus.completed);
    });

    test('supports value equality and hashCode', () {
      const a = MotionEvent(title: 'A', status: MotionEventStatus.completed);
      const b = MotionEvent(title: 'A', status: MotionEventStatus.completed);
      const c = MotionEvent(title: 'A', status: MotionEventStatus.failed);

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
    });
  });
}
