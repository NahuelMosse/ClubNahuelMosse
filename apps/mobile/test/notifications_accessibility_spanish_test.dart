import 'package:clubnahuelmosse/features/notifications/presentation/notice_panel.dart';
import 'package:clubnahuelmosse/features/notifications/presentation/notifications_screen.dart';
import 'package:clubnahuelmosse/theme/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'notifications_spanish_test.dart'
    show
        FakeApi,
        FakeSystem,
        noticesNow,
        alertNotice,
        centerOf,
        confirmationNotice,
        reminderNotice;
import 'support/mount.dart';
import 'support/user.dart';

void main() {
  setUpAll(loadFonts);

  Future<void> meetsGuidelines(WidgetTester tester) async {
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  }

  for (final dark in [true, false]) {
    final mode = dark ? 'dark' : 'light';
    final theme = dark ? darkTheme : lightTheme;

    Future<void> openCenter(
      WidgetTester tester, {
      List<String> notices = const [],
      bool permission = true,
    }) async {
      final api = FakeApi()
        ..notices = notices
        ..unread = notices.length;
      final session = FakeSession(userProfile);
      await mountScreen(
        tester,
        NotificationsScreen(
          center: centerOf(
            api,
            session,
            system: FakeSystem(granted: permission),
          ),
          session: session,
          now: () => noticesNow,
          onOpen: (_, _) {},
        ),
        theme: theme,
      );
    }

    testWidgets('the center with notices meets the guidelines in $mode mode', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await openCenter(
        tester,
        notices: [reminderNotice, confirmationNotice, alertNotice],
      );
      await meetsGuidelines(tester);
      semantics.dispose();
    });

    testWidgets('the empty center meets the guidelines in $mode mode', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await openCenter(tester);
      await meetsGuidelines(tester);
      semantics.dispose();
    });

    testWidgets(
      '«Notificaciones desactivadas» meets the guidelines in $mode mode',
      (tester) async {
        final semantics = tester.ensureSemantics();
        await openCenter(tester, permission: false);
        await meetsGuidelines(tester);
        semantics.dispose();
      },
    );

    testWidgets(
      'the panel with the app open meets the guidelines in $mode mode',
      (tester) async {
        final semantics = tester.ensureSemantics();
        final api = FakeApi();
        final center = centerOf(api, FakeSession(userProfile));
        await mountScreen(
          tester,
          Stack(
            children: [
              const Scaffold(body: SizedBox.expand()),
              NoticePanel(
                center: center,
                now: () => noticesNow,
                onOpen: (_) {},
              ),
            ],
          ),
          theme: theme,
        );
        api
          ..notices = [reminderNotice]
          ..unread = 1;
        await tester.runAsync(center.load);
        await tester.pumpAndSettle();
        await meetsGuidelines(tester);
        semantics.dispose();
      },
    );

    testWidgets('the Home with the bell meets the guidelines in $mode mode', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final api = FakeApi()
        ..notices = [confirmationNotice, alertNotice]
        ..unread = 2;
      await mountUser(
        tester,
        dark: dark,
        start: '/home',
        api: api.client,
        center: (session) => centerOf(api, session),
      );
      await meetsGuidelines(tester);
      semantics.dispose();
    });
  }
}
