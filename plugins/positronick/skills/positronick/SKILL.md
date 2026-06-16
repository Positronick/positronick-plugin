---
name: positronick
description: >-
  Discover and install agent capabilities from positronick.com — souls (SOUL.md
  personality files), harnesses, CLIs, MCP servers, agents, skills, plugins, and
  loops. Use when the user wants to find, read, or install a soul or any registry
  listing, or when the `positronick` CLI or its MCP tools are available and a
  capability should be sourced from the Positronick Hub.
license: Apache-2.0
metadata:
  author: Positronick
  version: 1.0.0
  homepage: https://positronick.com
  source: https://github.com/Positronick/cli
---

# positronick

`positronick` is the command-line client for **positronick.com**, the Positronick
Hub. It discovers agent capabilities: **souls** (installable `SOUL.md` personality
files) and a registry of official tooling — **harnesses, CLIs, MCP servers,
agents, skills, plugins, loops**. It is built to be driven by coding agents.

Two ways to use it, both wrapping the same machinery (auth chain, download
counters, install conventions):

- **CLI** — run `positronick <noun> <verb>`; pass `--json` for stable output.
- **MCP tools** — when this plugin's MCP server is running, call the
  `soul_search`, `soul_show`, `soul_install`, `listing_search`, `listing_show`
  tools directly. See `references/AGENT_GUIDE.md`.

## The contract (always rely on this)

- Pass **`--json`** to any command for machine-readable JSON on **stdout**.
  Progress and errors go to **stderr**. Read commands never prompt.
- **Branch on the exit code**, not on parsing prose:

  | Code | Meaning |
  | ---- | ------- |
  | 0 | ok |
  | 1 | error |
  | 2 | cancelled |
  | 3 | not found |
  | 4 | auth required |

- On failure with `--json`, stderr carries exactly one error-envelope line:
  `{"error":{"code":"...","message":"...","hint":"..."}}`
  (codes: `error`, `cancelled`, `not_found`, `auth_required`; `hint` omitted when empty).

## Nouns and verbs

Every registry noun supports the same four verbs:

```
positronick <noun> search <query> [--category C] [--limit N] [--sort relevance|name|downloads|newest]
positronick <noun> list            [--category C] [--limit N] [--sort ...]
positronick <noun> show   <slug>   [--json]
positronick <noun> install <slug>  [--run]      # prints the install command; --run executes via sh -c
```

Nouns: `soul`, `harness`, `cli`, `mcp`, `agent`, `skill`, `plugin`, `loop`.

`soul` has extra options: `show --raw` (verbatim `SOUL.md` body), `search --framework F`,
and `install` targets a harness — e.g. `install <slug> --target claude --link`
writes `~/.claude/SOUL.md` and appends `@~/.claude/SOUL.md` to `~/.claude/CLAUDE.md`.

## Common recipes

```bash
# Find and read a soul
positronick soul search "pragmatic reviewer" --json
positronick soul show <slug> --raw

# Install a soul into the detected harness (.hermes > .claude > .cursor > .openclaw)
positronick soul install <slug> --yes

# Browse registry tooling
positronick mcp search "github" --json
positronick plugin show <slug> --json

# Install a listing's official command (print, then run)
positronick cli install <slug>          # prints the command
positronick cli install <slug> --run    # executes it

# First-run setup for the current harness
positronick init
```

## Auth

Most reads are public. For installs/admin or higher rate limits:

- Interactive: `positronick login` (add `--no-browser` over SSH); check with `positronick auth status`.
- Unattended (CI, agents): set `POSITRONICK_API_KEY` (never cached to disk; takes precedence),
  or mint one with `positronick auth token create --name ci --expires-days 90`.

## When to reach for the MCP tools vs the CLI

Prefer the **MCP tools** when this plugin's server is connected — they return
structured results without shelling out. Fall back to the **CLI with `--json`**
when scripting, when you need a noun the tools don't cover (the tools cover souls
+ generic listings), or when you need `--run` to execute an install command.
Full tool contracts and the complete flag reference live in
`references/AGENT_GUIDE.md`.
