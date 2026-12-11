import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_flow/motion_flow.dart';

const _orderEvents = [
  MotionEvent(
    title: 'Placed',
    description: 'Order confirmed',
    timestamp: '09:15',
    status: MotionEventStatus.completed,
  ),
  MotionEvent(
    title: 'Packed',
    description: 'At the warehouse',
    timestamp: '11:40',
    status: MotionEventStatus.inProgress,
  ),
  MotionEvent(title: 'Shipped', timestamp: '14:10'),
];

Widget _host(
  Widget child, {
  double? width,
  TextDirection textDirection = TextDirection.ltr,
  double textScale = 1.0,
}) {
  return MaterialApp(
    home: Directionality(
      textDirection: textDirection,
      child: Builder(
        builder:
            (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(textScale)),
              child: Scaffold(
                body: Align(
                  alignment: Alignment.topLeft,
                  child: SizedBox(width: width ?? 400, child: child),
                ),
              ),
            ),
      ),
    ),
  );
}

/// Fill factors of the horizontal connector halves, in layout order:
/// `[c0 first half, c0 second half, c1 first half, c1 second half, ...]`.
List<double> _connectorFills(WidgetTester tester) {
  return tester
      .widgetList<FractionallySizedBox>(
        find.descendant(
          of: find.byType(MotionTimeline),
          matching: find.byType(FractionallySizedBox),
        ),
      )
      .map((box) => box.widthFactor!)
      .toList();
}

void main() {
  group('MotionTimeline horizontal', () {
    testWidgets('renders every event field in a left-to-right row', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const MotionTimeline(
            orientation: MotionOrientation.horizontal,
            events: [
              MotionEvent(
                title: 'Placed',
                description: 'Order confirmed',
                timestamp: '09:15',
                icon: Icons.shopping_bag,
                trailing: Icon(Icons.info_outline),
                status: MotionEventStatus.completed,
              ),
              MotionEvent(title: 'Packed', timestamp: '11:40'),
              MotionEvent(title: 'Shipped'),
            ],
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      for (final text in ['Placed', 'Order confirmed', '09:15', 'Packed']) {
        expect(find.text(text), findsOneWidget);
      }
      expect(find.byIcon(Icons.shopping_bag), findsOneWidget);
      expect(find.byIcon(Icons.info_outline), findsOneWidget);

      final placed = tester.getCenter(find.text('Placed'));
      final packed = tester.getCenter(find.text('Packed'));
      final shipped = tester.getCenter(find.text('Shipped'));
      expect(placed.dx, lessThan(packed.dx));
      expect(packed.dx, lessThan(shipped.dx));
      expect(placed.dy, moreOrLessEquals(shipped.dy));
    });

    testWidgets('shows a distinct node for every event status', (tester) async {
      await tester.pumpWidget(
        _host(
          const MotionTimeline(
            orientation: MotionOrientation.horizontal,
            events: [
              MotionEvent(title: 'A', status: MotionEventStatus.completed),
              MotionEvent(title: 'B', status: MotionEventStatus.inProgress),
              MotionEvent(title: 'C', status: MotionEventStatus.pending),
              MotionEvent(title: 'D', status: MotionEventStatus.failed),
            ],
          ),
        ),
      );

      expect(find.byIcon(Icons.check), findsOneWidget);
      expect(find.byIcon(Icons.bolt), findsOneWidget);
      expect(find.byIcon(Icons.schedule), findsOneWidget);
      expect(find.byIcon(Icons.close), findsOneWidget);
      expect(find.bySemanticsLabel('Event 4 of 4, failed, D'), findsOneWidget);
    });

    testWidgets('fills connectors after completed events using theme colors', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const MotionTimeline(
            orientation: MotionOrientation.horizontal,
            theme: MotionStepperTheme(
              connectorActiveColor: Colors.teal,
              connectorInactiveColor: Colors.grey,
            ),
            events: _orderEvents,
          ),
        ),
      );

      // c0 follows a completed event; c1 follows an in-progress one.
      expect(_connectorFills(tester), [1.0, 1.0, 0.0, 0.0]);

      final colors =
          tester
              .widgetList<ColoredBox>(
                find.descendant(
                  of: find.byType(MotionTimeline),
                  matching: find.byType(ColoredBox),
                ),
              )
              .map((box) => box.color)
              .toSet();
      expect(colors, containsAll([Colors.teal, Colors.grey]));
    });

    testWidgets('sweeps connector progress when the controller advances', (
      tester,
    ) async {
      final controller = MotionTimelineController(
        events: _orderEvents,
        initialIndex: 1,
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        _host(
          MotionTimeline(
            controller: controller,
            orientation: MotionOrientation.horizontal,
          ),
        ),
      );
      expect(_connectorFills(tester), [1.0, 1.0, 0.0, 0.0]);

      controller.advance();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      final midway = _connectorFills(tester);
      expect(midway[2] + midway[3], greaterThan(0.0));
      expect(midway[2] + midway[3], lessThan(2.0));

      await tester.pumpAndSettle();
      expect(_connectorFills(tester), [1.0, 1.0, 1.0, 1.0]);

      controller.rewind();
      await tester.pumpAndSettle();
      expect(_connectorFills(tester), [1.0, 1.0, 0.0, 0.0]);
    });

    testWidgets('goTo sweeps intermediate connectors in order', (tester) async {
      final controller = MotionTimelineController(
        events: const [
          MotionEvent(title: 'A', status: MotionEventStatus.inProgress),
          MotionEvent(title: 'B'),
          MotionEvent(title: 'C'),
          MotionEvent(title: 'D'),
        ],
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        _host(
          MotionTimeline(
            controller: controller,
            orientation: MotionOrientation.horizontal,
            animationConfig: const MotionAnimationConfig(curve: Curves.linear),
          ),
        ),
      );

      controller.goTo(3);
      await tester.pump();
      // A third of the way through, the first connector is full and the
      // last has not started.
      await tester.pump(const Duration(milliseconds: 160));
      final fills = _connectorFills(tester);
      expect(fills.first, 1.0);
      expect(fills.last, 0.0);

      await tester.pumpAndSettle();
      expect(_connectorFills(tester), everyElement(1.0));
    });

    testWidgets('responds to setEventStatus, addEvent, and reset', (
      tester,
    ) async {
      final controller = MotionTimelineController(
        events: _orderEvents,
        initialIndex: 1,
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        _host(
          MotionTimeline(
            controller: controller,
            orientation: MotionOrientation.horizontal,
          ),
        ),
      );

      controller.setEventStatus(1, MotionEventStatus.failed);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.close), findsOneWidget);

      controller.addEvent(const MotionEvent(title: 'Delivered'));
      await tester.pumpAndSettle();
      expect(find.text('Delivered'), findsOneWidget);
      expect(_connectorFills(tester), hasLength(6));

      controller.reset();
      await tester.pumpAndSettle();
      expect(_connectorFills(tester), everyElement(0.0));
      expect(
        find.bySemanticsLabel(RegExp(r'^Event 1 of 4, inProgress, Placed\n')),
        findsOneWidget,
      );
    });

    testWidgets('sweeps a connector in when an event is appended', (
      tester,
    ) async {
      final controller = MotionTimelineController(
        events: const [
          MotionEvent(title: 'A', status: MotionEventStatus.completed),
        ],
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        _host(
          MotionTimeline(
            controller: controller,
            orientation: MotionOrientation.horizontal,
          ),
        ),
      );
      expect(_connectorFills(tester), isEmpty);

      controller.addEvent(const MotionEvent(title: 'B'));
      await tester.pump();
      expect(_connectorFills(tester), [0.0, 0.0]);

      await tester.pumpAndSettle();
      expect(_connectorFills(tester), [1.0, 1.0]);
    });

    testWidgets('invokes onEventTapped with the tapped index', (tester) async {
      int? tapped;
      await tester.pumpWidget(
        _host(
          MotionTimeline(
            orientation: MotionOrientation.horizontal,
            onEventTapped: (index) => tapped = index,
            events: _orderEvents,
          ),
        ),
      );

      await tester.tap(find.text('Shipped'));
      expect(tapped, 2);
    });

    testWidgets('handles empty and single-event timelines', (tester) async {
      await tester.pumpWidget(
        _host(const MotionTimeline(orientation: MotionOrientation.horizontal)),
      );
      expect(
        find.descendant(
          of: find.byType(MotionTimeline),
          matching: find.byType(Row),
        ),
        findsNothing,
      );

      await tester.pumpWidget(
        _host(
          const MotionTimeline(
            orientation: MotionOrientation.horizontal,
            events: [MotionEvent(title: 'Only')],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Only'), findsOneWidget);
      expect(_connectorFills(tester), isEmpty);
    });

    testWidgets('mirrors the layout in RTL', (tester) async {
      await tester.pumpWidget(
        _host(
          const MotionTimeline(
            orientation: MotionOrientation.horizontal,
            events: [
              MotionEvent(title: 'First', status: MotionEventStatus.completed),
              MotionEvent(title: 'Second'),
            ],
          ),
          textDirection: TextDirection.rtl,
        ),
      );

      expect(
        tester.getCenter(find.text('First')).dx,
        greaterThan(tester.getCenter(find.text('Second')).dx),
      );
    });

    testWidgets('fits narrow widths without scrolling when events fit', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const MotionTimeline(
            orientation: MotionOrientation.horizontal,
            events: [
              MotionEvent(
                title: 'A very long event title that must wrap or ellipsize',
                description:
                    'An even longer description that keeps going and going '
                    'well past the width of its column on a small phone.',
                timestamp: 'Yesterday at 11:59 PM',
              ),
              MotionEvent(title: 'Short'),
              MotionEvent(title: 'Another long title for the last column'),
            ],
          ),
          width: 240,
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(SingleChildScrollView), findsNothing);
    });

    testWidgets('scrolls instead of overflowing when events do not fit', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          MotionTimeline(
            orientation: MotionOrientation.horizontal,
            events: [
              for (var i = 0; i < 50; i++) MotionEvent(title: 'Event $i'),
            ],
          ),
          width: 300,
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(SingleChildScrollView), findsOneWidget);
    });

    testWidgets('scrollable uses fixed-width columns', (tester) async {
      await tester.pumpWidget(
        _host(
          const MotionTimeline(
            orientation: MotionOrientation.horizontal,
            scrollable: true,
            events: _orderEvents,
          ),
          width: 600,
        ),
      );

      expect(find.byType(SingleChildScrollView), findsOneWidget);
      final first = tester.getCenter(find.text('Placed')).dx;
      final second = tester.getCenter(find.text('Packed')).dx;
      expect(second - first, moreOrLessEquals(140));
    });

    testWidgets('lays out without overflow at large text scale', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const MotionTimeline(
            orientation: MotionOrientation.horizontal,
            events: _orderEvents,
          ),
          width: 320,
          textScale: 2.0,
        ),
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('handles unbounded width without throwing', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: MotionTimeline(
                orientation: MotionOrientation.horizontal,
                events: _orderEvents,
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Shipped'), findsOneWidget);
    });

    testWidgets('snaps without animating when animations are disabled', (
      tester,
    ) async {
      final controller = MotionTimelineController(
        events: _orderEvents,
        initialIndex: 1,
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        _host(
          MotionTimeline(
            controller: controller,
            orientation: MotionOrientation.horizontal,
            animationConfig: const MotionAnimationConfig(
              enableAnimations: false,
            ),
          ),
        ),
      );

      controller.advance();
      await tester.pump();
      expect(_connectorFills(tester), everyElement(1.0));
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('switches orientation at runtime and disposes cleanly', (
      tester,
    ) async {
      final controller = MotionTimelineController(
        events: _orderEvents,
        initialIndex: 1,
      );
      addTearDown(controller.dispose);

      Widget build(MotionOrientation orientation) => _host(
        MotionTimeline(controller: controller, orientation: orientation),
      );

      await tester.pumpWidget(build(MotionOrientation.vertical));
      final verticalPlaced = tester.getCenter(find.text('Placed'));
      final verticalPacked = tester.getCenter(find.text('Packed'));
      expect(verticalPacked.dy, greaterThan(verticalPlaced.dy));

      await tester.pumpWidget(build(MotionOrientation.horizontal));
      expect(_connectorFills(tester), [1.0, 1.0, 0.0, 0.0]);

      // Unmount mid-sweep: the animation controller must be disposed.
      controller.advance();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpWidget(const SizedBox());
      expect(tester.takeException(), isNull);
    });
  });

  group('MotionTimeline vertical (default)', () {
    testWidgets('stacks events top-to-bottom with all statuses', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const MotionTimeline(
            events: [
              MotionEvent(
                title: 'A',
                description: 'Done',
                timestamp: '09:00',
                trailing: Icon(Icons.info_outline),
                status: MotionEventStatus.completed,
              ),
              MotionEvent(title: 'B', status: MotionEventStatus.inProgress),
              MotionEvent(title: 'C', status: MotionEventStatus.pending),
              MotionEvent(title: 'D', status: MotionEventStatus.failed),
            ],
          ),
        ),
      );

      final a = tester.getTopLeft(find.text('A'));
      final d = tester.getTopLeft(find.text('D'));
      expect(d.dy, greaterThan(a.dy));
      expect(d.dx, moreOrLessEquals(a.dx));

      expect(find.text('Done'), findsOneWidget);
      expect(find.text('09:00'), findsOneWidget);
      expect(find.byIcon(Icons.info_outline), findsOneWidget);
      for (final icon in [
        Icons.check,
        Icons.bolt,
        Icons.schedule,
        Icons.close,
      ]) {
        expect(find.byIcon(icon), findsOneWidget);
      }
      expect(find.bySemanticsLabel('Event 2 of 4, inProgress, B'), findsOne);
      // The vertical layout keeps its color-fading connectors.
      expect(find.byType(FractionallySizedBox), findsNothing);
      expect(find.byType(SingleChildScrollView), findsNothing);
    });

    testWidgets('renders nothing for an empty event list', (tester) async {
      await tester.pumpWidget(_host(const MotionTimeline()));
      expect(
        find.descendant(
          of: find.byType(MotionTimeline),
          matching: find.byType(Column),
        ),
        findsNothing,
      );
    });
  });

  group('MotionTimeline semantics', () {
    for (final orientation in MotionOrientation.values) {
      testWidgets('announces each event once (${orientation.name})', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(
            MotionTimeline(
              orientation: orientation,
              onEventTapped: (_) {},
              events: const [
                MotionEvent(
                  title: 'Payment',
                  description: 'Card declined',
                  timestamp: '09:00',
                  status: MotionEventStatus.failed,
                ),
              ],
            ),
          ),
        );

        // The title comes from the event label only; timestamp and
        // description stay readable.
        expect(
          find.bySemanticsLabel(
            'Event 1 of 1, failed, Payment\n09:00\nCard declined',
          ),
          findsOneWidget,
        );
      });
    }
  });
}
