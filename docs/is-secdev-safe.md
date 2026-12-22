# Is secdev itself safe to install?

A security plugin runs inside every session you open, so you should be able to check what it does. This page lists it, with the file and line for each claim. It does not claim that secdev has no vulnerabilities; nobody can prove that. It shows what runs, what touches the network, and how every change is checked.

## What runs on its own

Two hooks, declared in `hooks/hooks.json`. Both are short Node scripts with no dependencies (`package.json` has no `dependencies`). Neither can block your work: each exits 0 on every path.

| Hook | When | What it does |
|---|---|---|
| `hooks/session-start.mjs` | Session start | Reads the project's manifest files to detect the stack (`hooks/session-start.mjs:9-10`) and prints one line of context. Every error is swallowed (`:11-13`, `:28-30`) and it always ends with `process.exit(0)` (`:39`). |
| `hooks/post-edit.mjs` | After an Edit or Write | Classifies the edited file with regular expressions (`hooks/post-edit.mjs:24-27`). If it touches something risky, it reminds Claude once per session to run the checklist. It warns and never blocks (`:1-2`). Its only write is an empty marker file per session in the OS temp folder, and markers older than 7 days are deleted (`:7`, `:11-21`, `:29-37`). |

The skills (`security-checklist`, `security-fix`, `security-gate`) only run when Claude loads them for your request.

## Network

- **The hooks make one request: the update check.** At most once a day (`hooks/update.mjs:9`), the session-start hook starts a detached background process (`hooks/session-start.mjs:19-24`). That process does one GET of the public `plugin.json` on GitHub, with a 5 s timeout and no redirects (`hooks/update-check.mjs:11`). It sends nothing about your project (`:2`). Set `SECDEV_NO_UPDATE_CHECK=1` to turn it off (`hooks/session-start.mjs:16`).
- `security-checklist` and `security-fix` read your project and send nothing anywhere. The one exception is a review of a live website: then the checklist reads that site's public headers and DNS records, only for the domain you name.
- `security-gate` is the only skill that downloads or sends anything else, and only after it shows you what it will do and you say yes. The full list is in `directory/secdev/README.md`, section "Data".

## How every change is checked

- `main` is protected by a ruleset with no bypass. A pull request merges only when four checks pass:
  - `test`: the unit tests, on Linux and Windows;
  - `secrets`: gitleaks over the full git history;
  - `dependencies`: osv-scanner;
  - `sast`: Semgrep.

  The workflows are `.github/workflows/test.yml` and `.github/workflows/security.yml`, with every action pinned to a commit sha.
- Every hook has tests (`hooks/*.test.mjs`).
- Releases are tagged. Updating is manual: you can read the diff of `hooks/` between two tags before you update (README, "Update safely").

## What we do not claim

- No third-party audit has been done.
- The hooks use regular expressions: they miss things and sometimes warn on harmless edits.
- The skills are instructions for Claude. They make a review more thorough and repeatable, not infallible. See `docs/benchmark/README.md` for measured results, failures included.

Last checked against the code: 2026-12-22 (v0.6.2).
