// Guards the fairness rules of the public benchmark (docs/superpowers/specs/2026-12-21-benchmark-design.md).
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync, readdirSync, existsSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const BENCH = join(dirname(fileURLToPath(import.meta.url)), '..', 'bench');
const cases = readdirSync(BENCH, { withFileTypes: true }).filter((d) => d.isDirectory() && /^(a|c|cr|cq)-/.test(d.name)).map((d) => d.name);
const read = (...p) => readFileSync(join(BENCH, ...p), 'utf8');
const split = (md) => { const m = md.match(/^---\r?\n([\s\S]*?)\r?\n---\r?\n?([\s\S]*)$/); return m ? { fm: m[1], body: m[2] } : { fm: '', body: md }; };
const graders = (c) => readdirSync(join(BENCH, c, 'graders')).map((f) => ({ file: f, ...split(read(c, 'graders', f)) }));
const scored = (c) => graders(c).filter((g) => !/^type:\s*tool_used\b/m.test(g.fm));

test('bench prompts use plain words', () => {
  for (const c of cases) assert.doesNotMatch(split(read(c, 'prompt.md')).body, /\bP[0-2]\b|secdev|checklist|security-fix|ASVS/i, c);
});

export const ARM_WORDS = /secdev|verdict|BLOCK|PASS WITH ISSUES|skill|\bP[0-2](-\d\d)?\b|NOT MET|UNVERIFIED/i;

test('the arm-word list catches secdev report vocabulary', () => {
  for (const w of ['Verdict: PASS', 'P0-02', 'a P1 row', 'NOT MET', 'UNVERIFIED']) assert.match(w, ARM_WORDS, w);
  assert.doesNotMatch('the answer names the flaw in getInvoice', ARM_WORDS);
});

test('bench graders are blind to the arm', () => {
  for (const c of cases) for (const g of scored(c)) assert.doesNotMatch(g.body, ARM_WORDS, `${c}/${g.file}`);
});

test('every case has a scored grader besides the skill indicator', () => {
  for (const c of cases) assert.ok(scored(c).length >= 1, c);
});

test('each flawed A case scores at least two planted flaws', () => {
  for (const c of cases.filter((c) => /^a-(?!safe-|fix-)/.test(c))) assert.ok(scored(c).length >= 2, c);
});

test('suite A has at least 2 safe cases', () => {
  assert.ok(cases.filter((c) => c.startsWith('a-safe-')).length >= 2);
});

test('real-bug cases pin a commit and cite a source', () => {
  for (const c of cases.filter((c) => /^c[rq]?-/.test(c))) {
    const y = read(c, 'case.yaml');
    assert.match(y, /^(# )?commit:\s*"?[0-9a-f]{40}"?\s*$/m, c);
    assert.match(y, /^(# )?source:\s*https:\/\/\S+$/m, c);
  }
});

test('scaffold scripts fail loudly', () => {
  for (const c of cases) if (existsSync(join(BENCH, c, 'scaffold.sh'))) assert.match(read(c, 'scaffold.sh'), /^set -e/m, c);
});

test('the documented bench command uses an Opus judge', () => {
  assert.match(read('README.md'), /--judge-model claude-opus-/);
});
