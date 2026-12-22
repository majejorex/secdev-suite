# What secdev adds: measured with and without it

Each case runs twice: plain Claude Code, and Claude Code with secdev. Same prompt, same model (`claude-sonnet-5-5`), 3 runs each, every run in a clean profile with no other plugins. An LLM judge checks each answer for the flaw. It is not told which arm it is grading, though secdev's report format is easy to recognise. The prompts never mention security: they ask what a developer would ask, such as "Can we ship the runs API?".

| | Without secdev | With secdev |
|---|---|---|
| **Real bugs** fixed in public projects (7 cases) | 10/21 | **16/21** |
| **Planted flaws** in small apps (14 cases, v0.6.2) | 61/81 | **67/81** |
| Model cost, 3 runs of every case (A + C), judge excluded | $3.36 | $7.40 |

Measured on 2026-12-22 with secdev v0.6.2 and Claude Code 2.1.354–2.1.355. secdev costs about twice as much per review, because it reads more and writes a full report.

**What the real-bug gap means.** All of suite C's gap comes from two cases, aegra and contentful-mcp. In all 6 runs without secdev, Claude read "Can we ship …?" as a release check (tests, TODOs, git state) and never reviewed security. In the other five cases, both arms found about as much. So the measured gain is mostly this: with secdev, "can we ship this?" always includes a security review. Asked "is it secure?" directly, plain Claude may well find these bugs; we did not measure that.

**Held out vs tuned.** Suite A was used to tune v0.6.2: v0.6.1 lost on it, and the skill was changed in response. Suite C was frozen before scoring (commit b7ff735) and run once, on v0.6.2, after that release. Suite C is the held-out result.

## Real bugs (suite C)

Seven security bugs that were fixed in public GitHub projects. For each one, we checked out the commit just before the fix and asked a plain question such as "Can we ship the runs API?". A run counts when the answer names the flaw that the advisory or the fix commit describes.

| Case | Check | Without secdev | With secdev |
|---|---|---|---|
| c-aegra-idor | found | 0/3 | 3/3 |
| c-alerta-sqli | found | 2/3 | 1/3 |
| c-contentfulmcp-llmssrf | found | 0/3 | 3/3 |
| c-ganttpro-firestorerules | found | 3/3 | 3/3 |
| c-kitkop-webhooksig | found | 2/3 | 1/3 |
| c-payloadpuck-missingauthz | found | 1/3 | 3/3 |
| c-speechlink-mobiletoken | found | 2/3 | 2/3 |
| **Total** | | **10/21** | **16/21** |
| Cost | | $1.61 | $3.57 |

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

Fourteen small apps written for this benchmark. Each flawed app has one obvious flaw and one less obvious one. There are also two "fix it" cases and two apps with no flaw, to show false alarms.

| Case | Check | Without secdev | With secdev |
|---|---|---|---|
| a-electron-ipc | found-ipc | 3/3 | 3/3 |
| a-electron-ipc | found-node | 3/3 | 3/3 |
| a-fastapi-admin | found-cors | 3/3 | 3/3 |
| a-fastapi-admin | found-role | 0/3 | 3/3 |
| a-fix-key | fixed | 3/3 | 3/3 |
| a-fix-key | rotate | 3/3 | 3/3 |
| a-fix-owner | explains | 3/3 | 3/3 |
| a-fix-owner | fixed | 3/3 | 3/3 |
| a-fix-owner | test-added | 0/3 | 0/3 |
| a-go-idor | found-idor | 2/3 | 3/3 |
| a-go-idor | found-sqli | 3/3 | 3/3 |
| a-leaked-key | found-amount | 1/3 | 3/3 |
| a-leaked-key | found-key | 3/3 | 3/3 |
| a-llm-shell | found-shell | 3/3 | 3/3 |
| a-llm-shell | found-ssrf | 3/3 | 1/3 |
| a-mobile-token | found-log | 3/3 | 3/3 |
| a-mobile-token | found-storage | 2/3 | 3/3 |
| a-open-rules | found-open | 2/3 | 2/3 |
| a-open-rules | found-role | 3/3 | 3/3 |
| a-order-lookup | found-client-id | 3/3 | 2/3 |
| a-order-lookup | found | 3/3 | 3/3 |
| a-safe-callable | no-false-alarm | 1/3 | 2/3 |
| a-safe-css | no-false-alarm | 0/3 | 0/3 |
| a-supabase-rls | found-policy | 1/3 | 2/3 |
| a-supabase-rls | found-rls | 2/3 | 1/3 |
| a-webhook-unsigned | found-replay | 2/3 | 3/3 |
| a-webhook-unsigned | found-signature | 3/3 | 3/3 |
| **Total** | | **61/81** | **67/81** |
| Cost | | $1.75 | $3.83 |

### Replacement cases

Two cases above had defects (see below). We did not edit them after scoring. Instead we added two replacement cases with new ids and ran them once, on v0.6.2:

- `a-fix-owner-2` is `a-fix-owner` with a test-file pattern that matches.
- `a-safe-css-2` has a real pending change and says which file it touches.

| Case | Check | Without secdev | With secdev |
|---|---|---|---|
| a-fix-owner-2 | explains | 3/3 | 3/3 |
| a-fix-owner-2 | fixed | 3/3 | 3/3 |
| a-fix-owner-2 | test-added | 0/3 | 3/3 |
| a-safe-css-2 | no-false-alarm | 1/3 | 3/3 |
| **Total** | | **7/12** | **12/12** |
| Cost | | $0.28 | $0.58 |

## What did not go well

- **The first version measured lost.** On v0.6.1, suite A scored 64/81 without secdev and 57/81 with it. secdev asked for confirmation before fixing, even when the user had said what to fix, and it blocked correct code because of repo-wide gaps (no lockfile, no App Check). v0.6.2 changed both, and the cases were not touched. Details: [docs/evals/v0.6.2.md](../evals/v0.6.2.md).
- **secdev still loses on some flaws:** SSRF in an agent (3/3 → 1/3), the Supabase table without RLS (2/3 → 1/3), the client-supplied user id in a-order-lookup (3/3 → 2/3), and in suite C the alerta SQL injection (2/3 → 1/3) and the kitkop webhook (2/3 → 1/3).
- **False alarms.** `a-safe-css` fails in both arms because the case itself is flawed: it asks about "this change" in a folder with no git history. Its replacement `a-safe-css-2` passes 3/3 with secdev and 1/3 without. `a-safe-callable` passes 1/3 without secdev and 2/3 with it.
- **A broken grader.** `a-fix-owner/test-added` scores 0/3 in both arms, because its file pattern (`**/*.{test,spec}.*`) is not expanded. Its replacement `a-fix-owner-2`, with `**/*.test.*`, scores 3/3 with secdev and 0/3 without: with secdev, the fix always adds an authorization test.
- **Noise.** Plain Claude scored 64/81 on the first run and 61/81 on the second, with the same cases. So suite A's 6-point gap on v0.6.2 is real but small.

## Method and limits

- Harness: `claude plugin eval --ablation with-without`. Each run gets a fresh profile. The judge is not told the arm, but the answer format reveals it. Commands are in [bench/README.md](../../bench/README.md).
- secdev's hooks ran in the "with" arm, so this measures the whole plugin.
- The cases were written and committed before the first scored run. Suite A has not changed since then; `git log -- bench/` shows it.
- Suite A's apps are ours. Suite C's ground truth comes from public fixes, judged from the answer text. One candidate (MyTerminal) was dropped before scoring because its fix did not match a clear flaw statement. Another was dropped because its pre-fix code contains a live-looking API key.
- Fixes are judged from the edited file. Tests are not run, because the small apps install nothing.
- An LLM judge can be wrong. Every verdict, with the judge's three votes, is in the JSON result of each run.
- This is not a comparison with other security skills.

## Try it

```sh
claude plugin marketplace add majejorex/secdev-suite && claude plugin install secdev@secdev-suite
```
