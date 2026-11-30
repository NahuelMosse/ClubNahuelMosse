// The name of the app on the device and the name of its GitHub repository.
import { execFileSync } from 'node:child_process';
import { readFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { test } from 'node:test';
import assert from 'node:assert/strict';

const repo = resolve(import.meta.dirname, '..');
const read = (...path) => readFileSync(join(repo, ...path), 'utf8');
const label = 'Court Booking';
const applicationId = 'ar.edu.unimoron.clubnahuelmosse';
const repository = 'court-booking-app';

test('the app is called ClubNahuelMosse on the device and the repository is court-booking-app @RNF-01-H01-01 @REPO-01-S1 @REPO-01-ASM-01 @REPO-01-ASM-02', () => {
  assert.ok(read('apps', 'mobile', 'android', 'app', 'src', 'main', 'AndroidManifest.xml').includes(`android:label="${label}"`));
  assert.ok(read('apps', 'mobile', 'android', 'app', 'build.gradle.kts').includes(`applicationId = "${applicationId}"`));
  assert.match(read('apps', 'mobile', 'pubspec.yaml'), new RegExp('^name: court_booking$', 'm'));
  const origin = execFileSync('git', ['-C', repo, 'remote', 'get-url', 'origin'], { encoding: 'utf8' }).trim();
  assert.match(origin, new RegExp(`^(https://github\\.com/|git@github\\.com:)[^/]+/${repository}(\\.git)?$`));
});
