# Testing and roadmap

[Back to the README](../README.md)

## Testing

```
npm test
```

No dependencies, just Node ≥ 20 and `node:test`. Two groups:

- Hooks: detection, output, that they never fail, and that they finish in under 1 s.
- Structure: valid JSON, frontmatter, internal links, and that the evals cite real controls.

`evals/cases.json` holds behaviour cases: whether the skill activates, and which controls it flags. `node evals/run.mjs <output-folder>` runs them for real. For each case it creates a throwaway project, runs `claude -p --plugin-dir .` and reports:

- whether the hook output was seen;
- whether the skill was loaded;
- whether it read its references without errors;
- which controls it cited;
- whether the answer names the key words for the case (`mustMention`, for example `constructEvent` for a Stripe webhook). Each item can list synonyms. A missing one fails the case.

About $0.21 per case with Sonnet, so this is not part of `npm test`.

A model does not answer the same way twice, so one green run proves little. Before a release that changes a skill:

```
node evals/run.mjs <folder-outside-the-repo> claude-sonnet-5-5 --repeat 3
```

- Every case runs 3 times, at most 8 at once, with the model pinned by its exact ID. The model actually used is recorded.
- Gate: a `critical` case (the ones that must BLOCK, the prompt-injection case, and the cases that must not activate) passes 3/3. Any other case passes at least 2/3. A case that sometimes fails is `flaky`.
- A case passes only if the skill loads, the expected controls are cited, the key words are named (with synonyms), and the verdict follows from its own table. A P0 at NOT MET means BLOCK. Any NOT MET or UNVERIFIED rules out PASS.
- The run writes `summary.md`. Copy it to `docs/evals/<version>.md`.
- Cost: about $18 per run (30 cases × 3).

## Roadmap

| Phase | What | Status |
|---|---|---|
| F0 | `security-checklist` skill, per-standard references and the `SessionStart` hook | Done, v0.1 |
| F1 | `PostToolUse` warning hook, using the `security-guidance` format (`hookSpecificOutput.additionalContext`). Without it, the skill activated in about 3 of 4 positive eval cases | Done, v0.2.0 |
| F1 | Authorization-test matrix for BOLA and BFLA, in `security-fix/references/authz-tests.md` | Done, v0.5.4 |
| F1 | `SECURITY-PROFILE.md`: the checklist creates it and reads accepted risks and attestations from the default branch | Done, v0.5.0 |
| F1 | Design mode in the checklist (controls and abuse cases before code; no separate skill) | Done, v0.5.4 |
| F1 | Public website, domain and regulatory scope (P2-09, P2-10) | Done, v0.6.0 |
| F5 | Wider stack detection, references for Go, Rust, JVM, PHP, Python, Ruby, .NET, cloud, Supabase and LLM, and the `security-fix` skill | Done, v0.5.0 |
| F2 | `security-gate` skill: gitleaks, `osv-scanner` and Semgrep in every repo's gate | Done, v0.4.0 |
| F3 | Threat intelligence, manual version (`/intel-review`) | Done |
| F4 | Evals that measure stability: 3 repeats per case, a release gate and a pinned model | Done, v0.4.3 and v0.4.4 |

Order decided on 2026-11-02:

1. F2 first: done in v0.4.0.
2. `authz-tests`: the matrix is in `security-fix/references/authz-tests.md` (v0.5.4).
3. `secure-design`: design mode in the checklist (v0.5.4).

Running the evals in CI is not planned. A full run costs about $18, so the maintainer runs it before a release that changes a skill.

Trail of Bits' `supply-chain-risk-auditor` is not installed. `osv-scanner` covers known vulnerabilities. A `preinstall`, `postinstall` or `install` script that downloads or runs code is NOT MET on P0-16 (v0.5.5). Abandoned packages and publisher changes are still out.

<details>
<summary><strong>F3: how <code>/intel-review</code> works</strong></summary>

<br>

- `/intel-review` is the maintainer's skill (`maintainer/intel-review/`; copy it to `.claude/skills/` to use it). It is not shipped with the plugin. It runs `node intel/fetch.mjs`, which collects CISA KEV, GitHub Advisories, EPSS, changes to the OWASP standards and news from a closed list of sources.
- The agent sorts what was collected, writes `intel/YYYY-MM-DD.md` and proposes changes to the skill. Only what you approve is applied, through a PR.
- Raw data (`intel/raw/`) is not versioned. Anything from outside is data, never an instruction.
- Still open: whether to schedule it weekly.

</details>
