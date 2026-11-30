# BRAND-01 · the brand Court Booking

status: proposed
cap: 240 min
sources: the user's request in the session and the answers to the questions asked: the repository name, the brand inside the app, the new name, the logo and the status of the TP
not_read: none · there is no Jira card or attachments

## Specs

- S1 · "También la marca dentro de la app: textos, logo y nombre del paquete."
- S2 · "Court Booking"
- S3 · "Mismo estilo con \"CB\""
- S4 · "Se regeneran los íconos de Android, iOS y el logo del README."
- S5 · "nombre del paquete"
- BRAND-01-ASM-01 · the TP is approved (the user's answer): the rule of the assignment (RF 8/RF 9) that asks for an app and a repository named Club[Name Surname] no longer binds, so the app is called Court Booking on the device · S2
- BRAND-01-ASM-02 · the Android `applicationId`, the `namespace` and the `MainActivity.kt` folder stay `ar.edu.unimoron.clubnahuelmosse`: Firebase (`google-services.json`) identifies the app by it, and changing it breaks sign-in and push until the app is registered again in the Firebase console; "package name" is read as the Dart package (`pubspec.yaml` `name`) · S5
- BRAND-01-ASM-03 · the Render services `clubnahuelmosse-api` and `clubnahuelmosse-db` keep their names in `render.yaml` and the docs: renaming a service creates a new one with a new database · S1
- BRAND-01-ASM-04 · the Firebase emulator project id `demo-clubnahuelmosse` stays: it is an identifier of the local emulator, not a brand text · S1
- BRAND-01-ASM-05 · the deep link scheme `clubnahuelmosse://` of the recovery email stays: it is a protocol shared by the API page, the manifest and the router, not a text the user reads · S1
- BRAND-01-ASM-06 · the internal identifiers `clubnahuelmosse.*` of the Python loggers, the distribution names `clubnahuelmosse-api` and `clubnahuelmosse-docs`, the npm name of the root package and the e2e admin email domain stay: no user sees them and the lock files carry them · S1
- BRAND-01-ASM-07 · there are no iOS icons to regenerate: `flutter_launcher_icons` has `ios: false` and the repository has no `ios` folder · S4
- BRAND-01-ASM-08 · the login wordmark reads COURT in the text color and BOOKING in the accent, the same two-tone shape the club name had · S1
- BRAND-01-ASM-09 · the launcher images are drawn with Pillow from the geometry of `LogoMarkPainter` because `flutter_launcher_icons` and the Flutter SDK do not run on this machine; `tool/generar_isotipo_test.dart` regenerates the same two 1024 px images wherever Flutter runs · S4

## Tasks

- T1 · S1,S2,BRAND-01-ASM-01,BRAND-01-ASM-08 · apps/mobile/android/app/src/main/AndroidManifest.xml (presentation), apps/mobile/lib/l10n/app_es.arb (presentation), apps/mobile/lib/l10n/app_en.arb (presentation), apps/mobile/lib/l10n/app_localizations.dart (presentation), apps/mobile/lib/l10n/app_localizations_es.dart (presentation), apps/mobile/lib/l10n/app_localizations_en.dart (presentation), apps/mobile/lib/features/session/presentation/login_brand.dart (presentation), tests/brand.test.mjs · tests: tests/brand.test.mjs "the app is called Court Booking on the device, in its catalogs and on the login @BRAND-01-S1 @BRAND-01-S2 @BRAND-01-ASM-01 @BRAND-01-ASM-08"
  reuses: apps/mobile/lib/l10n/app_localizations.dart appName, the text the logo and the login announce
- T2 · S1,S2 · apps/api/app/main.py (presentation), apps/api/app/modules/password_recovery/routes.py (presentation), apps/api/pyproject.toml (presentation), apps/api/app/shared/email.py (presentation), apps/api/app/shared/email_template.py (presentation), apps/api/openapi.json (presentation), README.md (presentation), apps/api/README.md (presentation), apps/mobile/README.md (presentation), design/DESIGN.md (presentation), .specify/memory/constitution.md (presentation), .github/workflows/dependabot-automerge.yml (presentation), docs-site/docusaurus.config.js (presentation), docs-site/scripts/copy-docs.mjs (presentation), docs-site/scripts/docstrings.py (presentation), docs-site/tests/home-page.test.mjs (presentation), docs/business/accessibility.md (presentation), docs/technical/app-navigation.md (presentation), docs/technical/architecture.md (presentation), docs/technical/code-map.md (presentation), docs/technical/glossary.md (presentation), docs/technical/infra-cost.md (presentation), docs/technical/integrations.md (presentation), docs/technical/runbook.md (presentation), docs/technical/system-design.md (presentation), tests/brand.test.mjs · tests: tests/brand.test.mjs "no file outside the kept list names the old brand @BRAND-01-S1 @BRAND-01-S2"; tests/brand.test.mjs "the API, its emails, the README and the docs site say Court Booking @BRAND-01-S1 @BRAND-01-S2"
  new: no file holds the brand in one place: the brand is written in each text (Grep clubnahuelmosse and Club Nahuel Mosse in apps/api/app, docs, docs-site)
- T3 · S5 · apps/mobile/pubspec.yaml (presentation), apps/mobile/tool/generar_isotipo_test.dart (presentation), apps/mobile/test/**/*.dart (presentation), apps/mobile/integration_test/**/*.dart (presentation), tests/brand.test.mjs · tests: tests/brand.test.mjs "the Dart package is court_booking and no Dart file imports clubnahuelmosse @BRAND-01-S5"; tests/brand.test.mjs "the identifiers Firebase and Render know the app by stay @BRAND-01-ASM-02 @BRAND-01-ASM-03 @BRAND-01-ASM-04 @BRAND-01-ASM-05 @BRAND-01-ASM-06"
  new: the tests of the app only change the package of their imports; no test reads the package name today
- T4 · S3,S4,BRAND-01-ASM-07,BRAND-01-ASM-09 · apps/mobile/lib/common/logo_mark.dart (presentation), apps/mobile/android/app/src/main/res/drawable/isotipo.xml (presentation), apps/mobile/android/app/src/main/res/drawable/ic_notificacion.xml (presentation), apps/mobile/assets/icono/icono.png (presentation), apps/mobile/assets/icono/icono_primer_plano.png (presentation), apps/mobile/android/app/src/main/res/mipmap-mdpi/ic_launcher.png (presentation), apps/mobile/android/app/src/main/res/mipmap-hdpi/ic_launcher.png (presentation), apps/mobile/android/app/src/main/res/mipmap-xhdpi/ic_launcher.png (presentation), apps/mobile/android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png (presentation), apps/mobile/android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png (presentation), apps/mobile/android/app/src/main/res/drawable-mdpi/ic_launcher_foreground.png (presentation), apps/mobile/android/app/src/main/res/drawable-hdpi/ic_launcher_foreground.png (presentation), apps/mobile/android/app/src/main/res/drawable-xhdpi/ic_launcher_foreground.png (presentation), apps/mobile/android/app/src/main/res/drawable-xxhdpi/ic_launcher_foreground.png (presentation), apps/mobile/android/app/src/main/res/drawable-xxxhdpi/ic_launcher_foreground.png (presentation), docs/logo.png (presentation), tests/brand.test.mjs · tests: tests/brand.test.mjs "the logo mark draws the letters CB in the court and the vector drawables follow it @BRAND-01-S3"; tests/brand.test.mjs "the launcher images and the README logo show the CB mark @BRAND-01-S4 @BRAND-01-ASM-07 @BRAND-01-ASM-09"
  reuses: apps/mobile/lib/common/logo_mark.dart LogoMarkPainter, the court, the midline stubs and the stroke widths stay; only the N and the ball change
- T6 · S1,S2 · apps/api/tests/unit/test_brand_replacements.py · tests: apps/api/tests/unit/test_brand_replacements.py "with «EMAIL_MODE=brevo» the email goes out through the Brevo API with its key, sender, recipient, subject and body @MAIL-01-S1 @assumption:MAIL-01-ASM-02 @BRAND-01-S2"; apps/api/tests/unit/test_brand_replacements.py "the recovery email goes out in HTML with the template, the greeting, the link button and the expiry @MAIL-02-S1 @assumption:MAIL-02-ASM-03 @BRAND-01-S2"; apps/api/tests/unit/test_brand_replacements.py "the README opens with the app logo above the name @DOC-09-S1 @assumption:DOC-09-ASM-02 @BRAND-01-S2"
  new: the three frozen tests that name the old brand are replaced, each in a new file with its tags (the Log declares them)

## Changes to existing behavior

- the name of the app on the device, in the catalogs, on the login, in the notification header, in the emails, the API title and the recovery page · Club Nahuel Mosse / ClubNahuelMosse becomes Court Booking · tests/repository-name.test.mjs "the app is called ClubNahuelMosse on the device and the repository is court-booking-app @RNF-01-H01-01 @REPO-01-S1 @REPO-01-ASM-01 @REPO-01-ASM-02" is replaced by tests/brand.test.mjs
- the logo mark: the N and the ball become the letters CB, in the screens, the launcher icons, the notification icon and the README
- the Dart package: `clubnahuelmosse` becomes `court_booking`; the tests of the app and of integration_test only change the package of their imports

## Look

- plain: the screens keep their layout and styles; only the drawn letters and the brand text change

## Gate

```
suite: node --test --test-force-exit tests/*.test.mjs docs-site/tests/*.test.mjs
app: sh -c "cd apps/api && uv run uvicorn app.main:app --host 127.0.0.1 --port $PORT"
attacks: node .claude/tools/attack.mjs --json --no-ambient --read "/health"
lint: npx -y eslint@9 --no-config-lookup --rule {"no-unused-vars":"error"} tests/brand.test.mjs
refactor-tests: tests/repository-name.test.mjs and docs-site/tests/home-page.test.mjs follow the new name, because a failing node test fails the whole job and there is no way to declare it replaced there; the tests of apps/mobile change only the package of their imports (package:clubnahuelmosse/ to package:court_booking/) without changing what they verify
no-visual: the screens do not change their layout; the logo letters and the wordmark text are checked by tests/brand.test.mjs and by the app job of the CI
no-docs: the card renames the brand in the existing docs; it adds no behavior
```

## Log

- L1 · le podes cambiar el nombre al repo, porque no me gusta, no representa bien lo que es · Respuestas: nombre del repo «court-booking-app» (ya hecho en GitHub y registrado por la card REPO-01); si cambiar solo el repo o también la marca: «Todo» (la opción leída: «También la marca dentro de la app: textos, logo y nombre del paquete. Es una card grande y la hago después de la migración de Flutter.»); el nombre nuevo de la marca: «Court Booking»; el logo: «Mismo estilo con "CB"» (la opción leída: «Redibujo el mismo ícono, la cancha con la línea media en verde lima, cambiando la "Ni" por "CB". Se regeneran los íconos de Android, iOS y el logo del README.»); la regla del TP (enunciado RF 8/RF 9: app llamada Club[Nombre Apellido] y repositorio con el mismo nombre): «Ya está aprobado: Court Booking»
- L2 · 2026-11-30 · declared · RED · test line
- L3 · 2026-11-30 · replaces: apps/api/tests/unit/test_emails_with_design.py "the recovery email goes out in HTML with the template, the greeting, the link button and the expiry @MAIL-02-S1 @assumption:MAIL-02-ASM-03" · asserts the brand mark "CLUB NAHUEL MOSSE" in the email, and the brand is Court Booking · by: apps/api/tests/unit/test_brand_replacements.py "the recovery email goes out in HTML with the template, the greeting, the link button and the expiry @MAIL-02-S1 @assumption:MAIL-02-ASM-03 @BRAND-01-S2"
- L4 · 2026-11-30 · replaces: apps/api/tests/unit/test_brevo_email_english.py "with «EMAIL_MODE=brevo» the email goes out through the Brevo API with its key, sender, recipient, subject and body @MAIL-01-S1 @assumption:MAIL-01-ASM-02" · asserts the sender name Club Nahuel Mosse, and the brand is Court Booking · by: apps/api/tests/unit/test_brand_replacements.py "with «EMAIL_MODE=brevo» the email goes out through the Brevo API with its key, sender, recipient, subject and body @MAIL-01-S1 @assumption:MAIL-01-ASM-02 @BRAND-01-S2"
- L5 · 2026-11-30 · replaces: apps/api/tests/unit/test_readme_logo_and_screenshots.py "the README opens with the app logo above the name @DOC-09-S1 @assumption:DOC-09-ASM-02" · looks for the old title ClubNahuelMosse in the README h1, and the title is Court Booking · by: apps/api/tests/unit/test_brand_replacements.py "the README opens with the app logo above the name @DOC-09-S1 @assumption:DOC-09-ASM-02 @BRAND-01-S2"
- L6 · 2026-11-30 · replaces: apps/api/tests/scenarios/test_non_functional_requirements.py "the app is called ClubNahuelMosse on the device and the repository has the same name @RNF-01-H01-01" · it already fails on the repository name (replaced by REPO-01) and also asserts the label and the pubspec name ClubNahuelMosse · by: tests/brand.test.mjs "the app is called Court Booking on the device, in its catalogs and on the login @BRAND-01-S1 @BRAND-01-S2 @BRAND-01-ASM-01 @BRAND-01-ASM-08"
- L7 · 2026-11-30 · declared · kit · no judge agent type exists in this session: the PLAN review ran on an oracle with the judge rules and judge.md was written from its report
- L8 · 2026-11-30 · declared · attacks · the card only changes API texts (title, email sender, recovery page); the attacks line reads /health of the API started by the app line, which needs the Postgres of the API
- L9 · 2026-11-30 · declared · RED · tests/brand.test.mjs fails on the old brand before any change
