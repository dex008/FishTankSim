// Downloads the Three.js runtime files used by TankSim into vendor/.
// Run: node tools/vendor-three.mjs
import fs from 'node:fs';
import path from 'node:path';

const root = path.resolve(import.meta.dirname, '..');
const vendor = path.join(root, 'vendor');
const base = 'https://unpkg.com/three@0.160.0';
const files = [
  ['three.module.js', `${base}/build/three.module.js`],
  ['addons/loaders/GLTFLoader.js', `${base}/examples/jsm/loaders/GLTFLoader.js`],
  ['addons/environments/RoomEnvironment.js', `${base}/examples/jsm/environments/RoomEnvironment.js`],
  ['addons/utils/BufferGeometryUtils.js', `${base}/examples/jsm/utils/BufferGeometryUtils.js`],
  ['THREE-LICENSE.txt', `${base}/LICENSE`]
];
for (const [rel, url] of files) {
  const dest = path.join(vendor, rel);
  fs.mkdirSync(path.dirname(dest), { recursive: true });
  const res = await fetch(url, { headers: { 'User-Agent': 'TankSimDev/1.0' } });
  if (!res.ok) throw new Error(`HTTP ${res.status} for ${url}`);
  const buf = Buffer.from(await res.arrayBuffer());
  fs.writeFileSync(dest, buf);
  console.log('wrote', rel, buf.length);
}
