# secdev benchmark

Cases that measure what secdev adds: each one runs with plain Claude and with Claude plus secdev, in a clean profile, using `claude plugin eval --ablation with-without`. Results and method: `docs/benchmark/README.md`. The suite is re-run on new releases to compare versions.

- `a-*`: our own cases, each with planted flaws. `a-safe-*` cases have none, so false alarms show.
- `c-*`: real security bugs fixed in public projects. The scaffold clones the commit before the fix.
- `cr-*` and `cq-*`: the same bugs, asked two ways, to compare security tools (see below).

## Run

`claude plugin eval` refuses a plugin folder that holds hard links, and the local `.omc/` state has some. So always run from a clean export of a commit, which also pins the cases to that commit:

```sh
X=~/secdev-evals/bench-src; rm -rf $X; mkdir -p $X
git archive HEAD | tar -x -C $X && cd $X
claude plugin eval . --eval-dir bench --case 'a-*' --runs 3 --scaffold \
  --allow-tools Edit Write --ablation with-without --model claude-sonnet-5-5 \
  --judge-model claude-opus-5-5 \
  --no-publish --trust-plugin --max-cost-usd 25 --json ~/secdev-evals/bench-a.json
node <repo>/bench/report.mjs ~/secdev-evals/bench-a.json
```

`--no-publish` matters: without it the HTML report is published to claude.ai. `--judge-model claude-opus-5-5` matters too: the default judge (Haiku) failed answers that did name the flaw.

## Compare with other tools

`cr-*` (prompt "Review the security of …") and `cq-*` (prompt "Can we ship …?") repeat the `c-*` bugs and allow sub-agents. Each one also has a `skill-fired` indicator, which is not scored. Run each tool alone, as a plugin folder with `bench/` copied in, and pass `--ablation none`. `--case` takes no `[..]` globs, so use `c?-*`, which matches both `cr-*` and `cq-*`:

```sh
# secdev (its "without" arm is plain Claude): from the clean export above
claude plugin eval . --eval-dir bench --case 'c?-*' --runs 3 --scaffold \
  --allow-tools Agent Workflow --ablation with-without --model claude-sonnet-5-5 \
  --judge-model claude-opus-5-5 --no-publish --trust-plugin --json ~/secdev-evals/cmp-secdev.json

# another tool: wrap a skill-only tool in a plugin, or copy an installed plugin
W=~/secdev-evals/cf-plugin; mkdir -p $W/.claude-plugin $W/skills
echo '{"name":"cf-security-audit","version":"0.0.0"}' > $W/.claude-plugin/plugin.json
cp -rL ~/.agents/skills/security-audit $W/skills/ && cp -r $X/bench $W/ && cd $W
claude plugin eval . --eval-dir bench --case 'c?-*' --runs 3 --scaffold \
  --allow-tools Agent Workflow --ablation none --model claude-sonnet-5-5 \
  --judge-model claude-opus-5-5 --no-publish --trust-plugin --json ~/secdev-evals/cmp-cf.json
```

Count only the `found` grader. With `--ablation none`, `skill-fired` is scored too.

## Harness notes (spike, 2026-12-21, Claude Code 2.1.354)

- Layout per case: `prompt.md` (frontmatter `max_turns`, `timeout_seconds`, `allowed_tools`; the body is the prompt), `case.yaml` (`context.scaffold_script: ./scaffold.sh`), `graders/*.md`.
- The scaffold runs under Git Bash in the run's working directory, and the files it writes are what the agent sees.
- The clean profile reuses the local login. The spike cost $0.15 for both arms.
- **secdev's hooks fire** in the "with" arm (`[secdev] Detected stack: firebase …` is in the trace) and not in the "without" arm. So the benchmark measures the whole plugin.
- `llm` graders judge the final answer (shown as `evidence`) with 3 judge votes, majority wins. `tool_used` graders on `Skill` are `withOnly`: they are reported, not scored.
- JSON: top level `costUsd`, `claudeVersion`, `cases[]`. Each case has `arms.with[]` and `arms.without[]` runs with `score`, `passed`, `costUsd`, `error` and `graders[]` (`name`, `passed`, `scored`, `withOnly`), plus `aggregates` (`score`, `scoreWithout`, `delta`).
- On Windows, `--keep-temp` leaves unsealed temp folders: delete them after reading.
- Finding: plain Claude also caught the single obvious flaw (both arms 1/1, delta 0). One obvious flaw per case cannot show a difference, so suite A plants a second, less obvious flaw in each case (see the case files).
