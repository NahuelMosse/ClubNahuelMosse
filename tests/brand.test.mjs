// The brand of the app: Court Booking on the device, in the texts, in the package and in the logo.
import { execFileSync } from 'node:child_process';
import { readFileSync, existsSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { inflateSync } from 'node:zlib';
import { test } from 'node:test';
import assert from 'node:assert/strict';

const repo = resolve(import.meta.dirname, '..');
const read = (...path) => readFileSync(join(repo, ...path), 'utf8');
const files = () => execFileSync('git', ['-C', repo, 'ls-files'], { encoding: 'utf8', maxBuffer: 1 << 26 }).split('\n').filter(Boolean);
const res = ['apps', 'mobile', 'android', 'app', 'src', 'main', 'res'];

// Reads an 8-bit RGBA PNG: the size and a pixel reader.
const decode = (path) => {
  const buffer = readFileSync(join(repo, ...path));
  const width = buffer.readUInt32BE(16);
  const height = buffer.readUInt32BE(20);
  assert.equal(buffer[24], 8, `${path.join('/')} is 8 bits per channel`);
  assert.equal(buffer[25], 6, `${path.join('/')} is RGBA`);
  const chunks = [];
  for (let at = 8; at < buffer.length; ) {
    const size = buffer.readUInt32BE(at);
    if (buffer.toString('latin1', at + 4, at + 8) === 'IDAT') chunks.push(buffer.subarray(at + 8, at + 8 + size));
    at += 12 + size;
  }
  const raw = inflateSync(Buffer.concat(chunks));
  const stride = width * 4;
  const pixels = Buffer.alloc(stride * height);
  for (let y = 0; y < height; y++) {
    const filter = raw[y * (stride + 1)];
    for (let x = 0; x < stride; x++) {
      const value = raw[y * (stride + 1) + 1 + x];
      const left = x >= 4 ? pixels[y * stride + x - 4] : 0;
      const up = y > 0 ? pixels[(y - 1) * stride + x] : 0;
      const upLeft = y > 0 && x >= 4 ? pixels[(y - 1) * stride + x - 4] : 0;
      const paeth = () => {
        const p = left + up - upLeft;
        const [a, b, c] = [Math.abs(p - left), Math.abs(p - up), Math.abs(p - upLeft)];
        return a <= b && a <= c ? left : b <= c ? up : upLeft;
      };
      const predictor = [0, left, up, (left + up) >> 1, paeth()][filter];
      pixels[y * stride + x] = (value + predictor) & 255;
    }
  }
  const at = (x, y) => [...pixels.subarray(y * stride + x * 4, y * stride + x * 4 + 4)];
  return { width, height, at };
};

test('the app is called Court Booking on the device, in its catalogs and on the login @BRAND-01-S1 @BRAND-01-S2 @BRAND-01-ASM-01 @BRAND-01-ASM-08', () => {
  assert.ok(read('apps', 'mobile', 'android', 'app', 'src', 'main', 'AndroidManifest.xml').includes('android:label="Court Booking"'));
  for (const language of ['es', 'en']) {
    const catalog = JSON.parse(read('apps', 'mobile', 'lib', 'l10n', `app_${language}.arb`));
    assert.equal(catalog.appName, 'Court Booking', `appName in ${language}`);
    assert.equal(catalog.notificationFrom, 'COURT BOOKING · {when}', `notificationFrom in ${language}`);
  }
  const generated = ['app_localizations.dart', 'app_localizations_es.dart', 'app_localizations_en.dart'].map((name) => read('apps', 'mobile', 'lib', 'l10n', name)).join('\n');
  assert.ok(generated.includes("'Court Booking'"));
  assert.ok(generated.includes('COURT BOOKING · '));
  const brand = read('apps', 'mobile', 'lib', 'features', 'session', 'presentation', 'login_brand.dart');
  assert.ok(brand.includes("text: 'COURT '") && brand.includes("text: 'BOOKING'"));
  assert.ok(!/NAHUELMOSSE|CLUB /.test(brand));
});

// What keeps the old name on purpose: each pattern is a kept identifier with its ASM.
const kept = [
  /ar\.edu\.unimoron\.clubnahuelmosse/, // BRAND-01-ASM-02
  /clubnahuelmosse-(api|db)/, // BRAND-01-ASM-03
  /demo-clubnahuelmosse/, // BRAND-01-ASM-04
  /clubnahuelmosse:\/\//, /scheme[=:"]+\s*"?clubnahuelmosse/, // BRAND-01-ASM-05
  /getLogger\("clubnahuelmosse\./, /clubnahuelmosse-docs/, /"name": "clubnahuelmosse"/, /@clubnahuelmosse\.test/, // BRAND-01-ASM-06
];
const oldBrand = /clubnahuelmosse|club nahuel mosse|club_nahuel/i;
const oldWordmark = /\bNAHUELMOSSE\b/; // the GitHub account of the author, NahuelMosse, is not the brand
const old = { test: (line) => oldBrand.test(line) || oldWordmark.test(line) };
const frozen = /^(specs|\.claude)\/|^tests\/|^apps\/mobile\/(test|integration_test)\/|^apps\/api\/tests\/|^docs-site\/tests\/|package-lock\.json$|uv\.lock$|pubspec\.lock$|\.(png|jpg|jar)$/;

test('no file outside the kept list names the old brand @BRAND-01-S1 @BRAND-01-S2', () => {
  const found = [];
  for (const file of files().filter((f) => !frozen.test(f))) {
    read(file).split('\n').forEach((line, index) => {
      if (old.test(line) && !kept.some((pattern) => pattern.test(line))) found.push(`${file}:${index + 1} ${line.trim().slice(0, 100)}`);
    });
  }
  assert.deepEqual(found, []);
});

test('the API, its emails, the README and the docs site say Court Booking @BRAND-01-S1 @BRAND-01-S2', () => {
  const main = read('apps', 'api', 'app', 'main.py');
  assert.ok(main.includes('title="Court Booking API"'));
  assert.ok(main.includes('Sports space booking API of Court Booking.'));
  assert.equal(JSON.parse(read('apps', 'api', 'openapi.json')).info.title, 'Court Booking API');
  const page = read('apps', 'api', 'app', 'modules', 'password_recovery', 'routes.py');
  assert.ok(page.includes('<title>Court Booking</title>') && page.includes('Opening the Court Booking app…'));
  assert.ok(read('apps', 'api', 'app', 'shared', 'email.py').includes('SENDER_NAME = "Court Booking"'));
  assert.ok(read('apps', 'api', 'app', 'shared', 'email_template.py').includes('BRAND = "COURT BOOKING"'));
  const readme = read('README.md');
  assert.ok(readme.includes('<h1 align="center">Court Booking</h1>') && readme.includes('alt="Court Booking logo"'));
  assert.ok(read('docs-site', 'docusaurus.config.js').includes("title: 'Court Booking'"));
  assert.ok(read('docs', 'technical', 'architecture.md').startsWith('# Architecture · Court Booking'));
});

test('the Dart package is court_booking and no Dart file imports clubnahuelmosse @BRAND-01-S5', () => {
  assert.match(read('apps', 'mobile', 'pubspec.yaml'), /^name: court_booking$/m);
  const dart = files().filter((f) => f.startsWith('apps/mobile/') && f.endsWith('.dart'));
  assert.ok(dart.filter((f) => read(f).includes('package:court_booking/')).length > 100, 'the files import the new package');
  assert.deepEqual(dart.filter((f) => read(f).includes('package:clubnahuelmosse/')), []);
});

test('the identifiers Firebase and Render know the app by stay @BRAND-01-ASM-02 @BRAND-01-ASM-03 @BRAND-01-ASM-04 @BRAND-01-ASM-05 @BRAND-01-ASM-06', () => {
  const gradle = read('apps', 'mobile', 'android', 'app', 'build.gradle.kts');
  assert.ok(gradle.includes('applicationId = "ar.edu.unimoron.clubnahuelmosse"'));
  assert.ok(gradle.includes('namespace = "ar.edu.unimoron.clubnahuelmosse"'));
  assert.ok(existsSync(join(repo, 'apps/mobile/android/app/src/main/kotlin/ar/edu/unimoron/clubnahuelmosse/MainActivity.kt')));
  const render = read('render.yaml');
  assert.ok(render.includes('name: clubnahuelmosse-api') && render.includes('name: clubnahuelmosse-db'));
  assert.ok(read('apps', 'api', '.env.example').includes('FIREBASE_PROJECT_ID=demo-clubnahuelmosse'));
  assert.ok(read('apps', 'mobile', 'android', 'app', 'src', 'main', 'AndroidManifest.xml').includes('android:scheme="clubnahuelmosse"'));
  assert.ok(read('apps', 'api', 'app', 'shared', 'email.py').includes('getLogger("clubnahuelmosse.email")'));
});

test('the logo mark draws the letters CB in the court and the vector drawables follow it @BRAND-01-S3', () => {
  const painter = read('apps', 'mobile', 'lib', 'common', 'logo_mark.dart');
  assert.ok(painter.includes('letterC') && painter.includes('letterB'));
  assert.ok(!/letterN|drawCircle|the club's N|and the ball/.test(painter));
  assert.ok(painter.includes('drawRRect(court, thin)'), 'the court stays');
  for (const drawable of ['isotipo.xml', 'ic_notificacion.xml']) {
    const xml = read(...res, 'drawable', drawable);
    assert.ok(xml.includes('M35.1,22.58 A11.5,11.5 0 1 0 35.1,41.42'), `${drawable} draws the C`);
    assert.ok(xml.includes('M41.5,20.5 V43.5'), `${drawable} draws the B`);
    assert.ok(!xml.includes('A5,5 0 1 0 51,14') && !xml.includes('M18,46 V18'), `${drawable} no longer draws the N and the ball`);
  }
});

test('the launcher images and the README logo show the CB mark @BRAND-01-S4 @BRAND-01-ASM-07 @BRAND-01-ASM-09', () => {
  const icon = decode(['apps', 'mobile', 'assets', 'icono', 'icono.png']);
  const foreground = decode(['apps', 'mobile', 'assets', 'icono', 'icono_primer_plano.png']);
  assert.deepEqual([icon.width, icon.height, foreground.width, foreground.height], [1024, 1024, 1024, 1024]);
  // Grid of 64 over 640 px from 192: the court center (32, 32), the stem of the B (41.5, 32) and the old ball (46, 14).
  const center = [512, 512];
  const stem = [607, 512];
  const oldBall = [652, 332];
  assert.deepEqual(icon.at(5, 5), [0xd4, 0xff, 0x3d, 255]);
  assert.deepEqual(icon.at(...center), [0xd4, 0xff, 0x3d, 255], 'the old N crossed the center');
  assert.deepEqual(icon.at(...oldBall), [0xd4, 0xff, 0x3d, 255], 'the ball is gone');
  assert.ok(icon.at(...stem)[0] < 40, 'the stem of the B is dark');
  assert.equal(foreground.at(...center)[3], 0);
  assert.equal(foreground.at(...oldBall)[3], 0);
  assert.ok(foreground.at(...stem)[3] > 200 && foreground.at(...stem)[0] < 40);
  assert.deepEqual(readFileSync(join(repo, 'docs', 'logo.png')), readFileSync(join(repo, 'apps', 'mobile', 'assets', 'icono', 'icono.png')));
  const sizes = { mdpi: [48, 108], hdpi: [72, 162], xhdpi: [96, 216], xxhdpi: [144, 324], xxxhdpi: [192, 432] };
  for (const [density, [launcher, front]] of Object.entries(sizes)) {
    const image = decode([...res, `mipmap-${density}`, 'ic_launcher.png']);
    assert.equal(image.width, launcher);
    assert.ok(image.at(image.width >> 1, image.height >> 1)[0] > 150, `the ${density} icon has no N through its center`);
    const layer = decode([...res, `drawable-${density}`, 'ic_launcher_foreground.png']);
    assert.equal(layer.width, front);
    assert.equal(layer.at(layer.width >> 1, layer.height >> 1)[3], 0, `the ${density} foreground has no N through its center`);
  }
  assert.match(read('apps', 'mobile', 'pubspec.yaml'), /flutter_launcher_icons:[\s\S]*ios: false/);
  assert.ok(!existsSync(join(repo, 'apps', 'mobile', 'ios')));
});

test('the attacks configuration suppresses only the two existing findings of /health @BRAND-01-ASM-10', () => {
  const config = JSON.parse(read('specs', 'BRAND-01-court-booking', 'http-attack.config.json'));
  assert.deepEqual(config.ignore.map((entry) => entry.id), ['head-unsupported:head:HEAD /health', 'not-run:path-params:GET {item}']);
  assert.ok(config.ignore.every((entry) => entry.reason.includes('BRAND-01-ASM-10')));
});
