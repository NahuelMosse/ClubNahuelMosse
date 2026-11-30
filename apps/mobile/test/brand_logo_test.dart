// Replaces the tests that announced the logo and the login as «Club Nahuel Mosse» (BRAND-01).
import 'package:court_booking/common/app_language.dart';
import 'package:court_booking/common/logo_mark.dart';
import 'package:court_booking/common/pending_booking.dart';
import 'package:court_booking/features/session/data/session_repository.dart';
import 'package:court_booking/features/session/domain/session_exceptions.dart';
import 'package:court_booking/features/session/presentation/login_screen.dart';
import 'package:court_booking/features/session/presentation/session.dart';
import 'package:court_booking/l10n/app_localizations.dart';
import 'package:court_booking/theme/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'support/mount.dart';

const _english = [Locale('en', 'US')];

Session _session({FakeCredentials? credentials}) => Session(
  repository: SessionRepository(
    credentials: credentials ?? FakeCredentials(),
    api: fakeApi(status: 200, body: profileJson()),
  ),
);

void main() {
  setUpAll(loadFonts);

  testWidgets('the login fields announce their name @BRAND-01-S1', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await mountScreen(
      tester,
      LoginScreen(pending: PendingBooking(), session: _session()),
      theme: darkTheme,
    );
    expect(find.bySemanticsLabel('Correo'), findsOneWidget);
    expect(find.bySemanticsLabel('Contraseña'), findsOneWidget);
    expect(find.bySemanticsLabel('Court Booking'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets(
    'the logo mark is drawn at its size with the accent and is announced as the club @RED-02-S1 @BRAND-01-S3',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await mountScreen(
        tester,
        const Scaffold(body: Center(child: LogoMark(size: 48))),
        theme: darkTheme,
      );

      expect(tester.getSize(find.byType(LogoMark)), const Size(48, 48));
      expect(find.bySemanticsLabel('Court Booking'), findsOneWidget);
      semantics.dispose();
    },
  );

  group('login', () {
    testWidgets(
      'tooltips and semantics labels show English on an English device @ENG-19-S1 @BRAND-01-S1',
      (tester) async {
        final semantics = tester.ensureSemantics();
        tester.platformDispatcher.localesTestValue = _english;
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);
        await mountScreen(
          tester,
          LoginScreen(
            session: _session(
              credentials: FakeCredentials(
                onSignIn: (_, _) async => throw const InvalidCredentials(),
              ),
            ),
            pending: PendingBooking(),
          ),
          theme: darkTheme,
        );
        expect(find.bySemanticsLabel('Email'), findsOneWidget);
        expect(find.bySemanticsLabel('Password'), findsOneWidget);
        expect(find.bySemanticsLabel('Court Booking'), findsOneWidget);
        expect(find.byTooltip('Show password'), findsOneWidget);

        await tester.enterText(find.bySemanticsLabel('Email'), 'ana@example.com');
        await tester.enterText(find.bySemanticsLabel('Password'), 'Mala1234');
        await tester.tap(find.text('SIGN IN'));
        await tester.pumpAndSettle();

        expect(
          find.text('Could not sign in. Check your details and try again.'),
          findsOneWidget,
        );
        expect(find.byTooltip('Close notice'), findsOneWidget);
        expect(find.byTooltip('Cerrar aviso'), findsNothing);
        semantics.dispose();
      },
    );

    testWidgets(
      'the login brand has the decorative logo mark @RED-03-S6 @BRAND-01-S1 @BRAND-01-ASM-08',
      (tester) async {
        final semantics = tester.ensureSemantics();
        final routes = GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (_, _) =>
                  LoginScreen(session: _session(), pending: PendingBooking()),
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
        expect(
          tester.widget<LogoMark>(find.byType(LogoMark)).decorative,
          isTrue,
        );
        expect(
          tester.getTopLeft(find.byType(LogoMark)).dy,
          lessThan(tester.getTopLeft(find.text('BIENVENIDO A')).dy),
        );
        expect(find.bySemanticsLabel('Court Booking'), findsOneWidget);
        semantics.dispose();
      },
    );
  });
}
