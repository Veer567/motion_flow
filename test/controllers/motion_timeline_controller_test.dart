import 'package:flutter_test/flutter_test.dart';
import 'package:motion_flow/motion_flow.dart';

void main() {
  group('MotionTimelineController', () {
    List<MotionEvent> sampleEvents() => const [
          MotionEvent(title: 'Created', status: MotionEventStatus.inProgress),
          MotionEvent(title: 'Packed'),
          MotionEvent(title: 'Delivered'),
        ];

    test('advance, rewind, goTo, and reset update event statuses', () {
      final controller = MotionTimelineController(events: sampleEvents());
      expect(controller.activeIndex, 0);
      expect(controller.canAdvance, isTrue);
      expect(controller.canRewind, isFalse);

      controller.advance();
      expect(controller.activeIndex, 1);
      expect(controller.events[0].status, MotionEventStatus.completed);
      expect(controller.events[1].status, MotionEventStatus.inProgress);

      controller.goTo(2);
      expect(controller.activeIndex, 2);
      expect(controller.events[1].status, MotionEventStatus.completed);
      expect(controller.events[2].status, MotionEventStatus.inProgress);
      expect(controller.progress, 1.0);

      controller.rewind();
      expect(controller.activeIndex, 1);
      expect(controller.events[2].status, MotionEventStatus.pending);
      expect(controller.events[1].status, MotionEventStatus.inProgress);

      controller.setEventStatus(1, MotionEventStatus.failed);
      expect(controller.events[1].status, MotionEventStatus.failed);

      controller.reset();
      expect(controller.activeIndex, 0);
      expect(controller.events[0].status, MotionEventStatus.inProgress);
      expect(controller.events[1].status, MotionEventStatus.pending);

      controller.dispose();
    });

    test('addEvent appends event and notifies listeners', () {
      final controller = MotionTimelineController(events: sampleEvents());
      var notified = false;
      controller.addListener(() => notified = true);

      controller.addEvent(const MotionEvent(title: 'Reviewed'));
      expect(controller.eventCount, 4);
      expect(controller.events.last.title, 'Reviewed');
      expect(notified, isTrue);

      controller.dispose();
    });
  });
}
