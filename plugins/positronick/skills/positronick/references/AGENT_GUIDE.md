# positronick — agent reference

Detailed contracts for driving `positronick` programmatically. The canonical,
always-current version of this manual is printed by `positronick agent-docs`
(and `positronick agent-docs --json`). When in doubt, run that.

## MCP tools

When the `positronick` MCP server is connected (this plugin wires
`positronick mcp serve` as a stdio server), these five tools are available. They
wrap the same machinery as the CLI, including the auth credential chain and the
`soul_install` download-counter semantics.

| Tool | Purpose | Inputs (required in **bold**) |
| ---- | ------- | ----------------------------- |
| `soul_search` | Fuzzy-search souls | **`query`**, `category`, `framework`, `limit` |
| `soul_show` | Full soul detail | **`slug`** |
| `soul_install` | Resolve a soul's install (increments its counter) | **`slug`**, `target`, `path` |
| `listing_search` | Search the registry across tooling types | **`query`**, `type`, `category`, `limit` |
| `listing_show` | Full listing detail | **`slug`** |

(Tool input schemas verified against `positronick mcp serve` 0.1.1.) Souls are the
only installable persona type via MCP; the other registry types (`harness`, `cli`,
`mcp`, `agent`, `skill`, `plugin`, `loop`) are browsable via `listing_search` /
`listing_show`. To read a soul's verbatim `SOUL.md` body or to execute an install
command for the other types, use the CLI (`positronick soul show <slug> --raw`,
`positronick <noun> install <slug> --run`).

## Wiring the MCP server outside this plugin

```bash
# Claude Code
claude mcp add positronick -- positronick mcp serve
```

```jsonc
// Cursor — ~/.cursor/mcp.json
{ "mcpServers": { "positronick": { "command": "positronick", "args": ["mcp", "serve"] } } }
```

Any stdio MCP client can launch `positronick mcp serve` directly (JSON-RPC on
stdin/stdout). Pass `--stdio` to force the server even when stdin is a terminal;
otherwise an interactive shell prints setup instructions instead of starting it.

## Global flags

- `--json` — machine-readable JSON on stdout (stderr carries progress + the error envelope)
- `--base-url` — override the positronick.com API base URL
- `--no-color` — disable color
- `--quiet` — suppress progress on stderr
- `--yes` — assume yes for confirmation prompts

When the `CLAUDECODE` environment variable is set, the CLI auto-disables
interactive prompts and color.

## Exit codes and error envelope

Exit codes: `0` ok · `1` error · `2` cancelled · `3` not found · `4` auth required.

On failure with `--json`, stderr carries exactly one line:

```json
{"error":{"code":"not_found","message":"no soul matching 'xyz'","hint":"try `positronick soul list`"}}
```

Error codes: `error`, `cancelled`, `not_found`, `auth_required`. `hint` is
omitted when empty. Never screen-scrape human output — use `--json` + exit code.

## Auth chain

1. `POSITRONICK_API_KEY` (env) — highest precedence, never written to disk.
2. Cached credentials from `positronick login` (`credentials.json`, mode 0600,
   keyed to the API host).
3. Anonymous — fine for most reads.

Create a long-lived key for unattended use:
`positronick auth token create --name ci --expires-days 90` (1–365; 0 = server default 90).
