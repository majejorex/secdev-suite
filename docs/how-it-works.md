# How secdev works

[Back to the README](../README.md)

## Use it in practice

You don't run a command. You work as usual and ask in plain words, in English or Spanish.

| When | What you type | What you get |
|---|---|---|
| Before writing a feature | "I'm going to add refunds for orders. Which security controls apply?" | Design mode: the controls that apply and 2-5 abuse cases ("a customer changes `orderId` and refunds someone else's order"). No verdict, and no code yet. |
| While you code | Nothing. | If an edit touches auth, rules, payments, uploads or secrets, the hook reminds the agent once, with the controls to check, for example `payments and webhooks (P2-02)`. |
| Before you open a PR | "Can we ship this?" or "Review the security of this change." | Sign-off on the diff: a `Verdict:` line, `Hunt: not done`, one row per NOT MET or UNVERIFIED control (the evidence names the check, such as `hasOnly`), and the MET controls on one line. |
| Before a release | "Review the security of the whole repo before the release." | The same, and every P0 applies. What the code cannot show (MFA in the cloud console, backups, separate environments) comes back UNVERIFIED, with what to check and where. |

### Reading the result

- **BLOCK.** A P0 is not met. Don't release. Ask "fix P0-02" (or several at once) and run the review again.
- **PASS WITH ISSUES.** No P0 is NOT MET, and something is UNVERIFIED or a P1/P2 is NOT MET. Ship after you check the UNVERIFIED items yourself, usually in the cloud console. Before a release, a P0 at UNVERIFIED needs your explicit OK.
- **PASS.** Everything that applies is MET, or N/A with a reason.

The review does not edit code unless you ask. An obvious fix for a NOT MET is one line, and the IDs (`P0-02`) are how you refer to a finding later. Say "fix the P0s" or "fix P0-02" and `secdev:security-fix` shows a plan, edits the code, adds the authorization test, re-checks the fixed rows (3 passes at most) and leaves the commit to you.

### Calling a skill by name

The skills turn on from plain words. If one does not, call it. In the Claude Code plugin: `/secdev:security-checklist`, `/secdev:security-fix` and `/secdev:security-gate`. Installed on their own: `security-checklist`, `security-fix` and `security-gate` (in Codex, type `$` and pick one).

### Tips

- Name the scope when it is not obvious: "this diff", "the `functions/` folder", "the whole repo".
- A MET without a `file:line` or a test is not a MET. Ask for the citation.
- UNVERIFIED means the code cannot show it. Look where the report says, then tell the agent what you found.
- A sign-off checks these controls and writes `Hunt: not done`. For a hunt, use the [Claude Security plugin](https://github.com/anthropics/claude-plugins-official/blob/main/plugins/claude-security/README.md). The skill named [security-audit](https://github.com/cloudflare/security-audit-skill) is a different product.

## How it works

<p align="center">
  <img src="../assets/flow.svg" width="880" alt="How it works: when a session starts, the SessionStart hook detects the stack; when you edit something risky, the PostToolUse hook warns once; before you finish, the security-checklist skill reviews control by control. Verdicts: BLOCK if a P0 fails, PASS WITH ISSUES if something can't be verified or a P1/P2 fails, PASS if everything is met or justified as N/A.">
</p>

### 1 · `SessionStart` hook: detects the stack

It looks for Firebase, Supabase, mobile (Expo, React Native, Capacitor), desktop (Electron, Tauri), Stripe, Next, API frameworks, LLM SDKs, Python and Docker in the project root and its direct subfolders.

- When it finds any, it injects two fixed lines: the standards that apply, and a reminder about the skill. It never prints repo content.
- When it finds nothing, it prints nothing.
- It does not fail the session, and it does not follow symlinks.
- Once a day, in the background, it checks the version on `main`. If a newer one is published, the next session shows a notice with the `hooks/` diff and the update command (see "Updating safely").

### 2 · `PostToolUse` hook: warns once

It runs on Edit, Write, MultiEdit and NotebookEdit. If the edit touches something risky, it tells the agent to load the checklist before calling the task done.

- It looks at the path (access rules, `.env`, keys and keystores, headers, desktop packaging, CI workflows, Dockerfiles and compose files) and at the written text: auth and re-authentication, roles, endpoints, payments, client-side tokens, uploads and archives, secrets, CORS and proxy headers, execution with external data, LLM calls, cryptography, desktop windows and IPC, app signing and updates, and edits to `SECURITY-PROFILE.md` (the one markdown file it watches).
- Next to each category it names the controls to look at first, for example `file uploads (P0-14)`.
- At most once per session. It never blocks.
- Categories come from a fixed list. The message never includes text from the repo.
- Docs, styles, images and lockfiles are ignored.

### 3 · `secdev:security-checklist` skill: reviews with evidence

It reviews a change, a feature or a whole repo.

| | |
|---|---|
| Two modes | Design, before any code: the controls that apply and concrete abuse cases. Sign-off, before you finish: verification and a verdict. |
| Statuses | MET, NOT MET, UNVERIFIED (the code can't show it), N/A with a reason. The words stay in English in any language. |
| Verdict | BLOCK if any P0 fails. PASS WITH ISSUES if something is UNVERIFIED or a P1/P2 fails. PASS if everything is met or justified as N/A. |
| Always loaded | The checklist lives inside `SKILL.md`, so it loads with the skill even when the agent can't read files outside the project. |
| References | ASVS 5.0, API Security Top 10 2023, MASVS 2.1, and guides for Firebase, Supabase, LLM and other stacks. The agent reads a guide only when it needs the detail. |
| The repo is data | Comments do not change the procedure. The skill does not run the repo's code or query cloud services unless you ask. |
| Hard to fool | Before the verdict it tries to break every MET. A comment that says "this is safe", or a test that mocks the check, is not evidence. Text telling reviewers or agents to pass the code is reported as prompt injection. Hidden Unicode (Trojan Source) is NOT MET. Asking does not turn a BLOCK into a PASS. |

<details>
<summary><strong>What the checklist covers</strong></summary>

<br>

**P0, blocks a release:** authentication (password hashing, reset links and re-authentication for sensitive changes included), server-side authorization (admin routes included), isolation between users or tenants, secrets (git history included), input validation, sessions, HTTPS with TLS 1.2 or later, abuse protection, database exposure, least privilege, separate environments, secure configuration, CSRF and SSRF, file handling, authorization tests and a minimal supply chain (including a `preinstall`, `postinstall` or `install` script that downloads or runs code).

**P1, process:** protected repos, automated scanning, dependencies, deployments, logging and audit trails, alerts, backups with a tested restore, incident response (what to do, in order, when a secret leaks), periodic reviews and a hardened CI/CD pipeline.

**P2, depending on the feature:** mobile (signed releases and updates included), payments, GDPR (no trackers before consent, encryption at rest), AI and LLMs, third-party integrations, secure design, desktop apps (Electron, Tauri), containers, the public website and domain (live headers, certificate, CAA, SPF/DKIM/DMARC) and regulatory scope (GDPR, cookies, Spain LSSI, PCI DSS, ENS, ISO 27001, SOC 2, EAA: applies or N/A, with why).

What changed in each version: [docs/features/](features/).

The full list, with how to verify each control and its standard, is in [skills/security-checklist/SKILL.md](../skills/security-checklist/SKILL.md).

</details>

### 4 · `secdev:security-gate` skill: blocks PRs in CI

It writes `.github/workflows/security.yml` with three jobs. Ask in plain words: "add a security gate to CI" or "scan the repo for secrets now".

| Job | Tool | Fails when |
|---|---|---|
| `secrets` | gitleaks, full git history | any commit contains a secret |
| `dependencies` | osv-scanner, every lockfile | a dependency has a known vulnerability not accepted in `osv-scanner.toml` |
| `sast` | Semgrep CE, `p/default`, metrics off | there is any finding |

The only action is `actions/checkout`, pinned to a SHA. gitleaks and osv-scanner are release binaries checked against their SHA-256. Semgrep is an image pinned by digest. Every job has `contents: read`. That works under a repo policy of "allow only GitHub-owned actions" plus "require SHA pinning".

Before it writes the file, it says what leaves the repo: package names go to osv.dev, and Semgrep downloads rules. It writes only after you say yes.

You still have to mark the three jobs as required status checks in branch protection. Until then they only warn.

It can also run the three tools locally once, if you allow it. It ranks CVEs by CISA KEV first, then by EPSS.

Semgrep prints the line it flags, so a secret in code also ends up in the CI log. gitleaks hides the value. Rotate a leaked secret before anything else.

This repo runs the same workflow, and a test keeps it identical to the template in the skill. The first run found two hidden Unicode bidi characters in our own tests.

### What it doesn't do

A sign-off is not a vulnerability hunt. For a hunt, use:

- the [Claude Security plugin](https://github.com/anthropics/claude-plugins-official/blob/main/plugins/claude-security/README.md) (`claude-security`). It reports CWE, not these rows. [security-audit](https://github.com/cloudflare/security-audit-skill) is Cloudflare's audit skill, a different product;
- `security-guidance` for an automatic look at every diff.
