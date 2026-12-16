#!/usr/bin/env node
// One-command Android device test for FishTankSim.
// Requires: adb on PATH, phone connected with USB debugging authorized, APK in dist/.
// Usage: node tools/test-android-device.mjs
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';

const root = path.resolve(import.meta.dirname, '..');
const apk = path.join(root, 'dist', 'FishTankSim-0.2.1-debug.apk');
const pkg = 'com.dex008.fishtanksim';
const activity = pkg + '/.MainActivity';
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const adb = (args, opts = {}) => execFileSync('adb', args, { encoding: 'utf8', maxBuffer: 32 * 1024 * 1024, ...opts });

function connectHelp() {
  console.log(`
No authorized Android device found.

On the Tecno phone:
  1. Settings -> About phone -> tap "Build number" 7 times.
  2. Settings -> System -> Developer options -> enable "USB debugging"
     (also enable "Install via USB" if your HiOS version shows it).
  3. Plug in with a data-capable USB cable, choose "File transfer / MTP".
  4. When the "Allow USB debugging?" prompt appears, tick "Always allow" and tap Allow.
  5. Run this script again:  node tools/test-android-device.mjs

Wireless debugging (optional):
  Developer options -> Wireless debugging -> Pair device with pairing code
  adb pair <ip>:<pair-port>   (enter the 6-digit code on the PC)
  adb connect <ip>:<debug-port>
  then run this script.

Check manually with:  adb devices -l   (the phone should say "device", not "unauthorized")
`);
}

async function main() {
  try {
    adb(['version']);
  } catch (e) {
    console.error('adb was not found on PATH. Install Android platform-tools first.');
    process.exit(1);
  }
  const devices = adb(['devices', '-l']);
  const rows = devices.split(/\r?\n/).map((l) => l.trim())
    .filter((l) => /^(\S+)\s+(device|unauthorized|offline|recovery|sideload)\b/.test(l));
  const ready = rows.find((l) => /^(\S+)\s+device\b/.test(l));
  const unauthorized = rows.find((l) => /^(\S+)\s+unauthorized\b/.test(l));
  console.log(devices.trim());
  if (!ready) {
    if (unauthorized) console.log('\nA phone is connected but is UNAUTHORIZED. Unlock it and accept the "Allow USB debugging?" prompt.');
    connectHelp();
    process.exit(2);
  }
  if (!fs.existsSync(apk)) {
    console.error('APK not found: ' + apk);
    process.exit(1);
  }
  const serial = ready.split(/\s+/)[0];
  const A = (args, opts = {}) => adb(['-s', serial, ...args], opts);
  console.log('\nDevice:', serial);
  for (const prop of ['ro.product.manufacturer', 'ro.product.model', 'ro.build.version.release', 'ro.build.version.sdk']) {
    try { console.log(' ', prop + ':', A(['shell', 'getprop', prop]).trim()); } catch {}
  }
  try {
    const wv = A(['shell', 'dumpsys', 'webviewupdate']);
    const line = wv.split(/\r?\n/).find((l) => /Current WebView package/i.test(l));
    if (line) console.log(' ', line.trim());
  } catch {}

  console.log('\nInstalling', path.basename(apk), '...');
  console.log(A(['install', '-r', apk]).trim());

  A(['shell', 'am', 'force-stop', pkg]);
  try { A(['shell', 'input', 'keyevent', 'KEYCODE_WAKEUP']); A(['shell', 'wm', 'dismiss-keyguard']); } catch {}
  console.log('Launching FishTankSim ...');
  console.log(A(['shell', 'am', 'start', '-W', '-n', activity]).trim());
  await sleep(10000);

  const shots = path.join(root, 'screenshots');
  fs.mkdirSync(shots, { recursive: true });
  const shot = path.join(shots, 'android-device.png');
  A(['shell', 'screencap', '-p', '/sdcard/tanksim-test.png']);
  A(['pull', '/sdcard/tanksim-test.png', shot]);
  try { A(['shell', 'rm', '/sdcard/tanksim-test.png']); } catch {}
  console.log('\nScreenshot saved:', shot);

  try {
    const logs = A(['logcat', '-d', '-t', '600']);
    const relevant = logs.split(/\r?\n/).filter((l) => /(chromium|AndroidRuntime|fishtanksim|Console|Capacitor)/i.test(l));
    console.log('\nRelevant recent log lines:');
    console.log(relevant.slice(-30).join('\n') || '(none)');
    fs.writeFileSync(path.join(root, 'tools', 'android-device-logcat.txt'), logs);
  } catch (e) {
    console.log('Could not read logcat:', e.message);
  }

  console.log('\nCHECK ON PHONE: tank should be visible and animated. Tap Plants (CARE) for the care popover.');
  console.log('If it is black or crashes: copy the relevant log lines above / send tools/android-device-logcat.txt.');
}

main().catch((e) => {
  console.error('DEVICE TEST FAILED:', e.message);
  process.exit(1);
});
