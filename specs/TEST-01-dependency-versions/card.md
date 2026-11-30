# TEST-01 · The CI accepts dependency updates

status: proposed
cap: 45 min
sources: request of the person (text); Dependabot PR #93 (material_ui 1.11.0 to 1.11.1, cupertino_ui 1.1.6 to 1.1.7) with the "Repo and docs site · node tests" job red on a frozen test of CI-03
not_read: none: there is no Jira and no attachments

## Specs

- S1 · "the CI must accept patch and minor updates of material_ui and cupertino_ui"
- S2 · "the CI must accept patch and minor updates of go_router, firebase_core, firebase_auth and firebase_messaging"
- TEST-01-ASM-01 · S1 and S2 do not let a major version through: go_router 18 and firebase 17 stay what CI-03-S2 asks (each package keeps its current major), and the lock must resolve to the same major as the constraint · S2
- TEST-01-ASM-02 · material_ui and cupertino_ui may carry any version constraint, but stay direct dependencies under `dependencies:` of `pubspec.yaml`, and no Dart file of the app imports `package:flutter/material.dart` or `package:flutter/cupertino.dart` · S1

## Tasks

- T1 · S1,TEST-01-ASM-02 · tests/dependency-versions.test.mjs · tests: tests/dependency-versions.test.mjs "the Material and Cupertino widgets come from material_ui and cupertino_ui, direct dependencies with any version, and none imports package:flutter/material.dart or cupertino.dart @CI-03-S2 @CI-03-ASM-02 @TEST-01-S1 @TEST-01-ASM-02"
  new: tests/flutter-migration.test.mjs pins ^1.11.0 and ^1.1.6 (CI-03-ASM-02); nothing else reads these two packages
- T2 · S2,TEST-01-ASM-01 · tests/dependency-versions.test.mjs · tests: tests/dependency-versions.test.mjs "the app depends on go_router 18 and firebase 17, in any minor or patch, and the lock resolves the same major @CI-03-S2 @TEST-01-S2 @TEST-01-ASM-01"
  new: tests/flutter-migration.test.mjs pins ^18.1.4, ^5.2.0, ^7.1.0, ^17.1.0 and the locked versions (CI-03-S2); nothing else reads them

## Changes to existing behavior

- tests/flutter-migration.test.mjs · its two tests that pin exact dependency versions leave the file, replaced by tests/dependency-versions.test.mjs; its other tests stay valid
- apps/mobile/pubspec.yaml and pubspec.lock · none: only what the tests accept changes

## Look

- plain: the card changes no screen; it only replaces two tests

## Gate

```
node: node --test tests/dependency-versions.test.mjs tests/flutter-migration.test.mjs tests/flutter-sdk.test.mjs tests/ci.test.mjs
lint: npx -y eslint@9 --no-config-lookup --rule {"no-unused-vars":"error"} tests/dependency-versions.test.mjs tests/flutter-migration.test.mjs
no-visual: the card touches no screen of the app
no-docs: the card changes no behavior or contract, only the tests that guard the dependency versions
```

## Log

- L1 · Dependabot PR #93 (material_ui 1.11.0 to 1.11.1, cupertino_ui 1.1.6 to 1.1.7) fails the "Repo and docs site · node tests" job on the test "the Material and Cupertino widgets come from material_ui and cupertino_ui, direct dependencies, and none imports package:flutter/material.dart, as go_router 18 asks @CI-03-S2 @CI-03-ASM-02". It asserts an exact version string of each package, which CI-03-S2 does not ask for: it asks that the widgets come from material_ui and cupertino_ui as direct dependencies and that nothing imports package:flutter/material.dart. The CI must accept patch and minor updates of material_ui and cupertino_ui. The same freeze breaks every other dependency bump, so the exact pins of the other dependencies in frozen tests go in the same card.
- L2 · 2026-11-30 · replaces: tests/flutter-migration.test.mjs "the Material and Cupertino widgets come from material_ui and cupertino_ui, direct dependencies, and none imports package:flutter/material.dart, as go_router 18 asks @CI-03-S2 @CI-03-ASM-02" · pins an exact version of material_ui and cupertino_ui that the spec does not require, so every Dependabot bump of them breaks the CI · by: tests/dependency-versions.test.mjs "the Material and Cupertino widgets come from material_ui and cupertino_ui, direct dependencies with any version, and none imports package:flutter/material.dart or cupertino.dart @CI-03-S2 @CI-03-ASM-02 @TEST-01-S1 @TEST-01-ASM-02"
- L3 · 2026-11-30 · replaces: tests/flutter-migration.test.mjs "the app depends on go_router 18 and firebase 17, locked at the versions of the Dependabot PRs @CI-03-S2" · pins the exact minor and patch of go_router and firebase_* in pubspec.yaml and pubspec.lock, which CI-03-S2 (go_router 18 and firebase 17) does not require, so every Dependabot bump of them breaks the CI · by: tests/dependency-versions.test.mjs "the app depends on go_router 18 and firebase 17, in any minor or patch, and the lock resolves the same major @CI-03-S2 @TEST-01-S2 @TEST-01-ASM-01"
- L4 · 2026-11-30 · declared · scan · the other frozen tests were searched for exact dependency pins: tests/flutter-sdk.test.mjs, tests/ci.test.mjs and the CI-03 flutter-version test pin the Flutter version of ci.yml, which Dependabot does not bump, and the Dart floor of the SDK; package.json (firebase-tools), the Python lock (certifi is a floor) and docs-site tests pin no dependency version; they stay
