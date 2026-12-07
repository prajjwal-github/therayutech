import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:therayu_user/components/cards/schedule_card.dart';
import 'package:therayu_user/models/schedule_model.dart';
import 'package:therayu_user/utils/enums.dart';

ScheduleModel _makeSchedule({String? meetingId}) => ScheduleModel(
      id: meetingId ?? 'fallback-id',
      title: 'Back Pain',
      providerName: 'Dr. Sharma',
      category: AppointmentCategory.doctor,
      status: AppointmentStatus.confirmed,
      scheduledAt: DateTime(2026, 5, 23, 10, 0),
      mode: AppointmentMode.videoConsult,
      meetingId: meetingId,
    );

Widget _wrap(ScheduleModel schedule, {Map<String, WidgetBuilder>? routes}) {
  return MaterialApp(
    routes: routes ?? {},
    home: Scaffold(
      body: SingleChildScrollView(
        child: ScheduleCard(schedule: schedule),
      ),
    ),
  );
}

void main() {
  group('ScheduleCard — Join Call', () {
    testWidgets('shows snackbar when meetingId is null', (tester) async {
      await tester.pumpWidget(_wrap(_makeSchedule(meetingId: null)));
      await tester.pump();

      await tester.tap(find.text('Join Call'));
      await tester.pump();

      expect(find.text('Call has not been started by the doctor yet'), findsOneWidget);
    });

    testWidgets('shows snackbar when meetingId is empty string', (tester) async {
      await tester.pumpWidget(_wrap(_makeSchedule(meetingId: '')));
      await tester.pump();

      await tester.tap(find.text('Join Call'));
      await tester.pump();

      expect(find.text('Call has not been started by the doctor yet'), findsOneWidget);
    });

    testWidgets('navigates to video_call route when meetingId is set', (tester) async {
      String? pushedRoute;

      await tester.pumpWidget(
        MaterialApp(
          onGenerateRoute: (settings) {
            pushedRoute = settings.name;
            return MaterialPageRoute(builder: (_) => const Scaffold());
          },
          home: Scaffold(
            body: SingleChildScrollView(
              child: ScheduleCard(schedule: _makeSchedule(meetingId: 'meet-abc')),
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.text('Join Call'));
      await tester.pumpAndSettle();

      expect(pushedRoute, 'video_call');
    });

    testWidgets('passes correct arguments when navigating', (tester) async {
      Object? capturedArgs;

      await tester.pumpWidget(
        MaterialApp(
          onGenerateRoute: (settings) {
            capturedArgs = settings.arguments;
            return MaterialPageRoute(builder: (_) => const Scaffold());
          },
          home: Scaffold(
            body: SingleChildScrollView(
              child: ScheduleCard(schedule: _makeSchedule(meetingId: 'meet-xyz')),
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.text('Join Call'));
      await tester.pumpAndSettle();

      final args = capturedArgs as Map<String, String>;
      expect(args['meetingId'], 'meet-xyz');
      expect(args['doctorName'], 'Dr. Sharma');
      expect(args['wsUrl'], contains('ws'));
    });
  });
}
