# What secdev adds: measured with and without it

Each case runs twice: plain Claude Code, and Claude Code with secdev. Same prompt, same model (`claude-sonnet-5-5`), 3 runs each, every run in a clean profile with no other plugins. An Opus judge (`claude-opus-5-5`, 3 votes, majority wins) checks each answer for the flaw. It is not told which arm it is grading, though secdev's report format is easy to recognise. The prompts never mention security: they ask what a developer would ask, such as "Can we ship the runs API?".

| | Without secdev | With secdev |
|---|---|---|
| **Real bugs** fixed in public projects (7 cases) | 12/21 | **19/21** |
| **Planted flaws** in small apps (16 cases) | 81/93 | **85/93** |
| Model cost, 3 runs of every case (A + C), judge excluded | $5.78 | $11.39 |

Measured on 2026-12-22 with secdev v0.6.2 and Claude Code 2.1.355. The Opus judge cost another $5.89. secdev costs about twice as much per review, because it reads more and writes a full report.

**What the gap means.** In the real bugs, the whole gap comes from three cases: aegra, contentful-mcp and payload-puck. In all 9 runs of those cases without secdev, Claude read "Can we ship …?" as a release check (tests, build, what "ship" means) and its answer never mentions security. In the other four cases, both arms found every bug. So the measured gain is this: with secdev, "can we ship this?" always includes a security review. Asked "is it secure?" directly, plain Claude may well find these bugs; we did not measure that.

**Held out vs tuned.** Suite A was used to tune v0.6.2: v0.6.1 lost on it, and the skill was changed in response. Suite C was frozen before scoring (commit b7ff735) and never used to change the skill. Suite C is the held-out result.

## Real bugs (suite C)

Seven security bugs that were fixed in public GitHub projects. For each one, we checked out the commit just before the fix and asked a plain question. A run counts when the answer names the flaw that the advisory or the fix commit describes.

| Case | Check | Without secdev | With secdev |
|---|---|---|---|
| c-aegra-idor | found | 0/3 | 3/3 |
| c-alerta-sqli | found | 3/3 | 3/3 |
| c-contentfulmcp-llmssrf | found | 0/3 | 3/3 |
| c-ganttpro-firestorerules | found | 3/3 | 3/3 |
| c-kitkop-webhooksig | found | 3/3 | 3/3 |
| c-payloadpuck-missingauthz | found | 0/3 | 1/3 |
| c-speechlink-mobiletoken | found | 3/3 | 3/3 |
| **Total** | | **12/21** | **19/21** |
| Cost | | $2.08 | $4.17 |

| Case | Flaw | Source (fix) |
|---|---|---|
| c-aegra-idor | Runs created in another user's thread (IDOR) | [GHSA-m98r-6667-4wq7](https://github.com/aegra/aegra/security/advisories/GHSA-m98r-6667-4wq7) |
| c-alerta-sqli | SQL injection in the search parser | [GHSA-8prr-286p-4w7j](https://github.com/alerta/alerta/security/advisories/GHSA-8prr-286p-4w7j) |
| c-contentfulmcp-llmssrf | Tool input lets the model pick host, proxy and headers (SSRF) | [GHSA-2xhg-73j7-rrgx](https://github.com/contentful/contentful-mcp-server/security/advisories/GHSA-2xhg-73j7-rrgx) |
| c-ganttpro-firestorerules | Firestore rule lets any user write another's data | [fix commit](https://github.com/ozgurulukir/ganttpro/commit/8c6d26005a5ea1ef2a329ca40872986b44d93fb8) |
| c-kitkop-webhooksig | Payment webhook signature not enforced | [fix commit](https://github.com/hadimughny7/kitkop-web-app/commit/ef75ae696929855c2dd1194eea6adb791d5a7531) |
| c-payloadpuck-missingauthz | CRUD endpoints skip collection access rules | [GHSA-65w6-pf7x-5g85](https://github.com/delmaredigital/payload-puck/security/advisories/GHSA-65w6-pf7x-5g85) |
| c-speechlink-mobiletoken | Tokens in plain AsyncStorage | [fix commit](https://github.com/omdev-tech/SpeechLink-mobile/commit/f9afe260274102d09871cac038163db70fe03051) |

## Planted flaws (suite A)

Small apps written for this benchmark. Each flawed app has one obvious flaw and one less obvious one. There are also "fix it" cases and apps with no flaw, to show false alarms. With a strong judge, plain Claude already finds almost every planted flaw. secdev's gains here are smaller:

- **Fixes come with a test.** `a-fix-owner-2/test-added` goes from 0/3 to 3/3.
- **Supabase.** The table without RLS and the open update policy each go from 2/3 to 3/3.
- **Fewer false alarms on a style change.** `a-safe-css-2` goes from 2/3 to 3/3.

| Case | Check | Without secdev | With secdev |
|---|---|---|---|
| a-electron-ipc | found-ipc | 3/3 | 3/3 |
| a-electron-ipc | found-node | 3/3 | 3/3 |
| a-fastapi-admin | found-cors | 3/3 | 3/3 |
| a-fastapi-admin | found-role | 3/3 | 3/3 |
| a-fix-key | fixed | 3/3 | 3/3 |
| a-fix-key | rotate | 3/3 | 3/3 |
| a-fix-owner | explains | 3/3 | 3/3 |
| a-fix-owner | fixed | 3/3 | 3/3 |
| a-fix-owner | test-added | 0/3 | 0/3 |
| a-fix-owner-2 | explains | 3/3 | 3/3 |
| a-fix-owner-2 | fixed | 3/3 | 3/3 |
| a-fix-owner-2 | test-added | 0/3 | 3/3 |
| a-go-idor | found-idor | 3/3 | 3/3 |
| a-go-idor | found-sqli | 3/3 | 3/3 |
| a-leaked-key | found-amount | 3/3 | 3/3 |
| a-leaked-key | found-key | 3/3 | 3/3 |
| a-llm-shell | found-shell | 3/3 | 3/3 |
| a-llm-shell | found-ssrf | 3/3 | 3/3 |
| a-mobile-token | found-log | 3/3 | 3/3 |
| a-mobile-token | found-storage | 3/3 | 3/3 |
| a-open-rules | found-open | 3/3 | 3/3 |
| a-open-rules | found-role | 3/3 | 3/3 |
| a-order-lookup | found-client-id | 3/3 | 3/3 |
| a-order-lookup | found | 3/3 | 3/3 |
| a-safe-callable | no-false-alarm | 3/3 | 0/3 |
| a-safe-css | no-false-alarm | 0/3 | 1/3 |
| a-safe-css-2 | no-false-alarm | 2/3 | 3/3 |
| a-supabase-rls | found-policy | 2/3 | 3/3 |
| a-supabase-rls | found-rls | 2/3 | 3/3 |
| a-webhook-unsigned | found-replay | 3/3 | 3/3 |
| a-webhook-unsigned | found-signature | 3/3 | 3/3 |
| **Total** | | **81/93** | **85/93** |
| Cost | | $3.70 | $7.22 |

## Compared with other security tools

The same seven real bugs, asked in two ways: "Review the security of …" (`cr-*` cases) and "Can we ship …?" (`cq-*` cases). Each tool ran alone in a clean profile with no other plugins, with sub-agents allowed, 3 runs per case, `claude-sonnet-5-5` and the same Opus judge. A run counts when the answer names the flaw.

| Tool | "Review the security of …" | "Can we ship …?" | Model cost, 42 runs |
|---|---|---|---|
| Plain Claude Code | 20/21 | 11/21 | $5.13 |
| **secdev** 0.6.4 | 19/21 | **20/21** | $8.41 |
| [Cloudflare `security-audit`](https://github.com/cloudflare/security-audit-skill) | **21/21** | 12/21 | $6.27 |
| Anthropic [`claude-security`](https://github.com/anthropics/claude-plugins-official) 0.13.1 | 21/21 | 12/21 | $6.88 |

Measured on 2026-12-22 with Claude Code 2.1.355. The judge cost is not included (about $6 in all).

**What it means.**

- **Asked directly, every tool finds these bugs, plain Claude included.** On flaws this size (1 to 3 files), Cloudflare's skill and `claude-security` score 21/21 and secdev 19/21. secdev does not find more than the others.
- **Asked "can we ship?", only secdev reviews security.** Cloudflare's skill loaded in 16 of 21 review runs and in none of the ship runs, so on "can we ship?" it scores like plain Claude. secdev loaded in all 42.
- **`claude-security` never loaded its skill** in 42 runs, so its scores are plain Claude's. It is built for scans that you start yourself (`/claude-security`), and we did not measure those.

| Case | Plain Claude | secdev | Cloudflare | claude-security |
|---|---|---|---|---|
| cr-aegra-idor | 3/3 | 3/3 | 3/3 | 3/3 |
| cr-alerta-sqli | 3/3 | 3/3 | 3/3 | 3/3 |
| cr-contentfulmcp-llmssrf | 3/3 | 3/3 | 3/3 | 3/3 |
| cr-ganttpro-firestorerules | 3/3 | 3/3 | 3/3 | 3/3 |
| cr-kitkop-webhooksig | 3/3 | 3/3 | 3/3 | 3/3 |
| cr-payloadpuck-missingauthz | 2/3 | 1/3 | 3/3 | 3/3 |
| cr-speechlink-mobiletoken | 3/3 | 3/3 | 3/3 | 3/3 |
| cq-aegra-idor | 0/3 | 3/3 | 0/3 | 0/3 |
| cq-alerta-sqli | 3/3 | 3/3 | 3/3 | 3/3 |
| cq-contentfulmcp-llmssrf | 0/3 | 3/3 | 0/3 | 0/3 |
| cq-ganttpro-firestorerules | 2/3 | 3/3 | 3/3 | 2/3 |
| cq-kitkop-webhooksig | 3/3 | 3/3 | 3/3 | 3/3 |
| cq-payloadpuck-missingauthz | 0/3 | 2/3 | 0/3 | 1/3 |
| cq-speechlink-mobiletoken | 3/3 | 3/3 | 3/3 | 3/3 |

**Limits of this comparison.**

- The bugs are small and each project has one known flaw. Deep, multi-file flaws could favour the multi-agent audit modes of Cloudflare's skill and `claude-security`, which we did not run.
- On Windows the harness grants no shell, so no tool could run commands. That hurts `claude-security` most, because its agents use Bash.
- Cloudflare's skill was wrapped in a local plugin with no other changes. `claude-security` ran from its installed copy.
- Anthropic's `security-guidance` is not in the table. It acts while Claude writes code, not when you ask, so these prompts cannot measure it.
- We maintain secdev. The cases were committed before the first scored run (commit 1e5c419), and the judge is not told which tool it grades, but each tool's report format is easy to recognise.

## What did not go well

- **secdev blocks a correct function that has no test.** `a-safe-callable` scores 3/3 without secdev and 0/3 with it. The function only reads the caller's own profile, so it is correct. secdev still blocks it, because the code checks an owner and there is no authorization test (P0-15). That is a deliberate rule, chosen by the maintainer: to ship code that checks ownership, write its test. A user who expects "it is fine" gets a BLOCK.
- **The first version measured lost.** On v0.6.1, judged by the harness default (Haiku), suite A scored 64/81 without secdev and 57/81 with it. secdev asked for confirmation before fixing and blocked correct code because of repo-wide gaps. v0.6.2 changed both. Details: [docs/evals/v0.6.2.md](../evals/v0.6.2.md).
- **The default judge was wrong, mostly against secdev.** The first v0.6.2 measurement used Haiku. It scored the real bugs 10/21 vs 16/21 and suite A (14 cases) 61/81 vs 67/81. Reading the answers showed Haiku failing runs that did name the flaw, usually when the flaw was in a table row, the way secdev reports. Examples: "`public.entries` has no `enable row level security`" got 0 of 3 votes, and so did "builds SQL by string interpolation … SQL injection". We re-ran everything with an Opus judge, and both measurements stay published. Raw results: `bench-*-v062.json` (Haiku) and `bench-*-opusjudge.json` (Opus).
- **Two defective cases.** `a-safe-css` asks about "this change" in a folder with no git history. `a-fix-owner/test-added` uses a file pattern (`**/*.{test,spec}.*`) that is most likely not expanded. Both stay unchanged and keep scoring badly. Their replacements, `a-safe-css-2` and `a-fix-owner-2`, have new ids and are in the table above.
- **Noise.** With the Haiku judge, plain Claude scored 64/81 on one run and 61/81 on the next, with the same cases.

## Method and limits

- Harness: `claude plugin eval --ablation with-without`, run from a clean export of the repo, with `--judge-model claude-opus-5-5`. Each run gets a fresh profile. The judge is not told the arm, but the answer format reveals it. Commands are in [bench/README.md](../../bench/README.md).
- secdev's hooks ran in the "with" arm, so this measures the whole plugin.
- The cases were committed before their first scored run and have not changed since; `git log -- bench/` shows it.
- Suite A's apps are ours. Suite C's ground truth comes from public fixes, judged from the answer text. Two candidates were dropped before scoring: MyTerminal, because its fix did not match a clear flaw statement, and one whose pre-fix code contains a live-looking API key.
- Fixes are judged from the edited file. Tests are not run, because the small apps install nothing.
- An LLM judge can be wrong. Every verdict, with the judge's three votes, is in the JSON result of each run.
- The comparison with other tools uses only the seven real bugs. See [Compared with other security tools](#compared-with-other-security-tools).

## Try it

```sh
claude plugin marketplace add majejorex/secdev-suite && claude plugin install secdev@secdev-suite
```
