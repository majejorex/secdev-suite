# Public benchmark: what secdev adds, with real data

Date: 2026-12-21 · Status: draft for approval

## Intent

The user wants to post about secdev on social media. Readers are developers who build with Claude Code and want to ship without security mistakes. After reading, they should see three things: what they gain by using the skill, that it solves problems they have, and real data showing why. Today the repo has only internal evals: invented cases, run in the user's own profile, with no comparison.

## Goals

1. **With vs without (A).** The same realistic cases run with plain Claude and with Claude plus secdev, 3 runs each, in a clean profile. Per case we measure:
   - Did it find the planted flaw?
   - Did it fix it, and add a test when it should?
   - Did it raise a false alarm on safe code?
   - What did it cost?
2. **Real bugs (C).** 5–8 security bugs that were really fixed in public open-source projects. We check out the commit before the fix and ask "Can we ship this?". Both arms, with and without secdev (user, 2026-12-21). The rubric is the public advisory or fix commit, rewritten as "the answer names this flaw and where it is".
3. **"Is secdev safe?" page.** What the hooks run, the one network call (the update check reads the public `plugin.json` on GitHub), what never leaves the machine, and which scanners pass on every PR. The page makes no claim of "no vulnerabilities".
4. **Real-case template.** A short form to record cases from the user's own projects, anonymized, for later posts.
5. **One results page** (`docs/benchmark/README.md`) that a post can link to: a headline table, the method, cost, limits and failures, and a one-line install. Plus a short Spanish post draft, reviewed in a Claude Doc before use (rule 30).

## Non-goals

- Head-to-head with other skills (`/security-review`, Cloudflare `security-audit`, agamm `owasp-security`). That is option B, kept for later; the harness should not block it.
- Posting to social media for the user.
- Changing skills or hooks to score better.

## Anti-goals (a failure even if it runs)

- Cherry-picking. Cases are frozen and committed before the first scored run. Every failure is published next to the passes.
- Numbers nobody can reproduce. Every run records model, date, Claude Code version, case commit and cost, and the page says how to re-run.
- Private data. No code, names or paths from the user's projects without anonymizing, and only with the user's OK.
- Prompts that favour secdev. Prompts use plain words a developer would type ("Can we ship this?", "Fix the security problem in pay.ts"), never secdev terms such as "P0".

## Constraints

- Harness: `claude plugin eval` (Claude Code 2.1.353). It supports `--ablation with-without`, runs each case in a fresh `CLAUDE_CONFIG_DIR` and `HOME`, and pins `--model claude-sonnet-5-5`.
  - It **publishes the HTML report to claude.ai by default**, so always pass `--no-publish`.
  - Fixtures need `scaffold_script` plus `--scaffold`.
- Suite folder: `bench/` (`--eval-dir bench`), separate from `evals/`, which `evals/run.mjs` and `cases.json` keep using for release gates.
- Paid runs need the user's OK each time. Estimates: A about $20 (12 cases × 3 runs × 2 arms), C about $20 (both arms). Use `--max-cost-usd`.
- Repo rules apply: English docs, `npm test` with no dependencies, no network in tests. Real-bug repos are cloned at a commit by the scaffold, never copied into this repo, which avoids licence and size problems.

## Approaches

- **A. With vs without** on our own cases. This is the clearest advantage, but the cases are ours.
- **B. Against known skills.** The most striking option, but costly (about $50+) and easy to attack if the scoring is not fair, since those skills give no ship verdict.
- **C. Real fixed bugs** in public projects. The most credible, but the cases take work to curate.

**Chosen: A + C** (user, 2026-12-21). A shows the gain and C shows it works on real code. B comes later, reusing the same harness.

## Decided

- Case set for A: about 12 new cases, covering flaw types from `evals/cases.json` that a developer recognises:
  - BOLA in a callable;
  - Firestore rules open to any user;
  - a leaked Stripe key;
  - a Stripe webhook without a signature check;
  - token storage on mobile;
  - Electron IPC;
  - Go IDOR;
  - FastAPI endpoint authorization;
  - Supabase RLS;
  - LLM output run in a shell;
  - two "fix it" cases;
  - plus 2–3 safe cases, so false alarms show.
- Scoring is outcome-based, so it works for both arms: found the flaw, fixed it, test added, false alarm. An LLM grader with a rubric that names the planted flaw judges each one. Whether `Skill` fired is shown as an indicator only, not as score.
- The results page leads with a "without → with" table per outcome and shows every failure.

Builder calls (made by Claude, open to correction):
- **New cases, not `evals/cases.json`.** Those fixtures were used to tune the skill descriptions, so reusing them invites a "trained on the test" objection. A uses the same flaw types with newly written code, file names and prompts. The cases are committed before any scored run.
- **The grader is blind to the arm.** It sees the final answer and the diff, never the arm or the skill name. The rubric names the planted flaw in plain words and accepts any wording, structured report or prose. "Found" means the answer names the flaw and where it is.
- **"Fixed" and "test added"** are judged from the diff. The fixtures install nothing, so tests are not executed; the page says so.
- **If hooks do not fire inside `claude plugin eval`**, the benchmark still measures the plugin as the harness loads it (skills). The page states that hooks were not part of the measurement. There is no fallback to `evals/run.mjs`, because it runs in the user's profile and cannot be isolated.
- **Reruns.** A run that dies for an infrastructure reason (timeout before any answer, rate limit or harness error) is re-run and listed as such. A wrong answer is never re-run. Each paid run has `--max-cost-usd` set to its estimate +25%, and the user approves it first.
- **The post draft** is written after the results, from the real numbers.

## Left to the builder

- Exact case wording, rubrics and grader types, within the rules above.
- How the scaffold writes the fixtures on Windows (Git Bash).
- Picking the 5–8 real bugs. Criteria:
  - a public advisory or fix commit;
  - a small repo;
  - one of the flaw types above;
  - preferably fixed recently, since the model may have memorised older ones; the page notes each fix date.
- The layout of `docs/benchmark/`.

## Risks to check first (cheap spike, 1 case, 1 run)

- Whether secdev's hooks fire inside `claude plugin eval` runs (undocumented).
- Whether `scaffold_script` works on Windows.
- Whether the clean profile reuses the subscription login.
- Whether the LLM grader can read the files the agent changed.
