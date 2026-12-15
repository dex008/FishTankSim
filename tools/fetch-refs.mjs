// Downloads the three Wikimedia Commons reference photos used by make_skins.py.
// Run: node tools/fetch-refs.mjs
import fs from 'node:fs';
import path from 'node:path';

const dir = path.join(import.meta.dirname, 'refs');
fs.mkdirSync(dir, { recursive: true });
const UA = 'TankSimDev/1.0 (local aquarium simulation research)';
const files = [
  ['neon-tetra.jpg', 'https://upload.wikimedia.org/wikipedia/commons/thumb/9/97/Neonsalmler_Paracheirodon_innesi.jpg/960px-Neonsalmler_Paracheirodon_innesi.jpg'],
  ['platy2.jpg', 'https://commons.wikimedia.org/wiki/Special:FilePath/Xiphophorus_maculatus_Platy.JPG?width=960'],
  ['angelfish-a.jpg', 'https://commons.wikimedia.org/wiki/Special:FilePath/Pterophyllum%20scalare%2003.jpg?width=900']
];
for (const [name, url] of files) {
  try {
    const res = await fetch(url, { redirect: 'follow', headers: { 'User-Agent': UA } });
    if (!res.ok) throw new Error('HTTP ' + res.status);
    const buf = Buffer.from(await res.arrayBuffer());
    fs.writeFileSync(path.join(dir, name), buf);
    console.log('saved', name, buf.length);
  } catch (e) {
    console.log('failed', name, e.message);
  }
  await new Promise((r) => setTimeout(r, 2500));
}
