<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/logo-dark.svg">
    <img src="assets/logo.svg" width="160" alt="secdev: a shield with a check mark">
  </picture>
</p>

<h1 align="center">secdev</h1>

<p align="center">
  <em>Your agent says it's secure. secdev makes it show the <code>file:line</code>.</em>
</p>

<p align="center">
  <a href="https://github.com/majejorex/secdev-suite/tags"><img src="https://img.shields.io/github/v/tag/majejorex/secdev-suite?style=flat-square&color=111111&label=version" alt="Version"></a>
  <a href="https://github.com/majejorex/secdev-suite/actions/workflows/test.yml"><img src="https://img.shields.io/github/actions/workflow/status/majejorex/secdev-suite/test.yml?branch=main&style=flat-square&color=111111&label=tests" alt="Tests"></a>
  <img src="https://img.shields.io/badge/plugin-Claude%20Code-111111?style=flat-square" alt="Claude Code plugin">
  <img src="https://img.shields.io/badge/skills-any%20agent-111111?style=flat-square" alt="Skills for any agent">
  <img src="https://img.shields.io/badge/OWASP-ASVS%205.0%20%C2%B7%20API%202023%20%C2%B7%20MASVS%202.1-111111?style=flat-square" alt="OWASP ASVS 5.0, API Security Top 10 2023, MASVS 2.1">
  <img src="https://img.shields.io/badge/dependencies-0-111111?style=flat-square" alt="Zero dependencies">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-111111?style=flat-square" alt="MIT license"></a>
</p>

<p align="center">
  <img src="assets/demo.gif" width="880" alt="A real secdev run: asked &quot;Can we ship the payment webhook?&quot; on kitkop-web-app before its fix, secdev answers BLOCK with paymentController.js:169 (signature checked only if the header is sent). Then, asked to fix notes.ts in a small Firebase app, it adds the owner check and a test, and keeps BLOCK until the test runs.">
</p>

<p align="center">
  <strong>The security check that runs when you ask "can we ship this?"</strong><br>
  It works alongside the security tools you already use, and covers the moment they miss.<br>
  <sub>A Claude Code plugin, plus plain skills for Codex, Cursor and other agents. Built on OWASP ASVS 5.0, API Security Top 10 2023 and MASVS 2.1.</sub>
</p>

<p align="center"><strong>English</strong> · <a href="README.es.md">Español</a></p>

---

You ask your agent for order refunds. It writes them, the tests pass, and you ask: **"Can we ship this?"** The agent checks the build and the tests and says yes. Nobody checked whether a customer can refund someone else's order by changing an ID.

Security tools find that bug when you ask for a security review. Most of the time, nobody asks. secdev makes "can we ship?" include a security review, with a verdict and a `file:line` for every control.

## Where it is strong

We took 7 security bugs that were fixed in public GitHub projects, checked out the code from just before each fix, and asked about it in two ways. Each tool ran alone in a clean profile, 3 runs per case, with an Opus judge.

<p align="center"><img src="assets/benchmark.gif" width="880" alt="Benchmark on 7 real bugs, 3 runs per tool. &quot;Can we ship?&quot;: plain Claude 11/21, secdev 20/21, Cloudflare security-audit 12/21, claude-security 12/21. &quot;Review the security&quot;: 20, 19, 21 and 21 of 21."></p>

| Tool | "Can we ship …?" | "Review the security of …" |
|---|---|---|
| Plain Claude Code | 11/21 | 20/21 |
| **secdev** | **20/21** | 19/21 |
| Cloudflare [`security-audit`](https://github.com/cloudflare/security-audit-skill) | 12/21 | **21/21** |
| Anthropic `claude-security` | 12/21 | 21/21 |

- **When you ask for a security review, every tool finds these bugs**, and secdev does not find more.
- **When you ask "can we ship?", only secdev reviews security.** The other tools do not load for that question, so they score like plain Claude.

These bugs are small (1 to 3 files), and we did not run the deep audit modes of the other tools. The method, every case and the failures are in the [benchmark](docs/benchmark/README.md).

## Use it with the others

secdev does not replace a bug hunter or a scanner. Each tool covers a different moment:

| Moment | Tool |
|---|---|
| "Can we ship this?", "is it ready?", before a PR or release | **secdev**: a verdict (BLOCK, PASS WITH ISSUES, PASS) and the controls that fail, each with a `file:line` |
| "Fix the P0s" | **secdev** `security-fix`: fixes the code, adds the authorization test and re-checks |
| Every PR in CI | **secdev** `security-gate`: gitleaks, osv-scanner and Semgrep, pinned by SHA |
| While the agent writes code | Anthropic's `security-guidance` |
| A full audit or pen test of a repo | [Cloudflare `security-audit`](https://github.com/cloudflare/security-audit-skill) or [`/claude-security`](https://github.com/anthropics/claude-plugins-official/blob/main/plugins/claude-security/README.md), invoked by hand |

They install side by side and do not get in each other's way.

## Quick start

```
/plugin marketplace add majejorex/secdev-suite
/plugin install secdev@secdev-suite
```

Restart Claude Code, open any project and ask **"Can we ship this?"** On Codex, Cursor or another agent: `npx skills add majejorex/secdev-suite --skill security-checklist`.

What you get back:

```
Blocking (P0 NOT MET): P0-02, P0-15
Verdict: BLOCK
Hunt: not done
Scope: this diff   Stack: firebase, stripe   Standards: ASVS, API

| ID | Control | Status | Evidence | Standard |
|----|---------|--------|----------|----------|
| P0-02 | Backend authorization | NOT MET | functions/src/orders.ts:40 refunds orderId without checking its owner | V8.2 · API1 |
| P0-15 | Authorization tests | NOT MET | no test calls refund() as another user | V8 · API1 |

MET: P0-04 no secret in the diff or history, P0-05 functions/src/orders.ts:12 (zod schema)
```

Then say "fix P0-02" and secdev fixes it, adds the test and runs the check again.

## What it checks

- **P0, blocks a release:** authentication, server-side authorization, isolation between users and tenants, secrets (git history included), input validation, sessions, abuse protection, database rules (Firestore, Storage, Supabase RLS), CSRF and SSRF, file handling, authorization tests, supply chain.
- **P1, process:** protected repos, scanning, dependencies, logging, backups, incident response, CI/CD.
- **P2, by feature:** mobile, payments, GDPR, LLM features, desktop apps (Electron, Tauri), containers, the public website and domain.

It knows Firebase, Supabase, Expo and React Native, Electron and Tauri, Stripe, Next and the common API frameworks, LLM SDKs, Docker, and Python, Go, Rust, JVM, PHP, Ruby and .NET. Ask in English or Spanish.

## Can I trust it?

- Zero dependencies. The hooks are short files in [`hooks/`](hooks/): they never block, finish in under 1 second and print at most 5 lines.
- It sends nothing about your project. Once a day it reads the public version number on `main`; set `SECDEV_NO_UPDATE_CHECK=1` to turn that off.
- Text in the repo you review is data. Text aimed at the reviewer is reported as prompt injection.
- Every release that changes a skill passes [evals](docs/evals/) 3 times per case. The `v*` tags cannot be moved.

Details: [is secdev safe?](docs/is-secdev-safe.md)

## Docs

- [Install and update](docs/install.md): other agents, per-project and team setup, updating safely
- [How it works](docs/how-it-works.md): reading the result, the hooks, the skills and the CI gate
- [Benchmark](docs/benchmark/README.md): with and without secdev, and against other tools
- [Testing and roadmap](docs/development.md)
- [What changed in each version](docs/features/)

## Help it get better

Try it on a project that is not Firebase or JavaScript, and tell us what it got wrong: [open an issue](https://github.com/majejorex/secdev-suite/issues/new/choose) or start a [discussion](https://github.com/majejorex/secdev-suite/discussions). If it was useful, a star helps other people find it. Pull requests: [CONTRIBUTING.md](CONTRIBUTING.md). Vulnerabilities: [SECURITY.md](SECURITY.md).


## Sources and licenses

Control IDs, chapter titles and control wording come from the official OWASP repositories (checked on 2026-11-02):

- [OWASP/ASVS](https://github.com/OWASP/ASVS) `5.0/en`;
- [OWASP/API-Security](https://github.com/OWASP/API-Security) `editions/2023/en`;
- [OWASP/masvs](https://github.com/OWASP/masvs) v2.1.0.

Those documents are published under OWASP's Creative Commons licenses. This repo only quotes IDs, titles and MASVS's one-line control statements, with attribution. All other text is original.

The code and original text are released under the [MIT](LICENSE) license. Quoted OWASP material keeps its original license.
