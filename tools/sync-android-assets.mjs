// Copies the web build (index.html, src/, vendor/, skins, galleries) into the
// Android WebView assets folder. Run after web changes: node tools/sync-android-assets.mjs
import fs from 'node:fs';
import path from 'node:path';

const root = path.resolve(import.meta.dirname, '..');
const dest = path.join(root, 'android', 'app', 'src', 'main', 'assets', 'www');

fs.rmSync(dest, { recursive: true, force: true });
fs.mkdirSync(dest, { recursive: true });

function copyFile(rel, toRel = rel) {
  const src = path.join(root, rel);
  const out = path.join(dest, toRel);
  fs.mkdirSync(path.dirname(out), { recursive: true });
  fs.copyFileSync(src, out);
  return fs.statSync(out).size;
}
function copyDir(rel, toRel = rel) {
  let bytes = 0, files = 0;
  for (const name of fs.readdirSync(path.join(root, rel))) {
    if (name === '__pycache__' || name.endsWith('.pyc')) continue;
    const childRel = path.join(rel, name);
    const stat = fs.statSync(path.join(root, childRel));
    if (stat.isDirectory()) {
      const sub = copyDir(childRel, path.join(toRel, name));
      bytes += sub.bytes; files += sub.files;
    } else {
      bytes += copyFile(childRel, path.join(toRel, name)); files++;
    }
  }
  return { bytes, files };
}

let totalBytes = copyFile('index.html');
let totalFiles = 1;
for (const dir of ['src', 'vendor', 'assets/skins', 'assets/fish']) {
  const r = copyDir(dir);
  totalBytes += r.bytes; totalFiles += r.files;
}
for (const html of ['fish-gallery.html', 'scenery-gallery.html', 'fish-skin.html']) {
  totalBytes += copyFile('tools/' + html, 'tools/' + html);
  totalFiles++;
}
console.log(`Android assets synced: ${totalFiles} files, ${(totalBytes / 1048576).toFixed(2)} MB -> android/app/src/main/assets/www`);
