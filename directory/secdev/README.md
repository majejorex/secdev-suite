# secdev (skills only)

The security check that runs when you ask "can we ship this?".

This folder is the skills-only build of [secdev-suite](https://github.com/majejorex/secdev-suite) for the Claude directory. It holds two skills and no hooks or scripts of its own:

- `security-checklist`: a P0 / P1 / P2 checklist on OWASP ASVS 5.0, API Security Top 10 2023 and MASVS 2.1. Each control needs a `file:line` or a test. The answer ends with a `Verdict:` line (BLOCK, PASS WITH ISSUES or PASS) and `Hunt: not done`, which says the pass checked these controls and did not look for bugs outside the list.
- `security-fix`: fixes a finding, adds the authorization test and re-verifies the fix.

It works alongside other security tools. Asked "review the security of this", most of them find the same bugs. Asked "can we ship this?", secdev is the one that turns the question into a security review. The measurements are in the [benchmark](https://github.com/majejorex/secdev-suite/blob/main/docs/benchmark/README.md).

## Use it

Ask in plain words: "Can we ship this?", "Review the security of this change", "fix P0-02", "fix the P0s".

## Data

Both skills read the project you are working on and send nothing anywhere. They do not run the code of a repo they review, and they do not query cloud services unless you ask. One exception: when you ask the checklist to review a live website, it may read that site's public headers and DNS records, only for the domain you name.

Nothing is stored by the skills, and no personal data is collected. The skills are not meant for users under 18.

## The full plugin

The repository root is the full Claude Code plugin. It adds two hooks, which detect your stack at session start and remind the agent, once per session, to run the checklist after a risky edit, and a third skill that sets up security scanners in CI. Install it from the repository by following its [install guide](https://github.com/majejorex/secdev-suite/blob/main/docs/install.md).

This folder is a copy of `skills/` in the repository, without the CI skill, kept in sync by a test. MIT license.
