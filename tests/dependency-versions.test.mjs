// The dependencies of the app are checked by what they are, not by an exact version, so a Dependabot patch or minor update passes.
import { globSync, readFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { test } from 'node:test';
import assert from 'node:assert/strict';

const repo = resolve(import.meta.dirname, '..');
const mobile = join(repo, 'apps', 'mobile');
const pubspec = readFileSync(join(mobile, 'pubspec.yaml'), 'utf8');
const lock = readFileSync(join(mobile, 'pubspec.lock'), 'utf8');
const sources = ['lib', 'test', 'integration_test'].flatMap((dir) => globSync(`${dir}/**/*.dart`, { cwd: mobile }).map((file) => join(mobile, file)));

const directDependencies = pubspec.match(/^dependencies:\n((?: {2}.*\n|\n)*)/m)?.[1] ?? '';
const constraintOf = (name) => directDependencies.match(new RegExp(`^ {2}${name}: (\\S+)$`, 'm'))?.[1];
const lockedVersion = (name) => lock.match(new RegExp(`^ {2}${name}:\\n(?: {4}.*\\n)*? {4}version: "([^"]+)"`, 'm'))?.[1];

test('the Material and Cupertino widgets come from material_ui and cupertino_ui, direct dependencies with any version, and none imports package:flutter/material.dart or cupertino.dart @CI-03-S2 @CI-03-ASM-02 @TEST-01-S1 @TEST-01-ASM-02', () => {
  assert.ok(constraintOf('material_ui'), 'material_ui is not under dependencies:');
  assert.ok(constraintOf('cupertino_ui'), 'cupertino_ui is not under dependencies:');
  const old = sources.filter((file) => /package:flutter\/(?:material|cupertino)\.dart/.test(readFileSync(file, 'utf8')));
  assert.deepEqual(old, []);
});

test('the app depends on go_router 18 and firebase 17, in any minor or patch, and the lock resolves the same major @CI-03-S2 @TEST-01-S2 @TEST-01-ASM-01', () => {
  const majors = { go_router: 18, firebase_core: 5, firebase_auth: 7, firebase_messaging: 17 };
  for (const [name, major] of Object.entries(majors)) {
    assert.match(constraintOf(name) ?? '', new RegExp(`^\\^${major}\\.\\d+\\.\\d+$`), `${name} constraint`);
    assert.match(lockedVersion(name) ?? '', new RegExp(`^${major}\\.\\d+\\.\\d+$`), `${name} locked version`);
  }
});
