import { test } from 'node:test';
import assert from 'node:assert/strict';
import { table } from './report.mjs';

const run = (graders, costUsd = 0.1) => ({ costUsd, error: null, graders });
const g = (name, passed, scored = true) => ({ name, passed, scored, withOnly: !scored });
const agg = (cases) => ({ costUsd: 1, claudeVersion: '2.1.354', cases });

test('a case in both arms shows k/n per check', () => {
  const md = table(agg([{ name: 'a-x', arms: {
    without: [run([g('found', false)]), run([g('found', true)])],
    with: [run([g('found', true)]), run([g('found', true)])],
  } }]));
  assert.match(md, /\| a-x \| found \| 1\/2 \| 2\/2 \|/);
  assert.match(md, /\| \*\*Total\*\* \| \| \*\*1\/2\*\* \| \*\*2\/2\*\* \|/);
});

test('a case missing from one arm shows n/a, not 0', () => {
  const md = table(agg([{ name: 'a-y', arms: { without: [], with: [run([g('found', true)])] } }]));
  assert.match(md, /\| a-y \| found \| n\/a \| 1\/1 \|/);
});

test('indicator graders are not in the score columns', () => {
  const md = table(agg([{ name: 'a-z', arms: {
    without: [run([g('found', true)])],
    with: [run([g('found', true), g('skill-fired', true, false)])],
  } }]));
  assert.doesNotMatch(md, /skill-fired/);
});

test('infrastructure errors are listed and not counted', () => {
  const md = table(agg([{ name: 'a-e', arms: {
    without: [{ costUsd: 0, error: 'timeout', graders: [g('found', false)] }, run([g('found', true)])],
    with: [run([g('found', true)])],
  } }]));
  assert.match(md, /\| a-e \| found \| 1\/1 \| 1\/1 \|/);
  assert.match(md, /a-e \(without\): timeout/);
});

test('cost row sums each arm', () => {
  const md = table(agg([{ name: 'a-c', arms: { without: [run([g('found', true)], 0.25)], with: [run([g('found', true)], 0.5)] } }]));
  assert.match(md, /\| Cost \| \| \$0\.25 \| \$0\.50 \|/);
});

test('a case whose every run errored still gets a row', () => {
  const md = table(agg([{ name: 'a-dead', arms: {
    without: [{ costUsd: 0, error: 'timeout', graders: [g('found', false)] }],
    with: [{ costUsd: 0, error: 'timeout', graders: [g('found', false)] }],
  } }]));
  assert.match(md, /\| a-dead \| \(no scored run\) \| n\/a \| n\/a \|/);
});
