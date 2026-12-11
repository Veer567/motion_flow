import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motion_flow/motion_flow.dart';

void main() {
  group('MotionStepper widget', () {
    testWidgets('renders horizontal steps and responds to controller',
        (tester) async {
      final controller = MotionStepperController(totalSteps: 3);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MotionStepper(
              controller: controller,
              steps: const [
                MotionStep(title: 'Account'),
                MotionStep(title: 'Address'),
                MotionStep(title: 'Confirm'),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Account'), findsOneWidget);
      expect(find.text('Address'), findsOneWidget);
      expect(find.text('Confirm'), findsOneWidget);

      controller.next();
      await tester.pumpAndSettle();

      expect(controller.currentStep, 1);
      expect(controller.statusFor(0), MotionStepStatus.completed);

      controller.dispose();
    });

    testWidgets('renders vertical mode with expandable active content',
        (tester) async {
      final controller = MotionStepperController(totalSteps: 2);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MotionStepper(
              controller: controller,
              orientation: MotionOrientation.vertical,
              steps: const [
                MotionStep(
                  title: 'Step 1',
                  content: Text('First Content'),
                ),
                MotionStep(
                  title: 'Step 2',
                  content: Text('Second Content'),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('First Content'), findsOneWidget);
      expect(find.text('Second Content'), findsNothing);

      controller.next();
      await tester.pumpAndSettle();

      expect(find.text('First Content'), findsNothing);
      expect(find.text('Second Content'), findsOneWidget);

      controller.dispose();
    });

    testWidgets('invokes onStepTapped for enabled steps only', (tester) async {
      int? tapped;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MotionStepper(
              onStepTapped: (i) => tapped = i,
              steps: const [
                MotionStep(title: 'One'),
                MotionStep(title: 'Two', isEnabled: false),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.text('Two'));
      expect(tapped, isNull);

      await tester.tap(find.text('One'));
      expect(tapped, 0);
    });

    testWidgets('handles empty, single-step, and out-of-range currentStep safely',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: MotionStepper(steps: []),
          ),
        ),
      );
      expect(find.byType(SizedBox), findsOneWidget);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: MotionStepper(
              currentStep: 99,
              steps: [MotionStep(title: 'Only Step')],
            ),
          ),
        ),
      );
      expect(find.text('Only Step'), findsOneWidget);
    });

    testWidgets('uses custom stepBuilder and connectorBuilder when provided',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MotionStepper(
              currentStep: 1,
              steps: const [
                MotionStep(title: 'A'),
                MotionStep(title: 'B'),
              ],
              stepBuilder: (context, index, step, status) =>
                  Text('Custom-${step.title}-${status.name}'),
              connectorBuilder: (context, index, progress, leftStatus) =>
                  Text('Conn-$index-${progress.toStringAsFixed(1)}'),
            ),
          ),
        ),
      );

      expect(find.text('Custom-A-completed'), findsOneWidget);
      expect(find.text('Custom-B-active'), findsOneWidget);
      expect(find.text('Conn-0-1.0'), findsOneWidget);
    });

    testWidgets('does not overflow on narrow screens with long labels',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 300,
              child: MotionStepper(
                steps: [
                  MotionStep(title: 'Very Long Account Title'),
                  MotionStep(title: 'Very Long Shipping Address'),
                  MotionStep(title: 'Very Long Payment Confirmation'),
                ],
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('renders error and skipped states, RTL, Semantics, and theme',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            useMaterial3: true,
            extensions: const [
              MotionStepperTheme(
                completedColor: Colors.teal,
                errorColor: Colors.deepOrange,
              ),
            ],
          ),
          home: const Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: MotionStepper(
                animationConfig: MotionAnimationConfig(enableAnimations: false),
                steps: [
                  MotionStep(title: 'First', status: MotionStepStatus.error),
                  MotionStep(title: 'Second', status: MotionStepStatus.skipped),
                  MotionStep(title: 'Third', status: MotionStepStatus.active),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.close), findsOneWidget);
      expect(find.byIcon(Icons.remove), findsOneWidget);
      expect(
        find.bySemanticsLabel('Step 1 of 3, error, First'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Step 3 of 3, active, Third'),
        findsOneWidget,
      );
    });
  });

  group('MotionTimeline widget', () {
    testWidgets('renders events and updates when controller advances',
        (tester) async {
      final controller = MotionTimelineController(
        events: const [
          MotionEvent(
            title: 'Order Placed',
            timestamp: '09:00',
            status: MotionEventStatus.inProgress,
          ),
          MotionEvent(title: 'Shipped', timestamp: '12:00'),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MotionTimeline(controller: controller),
          ),
        ),
      );

      expect(find.text('Order Placed'), findsOneWidget);
      expect(find.text('Shipped'), findsOneWidget);
      expect(find.text('09:00'), findsOneWidget);

      controller.advance();
      await tester.pumpAndSettle();

      expect(controller.activeIndex, 1);
      expect(controller.events[0].status, MotionEventStatus.completed);

      controller.dispose();
    });

    testWidgets('supports onEventTapped and failed status', (tester) async {
      int? tapped;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MotionTimeline(
              onEventTapped: (i) => tapped = i,
              events: const [
                MotionEvent(
                  title: 'Payment Failed',
                  status: MotionEventStatus.failed,
                ),
                MotionEvent(title: 'Retry'),
              ],
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.close), findsOneWidget);
      await tester.tap(find.text('Retry'));
      expect(tapped, 1);
    });
  });
}
