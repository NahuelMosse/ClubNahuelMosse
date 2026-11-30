// Replaces the tests of bilingual_common_fixed_test.dart and notifications_spanish_test.dart that read the old brand (BRAND-01).
import 'dart:convert';
import 'package:court_booking/api/api_client.dart';
import 'package:court_booking/features/notifications/data/notifications_repository.dart';
import 'package:court_booking/features/notifications/domain/notification_system.dart';
import 'package:court_booking/features/notifications/presentation/bell_button.dart';
import 'package:court_booking/features/notifications/presentation/notice_panel.dart';
import 'package:court_booking/features/notifications/presentation/notification_center.dart';
import 'package:court_booking/features/notifications/presentation/notifications_screen.dart';
import 'package:court_booking/theme/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'notifications_spanish_test.dart'
    show FakeApi, FakeSystem, alertNotice, centerOf, confirmationNotice, noticesNow, reminderNotice;
import 'support/mount.dart';

const _english = [Locale('en', 'US')];

/// 20:00 of the club on Thursday 12 November.
final _now = DateTime.utc(2026, 11, 12, 20);

String _notice(String id, DateTime club, {bool read = false}) =>
    '{"id": "$id", "kind": "reminder", "title": "Your booking is in 1 hour", '
    '"body": "Football 5", "booking_id": null, '
    '"created_at": "${club.add(const Duration(hours: 3)).toIso8601String()}", '
    '"read": $read}';

class _System implements NotificationSystem {
  _System({this.allowed = true});

  final bool allowed;

  @override
  String get platform => 'android';

  @override
  Future<bool> isAllowed() async => allowed;

  @override
  Future<bool> wasAsked() async => true;

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<String?> token() async => 'token';

  @override
  Future<void> forgetToken() async {}

  @override
  Stream<void> get onArrive => const Stream.empty();

  @override
  Stream<NoticeTapped> get onTap => const Stream.empty();

  @override
  Future<NoticeTapped?> openedBy() async => null;
}

NotificationCenter _center(List<String> notices, {bool allowed = true}) {
  final session = FakeSession(userProfile);
  final api = ApiClient(
    'http://api.falsa',
    client: MockClient((request) async {
      final (code, body) = switch ((request.method, request.url.path)) {
        ('GET', '/notifications') => (
          200,
          '{"notifications": [${notices.join(', ')}], "unread": ${notices.length}}',
        ),
        ('GET', '/me') => (200, profileJson()),
        _ => (204, ''),
      };
      return http.Response.bytes(
        utf8.encode(body),
        code,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }),
  );
  return NotificationCenter(
    notifications: NotificationsRepository(api: api, session: session),
    session: session,
    system: _System(allowed: allowed),
    every: Duration.zero,
    now: () => DateTime.utc(2026, 11, 13),
  );
}

void main() {
  setUpAll(loadFonts);

  Future<void> mountEnglish(WidgetTester tester, Widget widget) async {
    tester.platformDispatcher.localesTestValue = _english;
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await mountScreen(tester, widget, theme: darkTheme);
  }

  group('notifications', () {
    testWidgets(
      'notifications, the bell and the notice panel show English @ENG-19-S1 @BRAND-01-S1',
      (tester) async {
        final semantics = tester.ensureSemantics();
        final center = _center([
          _notice('1', DateTime.utc(2026, 11, 12, 19, 58)),
          _notice('2', DateTime.utc(2026, 11, 12, 17), read: true),
          _notice('3', DateTime.utc(2026, 11, 11, 15), read: true),
        ]);
        await mountEnglish(
          tester,
          NotificationsScreen(
            center: center,
            session: FakeSession(userProfile),
            now: () => _now,
            onOpen: (_, _) {},
          ),
        );

        expect(find.text('Notifications'), findsOneWidget);
        expect(find.text('TODAY'), findsOneWidget);
        expect(find.text('YESTERDAY'), findsOneWidget);
        expect(find.text('COURT BOOKING · 2 MIN AGO'), findsOneWidget);
        expect(find.text('COURT BOOKING · 3 H AGO'), findsOneWidget);
        expect(
          find.bySemanticsLabel(
            'Your booking is in 1 hour. Football 5. 2 MIN AGO, unread',
          ),
          findsOneWidget,
        );
        expect(find.text('HOY'), findsNothing);

        final empty = _center([]);
        await mountEnglish(
          tester,
          NotificationsScreen(
            center: empty,
            session: FakeSession(userProfile),
            now: () => _now,
            onOpen: (_, _) {},
          ),
        );
        expect(find.text('No notifications yet'), findsOneWidget);
        expect(
          find.text('Here you will see the reminders for your bookings.'),
          findsOneWidget,
        );

        final off = _center([], allowed: false);
        await mountEnglish(
          tester,
          NotificationsScreen(
            center: off,
            session: FakeSession(userProfile),
            now: () => _now,
            onOpen: (_, _) {},
          ),
        );
        expect(find.text('Notifications are off'), findsOneWidget);
        expect(
          find.text(
            'Turn on notices so we can remind you about your bookings an hour before.',
          ),
          findsOneWidget,
        );
        expect(find.text('TURN ON NOTIFICATIONS'), findsOneWidget);

        final bellNotices = <String>[];
        final bell = _center(bellNotices);
        await mountEnglish(
          tester,
          Scaffold(body: NotificationsButton(center: bell)),
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(
          tester.getSemantics(find.byType(NotificationsButton)).label,
          'Notifications',
        );
        bellNotices.add(_notice('1', DateTime.utc(2026, 11, 12, 19)));
        await tester.runAsync(bell.load);
        await tester.pumpAndSettle();
        expect(
          tester.getSemantics(find.byType(NotificationsButton)).label,
          'Notifications, 1 unread',
        );

        final arriving = <String>[];
        final panelCenter = _center(arriving);
        await mountEnglish(
          tester,
          NoticePanel(center: panelCenter, now: () => _now, onOpen: (_) {}),
        );
        arriving.add(_notice('9', DateTime.utc(2026, 11, 12, 19, 58)));
        await tester.runAsync(panelCenter.load);
        await tester.pumpAndSettle();
        expect(find.text('NOTIFICATIONS'), findsOneWidget);
        expect(find.text('MARK ALL READ'), findsOneWidget);
        expect(find.bySemanticsLabel('Close notifications'), findsOneWidget);
        semantics.dispose();
      },
    );
  });

  group('the center', () {
    testWidgets(
      'groups by day, marks the unread ones and keeps the order @BRAND-01-S1',
      (tester) async {
        final semantics = tester.ensureSemantics();
        final api = FakeApi()
          ..notices = [reminderNotice, confirmationNotice, alertNotice]
          ..unread = 1;
        final session = FakeSession(userProfile);
        await mountScreen(
          tester,
          NotificationsScreen(
            center: centerOf(api, session, system: FakeSystem()),
            session: session,
            now: () => noticesNow,
            onOpen: (_, _) {},
          ),
          theme: darkTheme,
        );

        expect(find.text('HOY'), findsOneWidget);
        expect(find.text('AYER'), findsOneWidget);
        expect(find.text('COURT BOOKING · HACE 2 MIN'), findsOneWidget);
        expect(find.text('COURT BOOKING · HACE 3 H'), findsOneWidget);
        expect(find.text('COURT BOOKING · AYER'), findsOneWidget);
        expect(
          find.bySemanticsLabel(
            'Tu reserva es en 1 hora. Fútbol 5 · Sede Morón · 21:00 – 22:00. '
            'HACE 2 MIN, sin leer',
          ),
          findsOneWidget,
        );
        expect(find.bySemanticsLabel(RegExp('sin leer')), findsOneWidget);
        expect(
          tester.getTopLeft(find.text('Tu reserva es en 1 hora')).dy <
              tester.getTopLeft(find.text('Reserva cancelada')).dy,
          isTrue,
        );
        expect(
          tester.getTopLeft(find.text('Reserva cancelada')).dy <
              tester.getTopLeft(find.text('El club anuló tu reserva')).dy,
          isTrue,
        );
        semantics.dispose();
      },
    );
  });
}
