// The app runs on Flutter 3.50 with go_router 18, firebase 17 and the material_ui and cupertino_ui packages.
import { existsSync, globSync, readFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { test } from 'node:test';
import assert from 'node:assert/strict';

const repo = resolve(import.meta.dirname, '..');
const mobile = join(repo, 'apps', 'mobile');
const read = (...path) => readFileSync(join(repo, ...path), 'utf8');
const workflow = read('.github', 'workflows', 'ci.yml');
const pubspec = read('apps', 'mobile', 'pubspec.yaml');
const lock = read('apps', 'mobile', 'pubspec.lock');
const sources = ['lib', 'test', 'integration_test'].flatMap((dir) => globSync(`${dir}/**/*.dart`, { cwd: mobile }).map((file) => join(mobile, file)));
const lockedVersion = (name) => lock.match(new RegExp(`^ {2}${name}:\\n(?: {4}.*\\n)*? {4}version: "([^"]+)"`, 'm'))?.[1];

test('the app job installs Flutter 3.50.1, the SDK floor of the app is Dart 3.13.0 and the lock says Dart 3.13.0 and Flutter 3.47.0 @CI-03-S1 @CI-03-ASM-01', () => {
  assert.match(workflow, /flutter-version: 3\.50\.1\n/);
  assert.match(pubspec, /^ {2}sdk: \^3\.13\.0$/m);
  assert.match(lock, /^ {2}dart: ">=3\.13\.0 <4\.0\.0"$/m);
  assert.match(lock, /^ {2}flutter: ">=3\.47\.0"$/m);
});

test('the app depends on go_router 18 and firebase 17, locked at the versions of the Dependabot PRs @CI-03-S2', () => {
  assert.match(pubspec, /^ {2}go_router: \^18\.1\.4$/m);
  assert.match(pubspec, /^ {2}firebase_core: \^5\.2\.0$/m);
  assert.match(pubspec, /^ {2}firebase_auth: \^7\.1\.0$/m);
  assert.match(pubspec, /^ {2}firebase_messaging: \^17\.1\.0$/m);
  assert.equal(lockedVersion('go_router'), '18.1.4');
  assert.equal(lockedVersion('firebase_core'), '5.2.0');
  assert.equal(lockedVersion('firebase_auth'), '7.1.0');
  assert.equal(lockedVersion('firebase_messaging'), '17.1.0');
});

test('the Material and Cupertino widgets come from material_ui and cupertino_ui, direct dependencies, and none imports package:flutter/material.dart, as go_router 18 asks @CI-03-S2 @CI-03-ASM-02', () => {
  assert.match(pubspec, /^ {2}material_ui: \^1\.11\.0$/m);
  assert.match(pubspec, /^ {2}cupertino_ui: \^1\.1\.6$/m);
  const old = sources.filter((file) => readFileSync(file, 'utf8').includes("package:flutter/material.dart"));
  assert.deepEqual(old, []);
});

test('the localization delegates come from material_ui and cupertino_ui, kept by hand @CI-03-S2 @CI-03-ASM-03', () => {
  const generated = readFileSync(join(mobile, 'lib', 'l10n', 'app_localizations.dart'), 'utf8');
  assert.match(generated, /import 'package:material_ui\/material_ui\.dart';/);
  assert.match(generated, /import 'package:cupertino_ui\/cupertino_ui\.dart';/);
  assert.doesNotMatch(generated, /import 'package:flutter_localizations\/flutter_localizations\.dart';/);
  assert.match(pubspec, /^ {2}generate: false$/m);
  const tests = sources.filter((file) => /GlobalMaterialLocalizations/.test(readFileSync(file, 'utf8')) && !/package:material_ui/.test(readFileSync(file, 'utf8')));
  assert.deepEqual(tests, []);
});

test('the constructors take their private fields as named parameters @CI-03-S2 @CI-03-ASM-06', () => {
  const pairs = ['api', 'session', 'appearance', 'center', 'repository'].map((name) => `_${name} = ${name}`);
  const offenders = globSync('lib/**/*.dart', { cwd: mobile }).filter((file) => {
    const text = readFileSync(join(mobile, file), 'utf8');
    return pairs.some((pair) => text.includes(pair));
  });
  assert.deepEqual(offenders, []);
});

test('the notification system keeps the FCM token calls, marked as deprecated on purpose @CI-03-ASM-04', () => {
  const fcm = read('apps', 'mobile', 'lib', 'features', 'notifications', 'presentation', 'fcm_notification_system.dart');
  assert.match(fcm, /deprecated_member_use\n\s+Future<String\?> token\(\) => _messaging\.getToken\(\);/);
  assert.match(fcm, /deprecated_member_use\n\s+Future<void> forgetToken\(\) => _messaging\.deleteToken\(\);/);
});

test('the app job analyzes, checks the format of lib and runs the tests @CI-03-S3 @CI-03-ASM-07', () => {
  assert.ok(existsSync(join(repo, 'apps', 'mobile', 'pubspec.lock')));
  const job = workflow.slice(workflow.indexOf('\n  mobile:'), workflow.indexOf('\n  node:'));
  assert.match(job, /run: flutter analyze\n/);
  assert.match(job, /run: dart format --output=none --set-exit-if-changed lib\n/);
  assert.match(job, /flutter test --reporter expanded/);
});

test('the current docs name the Dart of the app SDK floor @CI-03-ASM-05', () => {
  assert.match(read('apps', 'mobile', 'README.md'), /Dart `\^3\.13\.0`/);
  assert.match(read('docs', 'technical', 'architecture.md'), /Flutter \(Dart 3\.13\)/);
  assert.match(read('docs', 'technical', 'system-design.md'), /Flutter, Dart \^3\.13\.0, Android only/);
});

test('the font helper of the tests pumps the binding after loading the fonts @CI-03-ASM-08', () => {
  const mount = read('apps', 'mobile', 'test', 'support', 'mount.dart');
  assert.match(mount, /await loader\.load\(\);\n {2}\}\n.*\n {2}if \(TestWidgetsFlutterBinding\.instance\.inTest\) \{\n(?:.*\n)*? {4}await TestWidgetsFlutterBinding\.instance\.runAsync\([^;]*\);\n {4}await TestWidgetsFlutterBinding\.instance\.pump\(\);\n {2}\}/);
});

test('the routes keep the case sensitive default of go_router 18 @CI-03-ASM-09', () => {
  const offenders = globSync('lib/**/*.dart', { cwd: mobile }).filter((file) => /caseSensitive/.test(readFileSync(join(mobile, file), 'utf8')));
  assert.deepEqual(offenders, []);
});
