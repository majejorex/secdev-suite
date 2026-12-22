// Turns a `claude plugin eval --json` result into the Markdown tables of docs/benchmark/README.md.
// Usage: node bench/report.mjs <aggregate-result.json>
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

const ARMS = ['without', 'with'];
const frac = (k, n) => (n ? `${k}/${n}` : 'n/a');
const usd = (x) => `$${x.toFixed(2)}`;

export function table(aggregate) {
  const rows = [];
  const total = { without: [0, 0], with: [0, 0] };
  const cost = { without: 0, with: 0 };
  const errors = [];
  for (const c of aggregate.cases) {
    const checks = new Map(); // grader name -> { without: [k, n], with: [k, n] }
    for (const arm of ARMS) {
      for (const r of c.arms?.[arm] ?? []) {
        cost[arm] += r.costUsd ?? 0;
        if (r.error) { errors.push(`${c.name} (${arm}): ${r.error}`); continue; } // infrastructure failure: listed, not scored
        for (const g of r.graders ?? []) {
          if (!g.scored) continue; // indicator graders (did the skill fire) are not part of the score
          const s = checks.get(g.name) ?? { without: [0, 0], with: [0, 0] };
          s[arm][0] += g.passed ? 1 : 0;
          s[arm][1] += 1;
          checks.set(g.name, s);
        }
      }
    }
    if (!checks.size) rows.push(`| ${c.name} | (no scored run) | n/a | n/a |`); // every run errored: keep the case visible
    for (const [name, s] of checks) {
      rows.push(`| ${c.name} | ${name} | ${frac(...s.without)} | ${frac(...s.with)} |`);
      for (const arm of ARMS) { total[arm][0] += s[arm][0]; total[arm][1] += s[arm][1]; }
    }
  }
  const out = [
    '| Case | Check | Without secdev | With secdev |',
    '|---|---|---|---|',
    ...rows,
    `| **Total** | | **${frac(...total.without)}** | **${frac(...total.with)}** |`,
    `| Cost | | ${usd(cost.without)} | ${usd(cost.with)} |`,
  ];
  if (errors.length) out.push('', 'Runs not scored (infrastructure):', ...errors.map((e) => `- ${e}`));
  return out.join('\n');
}

if (process.argv[1] && fileURLToPath(import.meta.url) === process.argv[1]) {
  const a = JSON.parse(readFileSync(process.argv[2], 'utf8'));
  console.log(`Claude Code ${a.claudeVersion} · total cost ${usd(a.costUsd ?? 0)}\n`);
  console.log(table(a));
}
