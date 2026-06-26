import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golfgroep/core/l10n/app_strings.dart';
import 'package:golfgroep/features/events/domain/entities/attendance.dart';
import 'package:golfgroep/features/events/domain/entities/golf_event.dart';
import 'package:golfgroep/features/events/presentation/widgets/event_card.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('nl_NL');
  });

  testWidgets('EventCard toont golfbaan en aanwezigheidsstatus',
      (tester) async {
    final event = GolfEvent(
      id: 'e1',
      groupId: 'g1',
      course: 'De Hoge Dijk',
      date: DateTime(2030, 6, 1, 9),
      teeTime: '09:00',
      notes: '',
      createdBy: 'u1',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EventCard(event: event, myStatus: AttendanceStatus.present),
        ),
      ),
    );

    expect(find.text('De Hoge Dijk'), findsOneWidget);
    expect(find.text(AppStrings.present), findsOneWidget);
  });
}
