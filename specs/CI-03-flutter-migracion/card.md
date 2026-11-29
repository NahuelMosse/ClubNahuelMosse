# CI-03 · Migrar a Flutter 3.50, go_router 18 y firebase 17

status: proposed
cap: 120 min
sources: pedido de la persona en la sesión (texto); PR #76 de Dependabot (go_router 14.8.1 → 18.1.4) y PR #83 (firebase_core 5.2.0, firebase_auth 7.1.0, firebase_messaging 17.1.0) con el CI en rojo en `flutter pub get`: piden Dart ^3.12.0 y `ci.yml` fija Flutter 3.41.9 (Dart 3.11.5); feed oficial de releases de Flutter (3.50.1, Dart 3.14.0, la última estable)
not_read: ninguno: no hay Jira ni adjuntos

## Specs

- S1 · "Subo Flutter en el CI y en pubspec"
- S2 · "adapto la app a go_router 18 y firebase 17"
- S3 · "lo paso por los tests en un PR"
- CI-03-ASM-01 · la versión es Flutter 3.50.1, la última estable (Dart 3.14.0); el piso del SDK de la app sube hasta lo que piden los paquetes resueltos: Dart 3.13.0 en `pubspec.yaml` y, en `pubspec.lock`, Dart 3.13.0 y Flutter 3.47.0, como los reescribe `flutter pub get` · S1
- CI-03-ASM-02 · go_router 18 depende de `material_ui` y `cupertino_ui`, y `package:flutter/material.dart` queda deprecado: la app los declara como dependencias directas y todo import del Material de flutter, en el código y en los tests, pasa a material_ui, en el orden de imports que pide el linter · S2
- CI-03-ASM-03 · `flutter gen-l10n` emite los delegados de `flutter_localizations`, que los widgets de `material_ui` no leen (`No MaterialLocalizations found`): `generate: false` en `pubspec.yaml` y `lib/l10n/app_localizations.dart` queda a mano con `GlobalMaterialLocalizations` de `material_ui` y `GlobalCupertinoLocalizations` de `cupertino_ui`; los tests que usan `GlobalMaterialLocalizations.delegates` lo toman de `material_ui` · S2
- CI-03-ASM-04 · `getToken()` y `deleteToken()` de firebase_messaging 17 quedan deprecados a favor de `register()` y `unregister()`, que devuelven el Firebase Installation ID y no el token FCM al que envía la API: la app sigue con las dos llamadas, con `// ignore: deprecated_member_use`, hasta que la API reciba el installation ID (cambiar eso es cambiar el contrato con la API) · S2
- CI-03-ASM-05 · el texto vigente que nombra la versión (README de la app, arquitectura, diseño del sistema) pasa a Dart 3.13; las cards y planes ya cerrados quedan como se escribieron · S1
- CI-03-ASM-06 · con Dart 3.12 los parámetros con nombre pueden ser privados: los constructores que sólo copiaban un parámetro a un campo privado (`_api = api`) pasan a `required this._api`, que es lo que pide el linter `prefer_initializing_formals`; el nombre con el que se llama al constructor no cambia · S2
- CI-03-ASM-07 · el formateador de Dart 3.14 reformatea 28 archivos de `lib` (no hay que tocar a mano): se commitea lo que devuelve `dart format lib` con ese SDK · S3
- CI-03-ASM-08 · con Flutter 3.50 `FontLoader.load()` agenda un cuadro por el aviso de cambio de fuentes y los tests que cargan fuentes terminan con un callback pendiente: `loadFonts()` de `test/support/mount.dart` (ayudante, no un test) hace un `pump` del binding al terminar · S3
- CI-03-ASM-09 · PR #76 (go_router) y PR #83 (firebase) se cierran con un comentario que apunta a este PR una vez mergeado; go_router 18 pasa a `caseSensitive: true` por defecto y la app no tiene dos rutas que difieran sólo en mayúsculas, así que no cambia nada visible · S2

## Tasks

- T1 · S1,S3,CI-03-ASM-01 · .github/workflows/ci.yml (presentation), apps/mobile/pubspec.yaml, apps/mobile/pubspec.lock, tests/flutter-migration.test.mjs, tests/ci.test.mjs, tests/flutter-sdk.test.mjs · tests: tests/flutter-migration.test.mjs "the app job installs Flutter 3.50.1, the SDK floor of the app is Dart 3.13.0 and the lock says Dart 3.13.0 and Flutter 3.47.0 @CI-03-S1 @CI-03-ASM-01"; tests/flutter-migration.test.mjs "the app job analyzes, checks the format of lib and runs the tests @CI-03-S3 @CI-03-ASM-07"
  new: no test reads the 3.50 version; tests/flutter-sdk.test.mjs and tests/ci.test.mjs pin 3.41.9 and Dart 3.11 and follow the new version (refactor-tests)
- T2 · S1,CI-03-ASM-05 · apps/mobile/README.md (presentation), docs/technical/architecture.md (presentation), docs/technical/system-design.md (presentation), tests/flutter-migration.test.mjs · tests: tests/flutter-migration.test.mjs "the current docs name the Dart of the app SDK floor @CI-03-ASM-05"
  new: tests/flutter-sdk.test.mjs names Dart 3.11 in the docs (CI-02-ASM-03), it follows the new version (refactor-tests)
- T3 · S2,CI-03-ASM-02,CI-03-ASM-03,CI-03-ASM-04,CI-03-ASM-06 · apps/mobile/lib/**/*.dart (presentation), apps/mobile/analysis_options.yaml, tests/flutter-migration.test.mjs · tests: tests/flutter-migration.test.mjs "the app depends on go_router 18 and firebase 17, locked at the versions of the Dependabot PRs @CI-03-S2"; tests/flutter-migration.test.mjs "the Material and Cupertino widgets come from material_ui and cupertino_ui, direct dependencies, and none imports package:flutter/material.dart, as go_router 18 asks @CI-03-S2 @CI-03-ASM-02"; tests/flutter-migration.test.mjs "the localization delegates come from material_ui and cupertino_ui, kept by hand @CI-03-S2 @CI-03-ASM-03"; tests/flutter-migration.test.mjs "the constructors take their private fields as named parameters @CI-03-S2 @CI-03-ASM-06"; tests/flutter-migration.test.mjs "the notification system keeps the FCM token calls, marked as deprecated on purpose @CI-03-ASM-04"
  new: Grep material.dart, GlobalMaterialLocalizations and `_api = api` in apps/mobile: nothing in lib uses material_ui yet
- T4 · S2,S3,CI-03-ASM-02,CI-03-ASM-03,CI-03-ASM-08 · apps/mobile/test/**/*.dart (presentation), apps/mobile/integration_test/**/*.dart (presentation) · tests: tests/flutter-migration.test.mjs "the Material and Cupertino widgets come from material_ui and cupertino_ui, direct dependencies, and none imports package:flutter/material.dart, as go_router 18 asks @CI-03-S2 @CI-03-ASM-02"; tests/flutter-migration.test.mjs "the localization delegates come from material_ui and cupertino_ui, kept by hand @CI-03-S2 @CI-03-ASM-03"; tests/flutter-migration.test.mjs "the font helper of the tests pumps the binding after loading the fonts @CI-03-ASM-08"
  new: the tests of the app only change their imports and the helper that loads fonts; the ASM-07 and ASM-08 lines are validated by the app job of the CI, which is the only place with the SDK
- T5 · S3,CI-03-ASM-09 · (none) · tests: tests/flutter-migration.test.mjs "the app job analyzes, checks the format of lib and runs the tests @CI-03-S3 @CI-03-ASM-07"; tests/flutter-migration.test.mjs "the routes keep the case sensitive default of go_router 18 @CI-03-ASM-09"

## Changes to existing behavior

- .github/workflows/ci.yml · el job de la app instala Flutter 3.50.1 · "the app job runs flutter analyze, the format check and flutter test judged by the replaced tests rule @CI-01-S1" stays valid
- apps/mobile/test e integration_test · cambian sólo los imports de Material y Cupertino y el ayudante `loadFonts`; cada test conserva su tag y su aserción
- apps/mobile/lib · mismos imports, constructores con parámetros privados y formato de Dart 3.14; ninguna pantalla cambia lo que muestra

## Look

- plain: la card no cambia ninguna pantalla; migra paquetes y versión de la herramienta

## Gate

```
node: node --test tests/flutter-migration.test.mjs tests/flutter-sdk.test.mjs tests/ci.test.mjs tests/semantics-tristate.test.mjs
lint: npx -y eslint@9 --no-config-lookup --rule {"no-unused-vars":"error"} tests/flutter-migration.test.mjs tests/ci.test.mjs tests/flutter-sdk.test.mjs
refactor-tests: tests/ci.test.mjs y tests/flutter-sdk.test.mjs fijan la versión de Flutter y el piso de Dart; siguen la versión nueva (3.41.9 → 3.50.1, Dart 3.11 → 3.13) sin cambiar lo que verifican; los tests de apps/mobile cambian sólo sus imports (flutter/material → material_ui) y el ayudante loadFonts sin cambiar lo que verifican
no-visual: la card no toca ninguna pantalla de la app
no-docs: la card sube la versión de la herramienta y los paquetes; no cambia comportamiento ni contrato
```

## Log

- L1 · Pedido de la persona: «Migrar», elegida entre mantener Flutter 3.41 y cerrar los PR de Dependabot, por: «Subo Flutter en el CI y en pubspec, adapto la app a go_router 18 y firebase 17, y lo paso por los tests en un PR.»
- L2 · 2026-11-29 · declared · CI-03-ASM-07 · el formato de Dart 3.14 sólo lo puede producir el SDK: lo valida el paso de formato del job de la app del CI del PR, con el resultado de dart format de ese SDK commiteado
- L3 · 2026-11-29 · declared · CI-03-ASM-09 · cerrar los PR #76 y #83 y la sensibilidad a mayúsculas de las rutas no se verifican con un test: el cierre con el comentario lo hace el mergeo del PR y las rutas las cubren los tests de la app en el CI
- L4 · 2026-11-29 · declared · gate · flutter analyze, dart format y flutter test con Flutter 3.50.1 no corren en esta máquina (no hay ese SDK instalado): los corre el job de la app del CI del PR, que es el chequeo requerido
- L5 · 2026-11-29 · declared · CI-03-ASM-08 · los tests de ASM-06 y ASM-08 se corrigieron antes del primer push, cuando todavía no estaban en main: el de ASM-06 no fallaba en RED por un regex mal armado, el de ASM-08 sigue el pump con guarda inTest (setUpAll también llama a loadFonts)
- L6 · 2026-11-29 · declared · CI-03-ASM-08 · el pump con guarda inTest no alcanzó: el aviso de fuentes llega después de load(); loadFonts espera su llegada con runAsync y recién ahí hace el pump; el test de ASM-08 sigue ese cuerpo, corregido antes de mergear
