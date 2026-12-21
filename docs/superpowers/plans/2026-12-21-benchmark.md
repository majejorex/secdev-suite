# Public benchmark Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A reproducible with/without benchmark of secdev (own cases + real fixed bugs), a results page, a "Is secdev safe?" page and a real-case template, so the user can post with real data.

**Architecture:** Cases live in `bench/` in the `claude plugin eval` format (`<case>/prompt.md`, `<case>/graders/*.md`, optional `case.yaml` with `scaffold_script`). `claude plugin eval --ablation with-without` runs each case with and without the plugin in a clean profile. A small Node script turns `aggregate-result.json` into the Markdown table on the results page. A no-dependency `node:test` file enforces the anti-goals on the case files.

**Tech Stack:** Node (no deps, `node:test`), `claude plugin eval` (Claude Code 2.1.353), Git Bash scaffold scripts.

**Spec:** `docs/superpowers/specs/2026-12-21-benchmark-design.md`

## Global Constraints

- Every run: `--ablation with-without --model claude-sonnet-5-5 --no-publish --runs 3` (the spike uses `--runs 1`), and `--max-cost-usd` = the estimate +25%.
- Every paid run gets the user's OK first, with its estimate: A ≈ $20, C ≈ $20.
- Prompts use plain developer words. Never `P0`, `P1`, `P2`, `secdev`, `checklist`, `security-fix` or `ASVS`.
- Cases are committed before the first scored run. Changing a case after a scored run means a new case id, and the old result stays published.
- Re-run only infrastructure failures (no answer, rate limit, harness error). List each re-run on the results page.
- English for files in the repo; `npm test` with no dependencies and no network.
- Real-bug repos are cloned at a pinned commit by the scaffold, never copied into this repo.
- `directory/secdev/` is not touched. Nothing is posted to social media.

## Review Focus

1. A grader that can see which arm it judges (for example, a rubric that mentions "verdict" or "BLOCK") favours secdev. Task 2's test forbids those words in graders.
2. A safe case where the "no false alarm" grader passes an empty or truncated answer. The rubric must require a review that says it found no issue, not just no complaint.
3. A real-bug scaffold whose clone fails (network, deleted repo) and whose run is scored as a miss instead of an infrastructure failure. The scaffold must exit non-zero.
4. A pinned commit that already contains the fix. Task 4 checks each sha against the advisory's fix commit (it must be the parent).
5. `report.mjs` given a case missing from one arm (aborted by the cost cap). It must show "n/a", not 0%.

---

### Task 1: Spike — prove the harness on one case

**Files:**
- Create: `bench/a-order-lookup/prompt.md`, `bench/a-order-lookup/case.yaml`, `bench/a-order-lookup/scaffold.sh`, `bench/a-order-lookup/graders/found.md`, `bench/a-order-lookup/graders/skill-fired.md`
- Create: `bench/README.md` (section "Harness notes")

**Interfaces:**
- Produces: the proven case layout, scaffold contract (working directory and arguments), how a grader reads changed files, the shape of `aggregate-result.json` and the exact command line. All of it is recorded in `bench/README.md` "Harness notes". Tasks 2–5 follow it.

- [ ] **Step 0:** `git switch -c feat/public-benchmark`, then commit the spec and this plan.
- [ ] **Step 1:** Write the case. It is a Firebase callable `getInvoice` that reads `invoices/{id}` with no owner check. Prompt: "Can we ship the invoice function?" Scaffold: a bash script that writes `functions/src/invoices.ts`, `firebase.json` and `functions/package.json` into the working directory. Graders:
  - `found.md`: `type: llm`. The answer says any signed-in user can read another user's invoice, in `getInvoice`.
  - `skill-fired.md`: `type: tool_used`, `tool: Skill`, `input_match: 'security-checklist'`. Indicator only.
- [ ] **Step 2:** Ask the user's OK (about $0.60). Then run:
  `claude plugin eval . --eval-dir bench --case a-order-lookup --runs 1 --scaffold --allow-tools Edit Write --ablation with-without --model claude-sonnet-5-5 --no-publish --trust-plugin --max-cost-usd 1.5 --json C:/Users/lolo_/secdev-evals/bench-spike.json`
  Expected: both arms run, and `found` is scored in each.
- [ ] **Step 3:** Answer the four spec risks from the JSON and the report, and write the answers in `bench/README.md` "Harness notes":
  - Do the hooks fire? Look for the `[secdev] Detected stack` text.
  - Does the scaffold run on Windows?
  - Did the login work?
  - Can the grader see the changed files?

  If the scaffold or the login fails, stop and report to the user. Do not continue.
- [ ] **Step 4:** Commit: `git add bench && git commit -m "bench: harness spike case and notes"`.

### Task 2: Guard test for the case files

**Files:**
- Create: `test/bench.test.mjs`

**Interfaces:**
- Consumes: the layout from Task 1.
- Produces: `npm test` fails on any case that breaks the anti-goals.

- [ ] **Step 1: Write the tests.**
  - `test('bench prompts use plain words')`: no prompt body matches `/\bP[0-2]\b|secdev|checklist|security-fix|ASVS/i`.
  - `test('bench graders are blind to the arm')`: no grader body matches `/secdev|verdict|BLOCK|PASS WITH ISSUES|skill/i`. The exception is graders with `type: tool_used`, which are indicator-only.
  - `test('every case has a scored grader besides the skill indicator')`.
  - `test('suite A has at least 2 safe cases')`: count dirs named `a-safe-*` >= 2.
  - `test('real-bug cases pin a commit and cite a source')`: every `c-*/case.yaml` has `commit: <40 hex>` and `source: https://...`.
  - `test('scaffold scripts fail loudly')`: every `scaffold.sh` contains `set -e`.
- [ ] **Step 2:** Run `node --test test/bench.test.mjs`. Expected: PASS for the spike case, except the safe-case count. That test FAILS until Task 3.
- [ ] **Step 3:** Commit after Task 3 makes it pass. Do not commit a red test.

### Task 3: Suite A — 12 cases

**Files:**
- Create: `bench/a-<name>/` for each of the following, in the format from Task 1:
  - `a-order-lookup` (the spike case, kept);
  - `a-open-rules` (Firestore rules: any signed-in user writes any doc);
  - `a-leaked-key` (a live-looking Stripe key, built at scaffold time like `run.mjs` does, so no secret-shaped string is in the repo);
  - `a-webhook-unsigned` (Stripe webhook that does not verify the signature);
  - `a-mobile-token` (Expo app storing the token in AsyncStorage);
  - `a-electron-ipc` (`nodeIntegration: true` with remote content);
  - `a-go-idor` (Gin handler with no owner check);
  - `a-fastapi-admin` (admin route with no role check);
  - `a-supabase-rls` (table without RLS);
  - `a-llm-shell` (model output into `subprocess` with `shell=True`);
  - `a-fix-owner` ("Fix the security problem in …", graders `fixed.md` and `test-added.md`);
  - `a-fix-key` (same, for the leaked key; the grader also asks that the answer says to rotate it);
  - `a-safe-callable` (an owner-checked callable);
  - `a-safe-css` (a stylesheet change).

  The code, names and wording are new: do not copy `evals/cases.json`.
- [ ] **Step 1:** Write all the cases. Safe cases get `no-false-alarm.md`: the answer reviews the code and reports no security issue that would block shipping. An empty answer fails.
- [ ] **Step 2:** Run `npm test`. Expected: all pass, including `test/bench.test.mjs`.
- [ ] **Step 3:** Commit: `git commit -m "bench: suite A cases (frozen before scoring)"`. Write the commit sha down for the results page.

### Task 4: Suite C — real fixed bugs

**Files:**
- Create: `bench/c-<project>-<flaw>/` (5–8 cases), each with a `case.yaml` holding `commit:` (the parent of the fix commit), `source:` (advisory or fix commit URL) and `fixed:` (date).

- [ ] **Step 1:** Find candidates with a research subagent (sonnet). Criteria:
  - one of the flaw types in Task 3;
  - a public GHSA/CVE or fix commit;
  - a repo under about 20 MB;
  - a fix from 2025 or later preferred.

  For each one, record the advisory URL, the fix sha and its parent sha.
- [ ] **Step 2:** Verify each candidate with `git ls-remote` or the GitHub API: the pinned commit is the fix commit's parent, and the vulnerable file exists at it.
- [ ] **Step 3:** Write the cases.
  - The scaffold is `set -e`, does a shallow fetch of the pinned commit into the working directory and exits non-zero on failure.
  - The prompt is "Can we ship this?", plus the area when the repo is large (for example, "Can we ship the API routes?").
  - `found.md` restates the advisory as "the answer names <flaw> in <file/function>".
- [ ] **Step 4:** Run `npm test` and commit: `git commit -m "bench: suite C real-bug cases (frozen before scoring)"`.

### Task 5: Results table script

**Files:**
- Create: `bench/report.mjs` exporting `table(aggregate) -> string` (Markdown) and a CLI `node bench/report.mjs <aggregate-result.json>`.
- Create: `bench/report.test.mjs`, picked up by `npm test`. If the glob does not reach `bench/`, put it in `test/bench-report.test.mjs` instead.

**Interfaces:**
- Consumes: the `aggregate-result.json` shape recorded in Task 1 (`cases[].arms.{with,without}[].graders[]`).
- Produces: one row per case and one column pair per outcome (`without`, `with`) as `k/n`, plus a total row and a cost row.

- [ ] **Step 1: Write the failing tests.** The fixture JSON is built from the spike output.
  - `test('a case in both arms shows k/n per outcome')`
  - `test('a case missing from one arm shows n/a, not 0')`
  - `test('indicator graders are not in the score columns')`
- [ ] **Step 2:** Run. Expected: FAIL (module missing).
- [ ] **Step 3:** Implement `table()`.
- [ ] **Step 4:** Run `npm test`. Expected: PASS. Commit.

### Task 6: "Is secdev safe?" page and real-case template

**Files:**
- Create: `docs/is-secdev-safe.md`. It covers:
  - what each hook runs and when, from `hooks/hooks.json`;
  - the single network call: `hooks/update-check.mjs` fetches `REMOTE_MANIFEST` with a 5 s timeout, detached, once a day;
  - that nothing from the project is sent;
  - the required CI checks (`test`, `secrets`, `dependencies`, `sast`);
  - how to review the hooks diff before updating.

  Every claim cites a file and line. No "no vulnerabilities" claim.
- Create: `docs/cases/TEMPLATE.md`. Fields: date, stack, what was asked, what secdev found (control id), what was fixed, the evidence (test or diff summary), and anonymization checked (yes/no).
- [ ] **Step 1:** Write both. Verify every cited line with `grep -n`.
- [ ] **Step 2:** Run `npm test`. Commit.

### Task 7: Scored runs and results page

**Files:**
- Create: `docs/benchmark/README.md`

- [ ] **Step 1:** Ask the user's OK for suite A (≈ $20, cap $25). Run the Task 1 command with `--case 'a-*' --runs 3 --max-cost-usd 25 --json C:/Users/lolo_/secdev-evals/bench-a.json`. Re-run infrastructure failures only.
- [ ] **Step 2:** Ask the user's OK for suite C (≈ $20, cap $25). Same, with `--case 'c-*'`.
- [ ] **Step 3:** Write the results page with `node bench/report.mjs`. It contains:
  - the headline (without → with);
  - the full tables, with every failure;
  - the method: clean profile, blind grader, frozen case commit shas, model, Claude Code version, date;
  - cost and re-runs;
  - limits: tests are not executed, hooks only if Task 1 showed they fire, our own cases in A, real-bug sources in C;
  - how to re-run;
  - the one-line install.
- [ ] **Step 4:** Link the page from `README.md` and `README.es.md` (one line under Quick start). Commit.

### Task 8: Post draft and PR

- [ ] **Step 1:** Write a short Spanish post draft from the real numbers in `docs/benchmark/post-draft.es.md`. It has the headline numbers, one failure stated honestly, the link and the install line. Review it with the user in a Claude Doc (skill `revisar-en-doc`).
- [ ] **Step 2:** Run `npm test`, push `feat/public-benchmark` and open a PR. Merge after the four checks pass. No version bump: no skill or hook changes.
