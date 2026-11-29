import 'package:clubnahuelmosse/features/notifications/domain/app_notification.dart';
import 'package:clubnahuelmosse/features/notifications/domain/notification_kind.dart';
import 'package:clubnahuelmosse/features/notifications/presentation/notice_card.dart';
import 'package:clubnahuelmosse/theme/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/mount.dart';

const _booking = '00000000-0000-7000-8000-000000000007';

AppNotification _notice(String kind) => AppNotification.fromJson({
  'id': '00000000-0000-7000-8000-000000000001',
  'kind': kind,
  'title': 'Tu reserva empieza en 5 minutos',
  'body': 'Fútbol 5 · Sede Morón · 21:00 – 22:00',
  'booking_id': _booking,
  'created_at': '2026-11-12T23:55:00Z',
  'read': false,
})!;

void main() {
  testWidgets(
    'the 5-minute notice shows with the reminder icon and opens the booking @NOT-05-S2',
    (tester) async {
      final fiveMinute = _notice('five_minute_reminder');
      expect(fiveMinute.kind, NotificationKind.fiveMinuteReminder);
      expect(
        noticeRoute(fiveMinute.kind, fiveMinute.bookingId),
        noticeRoute(NotificationKind.reminder, _booking),
      );
      var taps = 0;
      await mountScreen(
        tester,
        Scaffold(
          body: NoticeCard(
            notification: fiveMinute,
            now: DateTime.utc(2026, 11, 12, 20),
            onTap: () => taps++,
          ),
        ),
        theme: lightTheme,
      );
      expect(find.byIcon(Icons.schedule_rounded), findsOneWidget);
      await tester.tap(find.byType(NoticeCard));
      expect(taps, 1);
    },
  );
}
