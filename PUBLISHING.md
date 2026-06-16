# Positronick distribution — push map

Where the positronick **MCP server** + **Agent Skill** + **Claude-Code-format
plugin** go, in priority order. Researched against June 2026 state of each
ecosystem. Two artifacts feed every channel:

- **A — MCP server**: `positronick mcp serve` (stdio, 5 tools). Verified working
  (`positronick 0.1.1`, MCP protocol `2025-06-18`).
- **B — Skill**: `plugins/positronick/skills/positronick/SKILL.md` (agentskills.io).

This repo (Claude-Code-format plugin) wraps A+B. Other channels reuse the same
files from [`publishing/`](./publishing/).

---

## Tier 0 — Prerequisites (must land before the MCP-Registry chain)

| # | Action | Who | Notes |
|---|--------|-----|-------|
| 0.1 | Fix `Positronick/cli` README line 31 ("`mcp serve` coming in v0.1.0") — it shipped. | auto (CLI repo PR) | Don't advertise an unbuilt feature in registry metadata. |
| 0.2 | **Publish npm `positronick@0.1.0`** with a real version + `mcpName` field. | **CLI release** | npm is currently 404. Blocks 1.1. Entangled with the CLI's distribution rollout + pending `NPM_TOKEN`. Do via the CLI's own release process — not as a side effect of this plugin. |

`mcpName` patch for `packages/npm/positronick/package.json`:
```jsonc
"version": "0.1.0",                                 // currently "0.0.0-placeholder"
"mcpName": "io.github.positronick/positronick",     // MUST equal server.json "name"
```

---

## Tier 1 — Do now (you own these, no cross-org gate)

### 1.1 Claude Code marketplace (this repo) — **READY**
Self-hosted; no approval gate. Once this repo is pushed public:
```sh
claude plugin marketplace add Positronick/positronick-plugin
claude plugin install positronick@positronick
```
Release/version: bump `plugins/positronick/.claude-plugin/plugin.json` `version`
on every change (third-party marketplaces have auto-update OFF), then tag like
ship-kit: `claude plugin tag plugins/positronick --push`.

### 1.2 Positronick's own registry (`plugin` listing) — **READY**
Dogfood the registry, exactly like `ship-kit`. Add one JSON object to
`listings[]` in `src/content/profiles/<handle>.json` (private repo
`Positronick/positronick`, branch `main`, **pnpm**, tabs, `trailingComma:none`).
`installCmd` (runnable form):
```
claude plugin marketplace add Positronick/positronick-plugin && claude plugin install positronick@positronick
```
Link the bundled skill via `data.bundles: ["positronick"]` if the skill is also a
standalone listing. Validate DB-free with `parseProfileFile` + `findBundleCycle`.

### 1.3 Official MCP Registry — **STAGED, blocked on 0.2**
Artifact: [`publishing/mcp-registry/server.json`](./publishing/mcp-registry/server.json).
Registry is preview (API freeze v0.1). After npm is published with `mcpName`:
```sh
# install publisher
curl -L "https://github.com/modelcontextprotocol/registry/releases/latest/download/mcp-publisher_$(uname -s|tr '[:upper:]' '[:lower:]')_$(uname -m|sed 's/x86_64/amd64/;s/aarch64/arm64/').tar.gz" | tar xz
./mcp-publisher login github            # device flow (or `login github-oidc` in CI: id-token: write)
./mcp-publisher publish                 # from the dir containing server.json
# verify
curl 'https://registry.modelcontextprotocol.io/v0.1/servers/io.github.positronick%2Fpositronick/versions/latest'
```
**Immutable per version** — finalize metadata first. Glama / PulseMCP / Smithery
ETL from this registry automatically (Tier 3, no action).

---

## Tier 2 — Do now, but merge is a cross-org review (open the PRs, they merge)

### 2.1 Nous Hermes — optional-mcps catalog — **STAGED**
Hermes is first in positronick's `.hermes` detection chain.
Artifact: [`publishing/hermes/optional-mcps/positronick/manifest.yaml`](./publishing/hermes/optional-mcps/positronick/manifest.yaml).
```sh
gh repo fork NousResearch/hermes-agent --clone
# add optional-mcps/positronick/manifest.yaml (verify schema vs a live example first)
gh pr create --title "Add positronick to the optional MCP catalog" --body "..."
```
Users then get it via `hermes mcp install positronick`. The embedded-command form
(no `install:` block) avoids the commit-pin requirement.

Hermes also consumes skills via taps / `hermes skills install <github-url>` /
`.well-known/agent-skills/index.json` — see Tier 3.

### 2.2 xAI Grok Build marketplace — **STAGED**
Same plugin format as Claude Code. Remote source pinned to a SHA.
Artifact: [`publishing/grok/marketplace-entry.json`](./publishing/grok/marketplace-entry.json).
```sh
git ls-remote https://github.com/Positronick/positronick-plugin.git HEAD   # the 40-char SHA
gh repo fork xai-org/plugin-marketplace --clone
# append the entry (with real SHA) to .grok-plugin/marketplace.json
python3 scripts/generate-plugin-index.py        # regenerate; never hand-edit plugin-index.json
python3 scripts/validate-catalog.py             # must exit 0
gh pr create --title "Add positronick plugin" --body "..."
```
**Verify before PR:** the repo layout Grok expects for a remote-source plugin
(plugin.json + `skills/` + `.mcp.json` discoverable at the cloned path). May need
a small Grok-facing layout shim vs. the Claude Code nested `plugins/` layout.

### 2.3 `anthropics/skills` (optional) — **STAGED via B**
Open early (Anthropic review is slow). Fork, add `skills/positronick/SKILL.md`,
PR. Gives `trusted`-tier provenance + `/plugin install` discoverability.

---

## Tier 3 — Defer

| # | Channel | Why defer |
|---|---------|-----------|
| 3.1 | `.well-known/agent-skills/index.json` on **positronick.com** ([staged](./publishing/well-known/agent-skills/index.json)) | Needs positronick.com infra write + a `digest` matching the served `SKILL.md` bytes. Do after B's content is frozen, else digest churn. High value for Hermes well-known discovery. |
| 3.2 | Glama / PulseMCP / Smithery | Auto-ETL from 1.3. No submission. Free once the registry entry lands. |
| 3.3 | scoop / winget / AUR | Not agent-ecosystem; tracked in the CLI distribution rollout. |

## Tier 4 — Skip

GitHub `mcp-server` topic (SEO-only, no client integration) · PyPI (out of scope)
· Docker MCP Catalog (no stdio/npx fit).

---

## Open decisions (need a human call)

1. **Repo placement & owner.** Standalone `Positronick/positronick-plugin`
   (recommended: clean SHA pin for Grok, ship-kit-consistent, independent
   release cadence) vs. `nsollazzo/*` (personal, like ship-kit) vs. in-repo
   `.claude-plugin/` inside `Positronick/cli`.
2. **MCP Registry namespace.** `io.github.positronick/positronick` (GitHub-org
   auth, immediate) vs. `io.positronick/positronick` (custom-domain DNS/HTTP
   auth, nicer branding, needs an apex TXT record / `.well-known` on
   positronick.com). **Verify the exact casing the registry stores** before the
   immutable publish (research examples are all lowercase usernames).
3. **npm release timing (0.2).** Required to unlock 1.3 and is entangled with the
   pending `NPM_TOKEN` / distribution rollout. Drive via the CLI release process.
4. **Fire cross-org PRs now or after npm/v0.1.0 is public?** 2.1/2.2/2.3 need a
   public, reachable pinned commit. Anthropic's slow review argues for opening
   2.3 first.
