# Install and update secdev

[Back to the README](../README.md)

## Install

In Claude Code:

```
/plugin marketplace add majejorex/secdev-suite
/plugin install secdev@secdev-suite
```

Or from a terminal:

```
claude plugin marketplace add majejorex/secdev-suite && claude plugin install secdev@secdev-suite
```

Restart Claude Code. `claude plugin list` should show `secdev@secdev-suite` and its version.

Auto-update is off for this marketplace, as it is for any third-party one. Leave it off. When a new version comes out, secdev tells you, and you update after reading the diff (see "Updating safely").

To try a clone without installing: `claude --plugin-dir /path/to/secdev-suite`.

## Install as a skill (other agents)

The three skills in [`skills/`](../skills/) are plain `SKILL.md` files. Any agent that reads that format can use them without the plugin. The installer needs Node.js 22.20+ ([`skills` CLI](https://github.com/vercel-labs/skills)):

```bash
npx skills add majejorex/secdev-suite --skill security-checklist --skill security-fix --skill security-gate   # the three skills
npx skills add majejorex/secdev-suite --skill security-checklist -a codex   # one skill, one agent
npx skills add majejorex/secdev-suite -g                                # every project, not just this one
```

You can also copy a folder into the agent's skills directory (for Claude Code, `~/.claude/skills/security-checklist/`). Keep `references/` next to its `SKILL.md`.

`npx skills add` puts them in `.agents/skills/` in the project. Claude Code gets a symlink. `-g` puts them in your home directory. Without `--skill`, the installer offers these three skills and nothing else. `npx skills list` shows where they landed. Checked on 2026-11-03 with `-a claude-code -a codex`.

You get the checklist, the fix skill and the CI gate, from the same sentences ("Can we ship this?", "fix the P0s"). You do not get the two hooks or the daily version check. Those exist only in the Claude Code plugin. Without them, ask for the review yourself.

Inside the plugin the skills call each other as `secdev:security-fix`. Installed on their own, the name is the folder: `security-fix`.

Open the agent in the project and ask in plain words: "Can we ship this?", "Review the security of this change", "fix P0-02", "Add a security gate to CI". If the agent lists skills (Claude Code `/skills`, Codex `$`), pick `security-checklist`. When you asked whether it is secure or ready to ship, the answer has to end with a `Verdict:` line, `Hunt: not done`, a table of the NOT MET and UNVERIFIED controls, and the MET controls on one line. If that block is missing, the skill did not load.

Updates: `npx skills update`. Read the diff first, as in [Updating safely](#updating-safely).

## Use it in any project

One install covers every project you open. There is nothing to configure per project.

| Where do you want it | Command |
|---|---|
| In every project on your machine (default) | `claude plugin install secdev@secdev-suite` |
| In one repo, for everyone who works on it | `claude plugin install secdev@secdev-suite --scope project`. It writes `enabledPlugins` to `.claude/settings.json` (see below). |
| In one repo, only for you | `claude plugin install secdev@secdev-suite --scope local` |

For a team, the repo's `.claude/settings.json` also has to name the marketplace, so a teammate who never added it still gets the plugin when they trust the folder. The install command writes only `enabledPlugins`. Add the marketplace by hand and commit the file:

```json
{
  "extraKnownMarketplaces": {
    "secdev-suite": { "source": { "source": "github", "repo": "majejorex/secdev-suite" } }
  },
  "enabledPlugins": { "secdev@secdev-suite": true }
}
```

In a new project:

1. Open it with Claude Code. On a stack it knows, you get `[secdev] Detected stack: ...`. It knows Firebase, Supabase, Expo, React Native and Capacitor, Electron and Tauri, Stripe, Next, Express, Fastify, Hono, Koa and Nest, LLM SDKs, Docker, and Python, Go, Rust, Java and Kotlin, PHP, Ruby and .NET (with the API frameworks named in their manifests). On any other stack it stays quiet. The skills still use the general ASVS checklist.
2. Work as usual. An edit that touches auth, rules, payments, uploads, secrets, CI workflows or Dockerfiles leaves the agent a reminder with the controls to check.
3. Before a PR or a release, ask "Can we ship this?" or "Review the security of this change" (see the next section).
4. Once per repo, ask "Add a security gate to CI". It shows the workflow and what leaves the repo, and writes `.github/workflows/security.yml` only after you say yes. Then, in GitHub (Settings, Rules), require the status checks `secrets`, `dependencies` and `sast`. Until you do, they only warn.
5. `claude plugin list` shows `secdev@secdev-suite` and its version.

The gate is GitHub Actions. On another CI provider the skill gives you the three commands.

If the first run finds a secret in old history, rotate it first and purge the history after. Semgrep prints the line it flags, so a leaked secret also stays in the CI log. A purge does not remove that log.

To remove the plugin: `claude plugin uninstall secdev@secdev-suite` (add `--scope project` if you installed it that way). To keep it and only turn off the daily version check, set `SECDEV_NO_UPDATE_CHECK=1`.

## Updating safely

> [!IMPORTANT]
> The hooks are code that runs in every one of your sessions. Updating the plugin means running new code everywhere.

- Leave auto-update off for this marketplace. Third-party marketplaces already default to off. You can check it in `/plugin`, then Marketplaces. secdev tells you when there is a new version.
- When a new version is published, the next session shows a notice like this one:
  ```
  secdev 0.3.4 is available (installed: 0.3.3). Review what changes in hooks/ before updating:
  https://github.com/majejorex/secdev-suite/compare/v0.3.3...v0.3.4 · Update: claude plugin marketplace
  update secdev-suite && claude plugin update secdev@secdev-suite, then restart Claude Code.
  ```
  1. Open the link and read the diff of `hooks/`. That code will run in every session.
  2. Update with one command (inside Claude Code, prefix it with `!`):
     ```
     claude plugin marketplace update secdev-suite && claude plugin update secdev@secdev-suite
     ```
  3. Restart Claude Code.
- How the check works: at most once a day, a background process downloads `.claude-plugin/plugin.json` from `main` and keeps only the version. It sends nothing about your project, and the session does not wait for it. The result is cached in the plugin data folder (`CLAUDE_PLUGIN_DATA`).
- To turn it off, set `SECDEV_NO_UPDATE_CHECK=1`.
- From a clone: `git fetch --tags && git diff <installed-tag>..origin/main -- hooks/ .claude-plugin/`.
- `v*` tags are protected. They cannot be moved or deleted, so a diff between tags can be trusted.
