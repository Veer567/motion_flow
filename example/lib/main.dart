import 'package:material_ui/material_ui.dart';
import 'package:motion_flow/motion_flow.dart';

void main() {
  runApp(const MotionFlowExampleApp());
}

class MotionFlowExampleApp extends StatelessWidget {
  const MotionFlowExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MotionFlow Example',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
      ),
      home: const MotionFlowDemoPage(),
    );
  }
}

class MotionFlowDemoPage extends StatefulWidget {
  const MotionFlowDemoPage({super.key});

  @override
  State<MotionFlowDemoPage> createState() => _MotionFlowDemoPageState();
}

class _MotionFlowDemoPageState extends State<MotionFlowDemoPage> {
  late final MotionStepperController _stepperController;
  late final MotionTimelineController _timelineController;
  MotionOrientation _orientation = MotionOrientation.horizontal;
  MotionOrientation _timelineOrientation = MotionOrientation.vertical;

  static const _steps = [
    MotionStep(
      title: 'Account',
      subtitle: 'Profile',
      icon: Icons.person_outline,
      content: Text('Enter your email and password to create your account.'),
    ),
    MotionStep(
      title: 'Address',
      subtitle: 'Delivery',
      icon: Icons.location_on_outlined,
      content: Text('Choose your shipping address and delivery instructions.'),
    ),
    MotionStep(
      title: 'Payment',
      subtitle: 'Billing',
      icon: Icons.credit_card_outlined,
      content: Text('Select a payment method or enter card details.'),
    ),
    MotionStep(
      title: 'Confirm',
      subtitle: 'Review',
      icon: Icons.verified_outlined,
      content: Text('Review your order summary and submit.'),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _stepperController = MotionStepperController(totalSteps: _steps.length);
    _timelineController = MotionTimelineController(
      events: const [
        MotionEvent(
          title: 'Order Placed',
          description: 'Your order #MF-1042 has been confirmed.',
          timestamp: '09:15 AM',
          status: MotionEventStatus.inProgress,
        ),
        MotionEvent(
          title: 'Packed',
          description: 'Items packed at fulfillment center.',
          timestamp: '11:40 AM',
        ),
        MotionEvent(
          title: 'Shipped',
          description: 'Handed over to courier.',
          timestamp: '02:10 PM',
        ),
        MotionEvent(
          title: 'Delivered',
          description: 'Package delivered to your doorstep.',
          timestamp: 'Pending',
        ),
      ],
    );
  }

  @override
  void dispose() {
    _stepperController.dispose();
    _timelineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('MotionFlow Demo'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Stepper', icon: Icon(Icons.linear_scale)),
              Tab(text: 'Timeline', icon: Icon(Icons.timeline)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildStepperTab(),
            _buildTimelineTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildStepperTab() {
    return ListenableBuilder(
      listenable: _stepperController,
      builder: (context, _) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SegmentedButton<MotionOrientation>(
                    segments: const [
                      ButtonSegment(
                        value: MotionOrientation.horizontal,
                        label: Text('Horizontal'),
                      ),
                      ButtonSegment(
                        value: MotionOrientation.vertical,
                        label: Text('Vertical'),
                      ),
                    ],
                    selected: {_orientation},
                    onSelectionChanged: (selection) {
                      setState(() => _orientation = selection.first);
                    },
                  ),
                  TextButton(
                    onPressed: _stepperController.reset,
                    child: const Text('Reset'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Expanded(
                child: SingleChildScrollView(
                  child: MotionStepper(
                    controller: _stepperController,
                    orientation: _orientation,
                    steps: _steps,
                    onStepTapped: _stepperController.goTo,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  OutlinedButton(
                    onPressed: _stepperController.canGoPrevious
                        ? _stepperController.previous
                        : null,
                    child: const Text('Back'),
                  ),
                  OutlinedButton(
                    onPressed: () {
                      final current = _stepperController.currentStep;
                      final status = _stepperController.statusFor(current);
                      _stepperController.setStepStatus(
                        current,
                        status == MotionStepStatus.error
                            ? MotionStepStatus.active
                            : MotionStepStatus.error,
                      );
                    },
                    child: const Text('Toggle Error'),
                  ),
                  OutlinedButton(
                    onPressed: _stepperController.canGoNext
                        ? _stepperController.skip
                        : null,
                    child: const Text('Skip'),
                  ),
                  FilledButton(
                    onPressed: _stepperController.next,
                    child: Text(
                      _stepperController.canGoNext ? 'Next' : 'Finish',
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTimelineTab() {
    return ListenableBuilder(
      listenable: _timelineController,
      builder: (context, _) {
        final active = _timelineController.activeIndex;
        final activeFailed = _timelineController.events[active].status ==
            MotionEventStatus.failed;
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: SegmentedButton<MotionOrientation>(
                  segments: const [
                    ButtonSegment(
                      value: MotionOrientation.vertical,
                      label: Text('Vertical'),
                    ),
                    ButtonSegment(
                      value: MotionOrientation.horizontal,
                      label: Text('Horizontal'),
                    ),
                  ],
                  selected: {_timelineOrientation},
                  onSelectionChanged: (selection) {
                    setState(() => _timelineOrientation = selection.first);
                  },
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: SingleChildScrollView(
                  child: MotionTimeline(
                    controller: _timelineController,
                    orientation: _timelineOrientation,
                    onEventTapped: _timelineController.goTo,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  OutlinedButton(
                    onPressed: _timelineController.canRewind
                        ? _timelineController.rewind
                        : null,
                    child: const Text('Rewind'),
                  ),
                  OutlinedButton(
                    onPressed: () => _timelineController.setEventStatus(
                      active,
                      activeFailed
                          ? MotionEventStatus.inProgress
                          : MotionEventStatus.failed,
                    ),
                    child: const Text('Toggle Failed'),
                  ),
                  TextButton(
                    onPressed: _timelineController.reset,
                    child: const Text('Reset'),
                  ),
                  FilledButton(
                    onPressed: _timelineController.advance,
                    child: const Text('Advance'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
