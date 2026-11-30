import 'package:clubnahuelmosse/common/app_language.dart';
import 'package:clubnahuelmosse/common/logo_mark.dart';
import 'package:clubnahuelmosse/common/pending_booking.dart';
import 'package:clubnahuelmosse/features/session/data/session_repository.dart';
import 'package:clubnahuelmosse/features/session/presentation/login_screen.dart';
import 'package:clubnahuelmosse/features/session/presentation/session.dart';
import 'package:clubnahuelmosse/l10n/app_localizations.dart';
import 'package:clubnahuelmosse/theme/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../support/mount.dart';

void main() {
  setUpAll(loadFonts);

  group('login', () {
    testWidgets('the login brand has the decorative logo mark @RED-03-S6', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final session = Session(
        repository: SessionRepository(
          credentials: FakeCredentials(),
          api: fakeApi(status: 200, body: profileJson()),
        ),
      );
      final routes = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) =>
                LoginScreen(session: session, pending: PendingBooking()),
          ),
        ],
      );
      addTearDown(routes.dispose);
      tester.view.physicalSize = const Size(393, 852) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp.router(
          theme: darkTheme,
          localeListResolutionCallback: resolveLanguage,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: routes,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LogoMark), findsOneWidget);
      expect(tester.widget<LogoMark>(find.byType(LogoMark)).decorative, isTrue);
      expect(
        tester.getTopLeft(find.byType(LogoMark)).dy,
        lessThan(tester.getTopLeft(find.text('BIENVENIDO A')).dy),
      );
      expect(find.bySemanticsLabel('Club Nahuel Mosse'), findsOneWidget);
      semantics.dispose();
    });
  });
}
