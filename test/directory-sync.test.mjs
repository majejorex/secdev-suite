// The directory package (directory/secdev) is a skills-only copy of skills/, without security-gate. This fails when they drift.
// security-gate is left out: its CI workflow downloads scanner binaries, and the directory's automated policy refuses that text.
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync, readdirSync, statSync, existsSync } from 'node:fs';
import { join, dirname, relative, sep } from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT = join(dirname(fileURLToPath(import.meta.url)), '..');
const PKG = join(ROOT, 'directory', 'secdev');

const LEFT_OUT = 'security-gate/';

const files = (dir, base = dir) => readdirSync(dir).flatMap((n) => {
  const p = join(dir, n);
  return statSync(p).isDirectory() ? files(p, base) : [relative(base, p).split(sep).join('/')];
}).sort();

test('directory/secdev/skills is an exact copy of skills/ without security-gate', () => {
  const src = files(join(ROOT, 'skills')).filter((f) => !f.startsWith(LEFT_OUT));
  assert.deepEqual(files(join(PKG, 'skills')), src, 'same list of files: copy skills/ again');
  for (const f of src) {
    assert.equal(readFileSync(join(PKG, 'skills', f), 'utf8'), readFileSync(join(ROOT, 'skills', f), 'utf8'), `${f} differs`);
  }
});

test('directory/secdev has the same identity as the plugin, an icon, and no code', () => {
  const root = JSON.parse(readFileSync(join(ROOT, '.claude-plugin', 'plugin.json'), 'utf8'));
  const pkg = JSON.parse(readFileSync(join(PKG, '.claude-plugin', 'plugin.json'), 'utf8'));
  for (const k of ['name', 'version', 'description', 'license', 'homepage', 'repository']) assert.equal(pkg[k], root[k], k);
  assert.ok(existsSync(join(PKG, pkg.icon)), 'icon file exists');
  const all = files(PKG);
  assert.equal(all.some((f) => /(^|\/)hooks\/|(^|\/)package(-lock)?\.json$|\.(mjs|js|sh|svg)$/.test(f)), false, 'no hooks, npm files, scripts or SVG');
  assert.equal(/curl|wget|security-gate/.test(readFileSync(join(PKG, 'README.md'), 'utf8')), false, 'README names no download command and no security-gate skill');
  assert.equal(readFileSync(join(PKG, 'LICENSE'), 'utf8'), readFileSync(join(ROOT, 'LICENSE'), 'utf8'));
});
