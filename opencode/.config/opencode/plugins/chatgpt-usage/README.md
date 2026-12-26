# ChatGPT usage

Global OpenCode plugin that shows the remaining five-hour and weekly ChatGPT
Work/Codex allowances on one line in the session sidebar footer. In your OpenCode
`cli.json`, set `session.sidebar` to `"auto"` so the sidebar appears when the
terminal is wide enough. Reopen OpenCode after installing the plugin.

Example:

```text
5h 72% ↻14:30 · 7d 24% ↻Mon
```

Percentages show how much allowance is left. The five-hour reset is shown in
local time; the weekly reset is shown as a weekday.

The server part owns one shared `codex app-server` process and polls it every
60 seconds. Plugin instances for additional OpenCode locations share that
monitor, while each TUI receives updates over plugin RPC.

OpenCode discovers this local plugin from `plugins/chatgpt-usage` and loads
its server and TUI entry points through the exports in `package.json`. No
extra plugin entry in `opencode.jsonc` is needed.

## Type checking

From this directory, run `npm ci` and then `npm run typecheck`. OpenCode
loads the TypeScript sources directly; there is no separate build step.

## Requirements

Install the Codex CLI and sign in with the same ChatGPT account used by
OpenCode:

```sh
codex login
```

The plugin also checks common MacPorts, Homebrew, and user-local install
locations. For a custom location, set `CODEX_BIN` to the executable's absolute
path in the environment that starts the OpenCode service.

Until Codex is installed and authenticated, the footer reads:

```text
ChatGPT usage unavailable
```

Use `/usage-refresh` or **Refresh ChatGPT usage** in the command palette to
refresh immediately. A trailing `!` means the refresh failed and the footer is
showing the last successful reading. If Codex reports a revoked token, the
plugin reconnects once to pick up the current credentials. If your Codex login
is no longer valid, run `codex login` again.
