# Dotfiles

Personal configuration managed with Git and GNU Stow. Each top-level package
mirrors paths relative to the home directory.

## Install Stow

macOS (MacPorts):

```sh
sudo port install stow
```

Debian/Ubuntu:

```sh
sudo apt install stow
```

## OpenCode

From this repository, preview and then apply:

```sh
mkdir -p "$HOME/.config/opencode"
stow --simulate --verbose --target="$HOME" opencode
stow --verbose --target="$HOME" opencode
```

If an existing file conflicts, compare it with the repository copy, back it up
outside `~/.config`, and move it out of the way before applying. Do not use
`--adopt` to resolve conflicts blindly: it changes repository files.

Use `--no-folding` for Kitty, Git, and Fish to keep application directories
real and link individual files. OpenCode and shared agent skills use directory
links for their skills. Zed uses a directory link for its themes. Follow the
commands for each package.

Both `opencode.jsonc` (server/model configuration) and `cli.json` (terminal
preferences, including `/settings`) are managed. Create `~/.config/opencode/`
first to keep that directory real. Do not use `--no-folding` for this package:
Stow must link `skills/` as a whole directory.

OpenCode-specific skills live in
`opencode/.config/opencode/skills/<skill-id>/SKILL.md`. The installed
`~/.config/opencode/skills/` link points to that directory. New skills installed
there appear in this repository automatically. Review all skill files before
you commit them. Shared skills stay in the separate `agents` package.

The global `chatgpt-usage` plugin lives under
`opencode/.config/opencode/plugins/`. Its server component keeps one shared
Codex app-server connection. The TUI displays the remaining five-hour and
weekly ChatGPT allowances and their resets on one line in the session sidebar footer. Set `session.sidebar`
to `"auto"` in `cli.json` to show the sidebar when space permits. See the
[plugin README](opencode/.config/opencode/plugins/chatgpt-usage/README.md) for
details. Install the Codex CLI separately and
run `codex login` with the same ChatGPT account. If the executable is not on the
OpenCode service's `PATH`, set `CODEX_BIN` to its absolute path before starting
the service. Run `/usage-refresh` in OpenCode to refresh it immediately.

To migrate an existing local `~/.config/opencode/skills/` directory, compare its
contents with the repository. Copy any skills you want to keep into the
repository, then back up and move the local directory outside `~/.config`.
Run the OpenCode Stow commands above and check the link:

```sh
test -L "$HOME/.config/opencode/skills"
```

### Add an MCP server

Use `--global` to save an MCP server in the shared OpenCode config:

```sh
opencode mcp add context7 --global --url https://mcp.context7.com/mcp
opencode mcp list
git diff -- opencode/.config/opencode/opencode.jsonc
```

Without `--global`, the command writes to the project config. That file can be
outside this repository. OpenCode V2 stores server entries under `mcp.servers`.
See the [OpenCode MCP guide](https://dev.opencode.ai/v2/docs/mcp-servers/).

### Check the config links

If settings do not appear in Git, check both links:

```sh
ls -l "$HOME/.config/opencode/opencode.jsonc" "$HOME/.config/opencode/cli.json"
stow --simulate --verbose --target="$HOME" opencode
```

Both files must be links to this repository. If either file is a regular file,
compare it with the repository copy. Copy the settings you want to keep into
the repository, back up the local file outside `~/.config`, and move it out of
the way. Then run Stow again. Stow will report a conflict until that file is
removed. Keep the parent directory real so local data stays outside Git.

Keep credentials, `service.json`, dependency files, caches, and session data local.
Never add secrets to Git. Authenticate separately on each machine.

## Shared agent skills

The `agents` package manages `~/.agents/skills/` and `~/.agents/.skill-lock.json`.
Keep `~/.agents/` real, link `skills/` as a whole directory, and link the lockfile
individually. This leaves each `SKILL.md` as a regular file inside its source
skill directory, using the folder symlink support documented by Codex. Supporting
scripts, references, and agent metadata travel with the skills.

```sh
mkdir -p "$HOME/.agents"
stow --simulate --verbose --target="$HOME" agents
stow --verbose --target="$HOME" agents
```

Creating `~/.agents/` first prevents Stow from linking the entire application
directory. Do not use `--no-folding` when installing or syncing `agents`: it
would unfold `skills/` into individual file links. New skills installed directly
into `~/.agents/skills/` now appear in this repository automatically; review,
commit, and push them explicitly. Pulling adds new skills without rerunning Stow.
Review the lockfile too; installers may replace its symlink with a regular file.
Never put secrets or machine-local data inside the shared skills directory.

### Migrate an existing per-file installation

From this repository, remove only Stow-managed links, recreate the real parent,
then preview and apply directory folding:

```sh
stow --no-folding --delete --verbose --target="$HOME" agents
find "$HOME/.agents/skills" -depth -type d -empty -delete
```

Unstowing leaves unmanaged files alone. The `find` command removes only empty
directories left by the per-file installation, never files or nonempty
directories. If a real `~/.agents/skills/` directory remains, stop before applying:
compare and preserve its local skills in the repository, then back up and move
that directory aside. Likewise, back up and move any conflicting regular
lockfile aside. Once the skills path is clear:

```sh
mkdir -p "$HOME/.agents"
stow --simulate --verbose --target="$HOME" agents
stow --verbose --target="$HOME" agents
```

Verify the final layout:

```sh
test -L "$HOME/.agents/skills"
test -f "$HOME/.agents/skills/code-review/SKILL.md"
test ! -L "$HOME/.agents/skills/code-review/SKILL.md"
```

After changing the link layout, run `opencode reload` to refresh OpenCode's skill
discovery. Restart Codex or its ACP session if it does not discover the skills
immediately.

## Kitty

The `kitty` package puts the shared settings in `kitty.conf` under
`~/.config/kitty/`. Kitty reads `linux.conf` or `macos.conf` after the shared
settings. For settings specific to one machine, create
`~/.config/kitty/local.conf`. Kitty reads it last if it exists. Git and Stow
ignore that file in this repository.

The package also manages `dark-theme.auto.conf`, `light-theme.auto.conf`, and
`no-preference-theme.auto.conf`. Backup files (`*.bak`) stay local.

```sh
stow --no-folding --simulate --verbose --target="$HOME" kitty
stow --no-folding --verbose --target="$HOME" kitty
```

Back up and move conflicting existing files aside before applying. Install
FiraCode Nerd Font Mono separately on another desktop. Kitty is optional on a headless
VPS: omit `kitty` from the commands below if you do not use it there.

## AeroSpace

The macOS-only `aerospace` package manages `~/.config/aerospace/aerospace.toml`.
Back up any conflicting config before linking. Move any legacy
`~/.aerospace.toml` out of the way so AeroSpace uses the new path.

```sh
stow --no-folding --simulate --verbose --target="$HOME" aerospace
stow --no-folding --verbose --target="$HOME" aerospace
aerospace reload-config
```

## Rex

The `rex` package links `init.lua` and its Lua modules into `~/.config/rex/`.
`init.lua` registers the actions and shortcuts. The modules handle the
directory picker, OpenCode launch, and saved session models.

```sh
mkdir -p "$HOME/.config/rex"
stow --no-folding --simulate --verbose --target="$HOME" rex
stow --no-folding --verbose --target="$HOME" rex
```

Back up and move conflicting files before applying. Cmd+T starts OpenCode
in a new tab in the current Rex session. It uses the focused terminal's working
directory when available. Cmd+N opens the directory picker at `~/src`, starts
OpenCode in a new Rex session, and saves the selected model for that session.
Cmd+T uses the saved model or falls back to OpenCode's default when the session
has no saved model. Both start OpenCode in standalone mode. Reload the Rex
config after changing it.

## Zed

The `zed` package manages `settings.json`, `keymap.json`, and the entire `themes/`
directory under `~/.config/zed/`. Settings and keymap are individual symlinks;
`themes/` is a directory symlink, so adding or removing themes from either
location changes the repository directly. Commit/push/pull syncs these changes
without needing to rerun Stow for each new theme. The prompt database,
credentials, and other application state stay local.

```sh
mkdir -p "$HOME/.config/zed"
stow --simulate --verbose --target="$HOME" zed
stow --verbose --target="$HOME" zed
```

Creating the real Zed directory first prevents Stow from linking the entire
application directory. Do not use `--no-folding` for Zed: it would unfold the
themes link into individual files. If `themes/` already exists as a real
directory, preserve any themes you want to share in the repository, then back up
and move the existing directory aside so Stow can create the directory symlink.

Back up and move conflicting existing files aside before applying. Settings are
preserved as-is, including SSH host aliases, remote project paths, font choices,
and the custom `~/.local/bin/cursor-agent` command. Set up these dependencies and
authenticate separately on each machine. Review personal host/project details
before publishing this repository. Zed is optional on a headless VPS: omit `zed`
from the commands below if you do not use it there.

## Git

The `git` package manages `~/.config/.gitconfig`. The existing `~/.gitconfig`
includes this file and remains local.

```sh
stow --no-folding --simulate --verbose --target="$HOME" git
stow --no-folding --verbose --target="$HOME" git
```

Back up and move any conflicting existing file aside before applying. On a new
machine, check `git config --global --get-all include.path`. If the include is
not already present, add it without replacing other global settings:

```sh
git config --global --add include.path '~/.config/.gitconfig'
```

The shared configuration is preserved as-is, including identity, aliases, and
the `delta` pager. Install delta separately. Keep credentials out of this file;
machine-specific overrides can go in `~/.gitconfig` after the include.

## Noctalia

The `noctalia` package manages `~/.config/noctalia/config.toml`. Install
Noctalia and any referenced tools separately. The configuration includes
machine-specific UI scale and screenshot commands; review them on other machines.

```sh
stow --no-folding --simulate --verbose --target="$HOME" noctalia
stow --no-folding --verbose --target="$HOME" noctalia
```

Back up conflicting files before linking. Noctalia's cache and generated data
remain local. After changing settings in Noctalia, check that `config.toml` is
still a symlink and that the changes appear in this repository.

## Darkman

The `darkman` package manages `~/.config/darkman/config.yaml` and the executable
mode-change hook at `~/.local/share/darkman/darkman.sh`. Install Darkman
separately and review the sunrise and sunset coordinates on other machines.
Back up any existing files at these paths before linking.

```sh
stow --no-folding --simulate --verbose --target="$HOME" darkman
stow --no-folding --verbose --target="$HOME" darkman
```

The hook updates the desktop color scheme, rewrites
`~/.config/gtk-3.0/settings.ini`, and restarts the desktop portals.

## Hyprland

The `hypr` package manages the Hyprland Lua configuration and portal settings.
It preserves the current machine's monitor, input, and startup settings; review
these before applying on another machine. Install Hyprland and the referenced
applications separately.

```sh
stow --no-folding --simulate --verbose --target="$HOME" hypr
stow --no-folding --verbose --target="$HOME" hypr
```

Back up conflicting files before linking. Directories remain real and individual
files are linked, so local files can coexist. Reload Hyprland after changes.

Hyprland loads `~/.config/hypr/config/permissions.lua` through `hyprland.lua`.
The module ships with permission enforcement and example rules commented out.
Restart Hyprland after changing permission settings or rules.

## Rofi

The `rofi` package manages `~/.config/rofi/config.rasi` and the Alabaster Light
and Dark themes. Back up and move any conflicting file before linking.

```sh
stow --no-folding --simulate --verbose --target="$HOME" rofi
stow --no-folding --verbose --target="$HOME" rofi
```

Rofi starts with Alabaster Light. With the `darkman` package linked and the
service running, the mode-change hook selects the matching theme for each new
Rofi launch. Run the hook once after linking both packages to apply the current
mode immediately.

```sh
mode=$(darkman get) && "${XDG_DATA_HOME:-$HOME/.local/share}/darkman/rofi.sh" "$mode"
```

## Fish

The `fish` package manages `config.fish`, shared `conf.d` snippets, and the seven
shared functions under `~/.config/fish/`. All directories remain real; Stow links
individual files so shared and per-machine configuration can coexist.

```sh
stow --no-folding --simulate --verbose --target="$HOME" fish
stow --no-folding --verbose --target="$HOME" fish
```

Back up and move conflicting shared files aside before applying. Keep these local:

- `conf.d/99-*.fish`, including this machine's `99-local.fish`
- Optional `conf.d/00-local.fish` for early PATH setup
- `fish_variables` (universal variables), completions, and generated state

Git and Stow both exclude these paths. Local snippets are automatically loaded
by Fish before `config.fish`; do not source them manually. Each machine keeps
its own snippet. `docs/fish-local.fish.example` is a starting point, not a managed
file: copy it to `~/.config/fish/conf.d/99-local.fish` only if that file does not
already exist, or merge the example into the existing local file.

`10-interactive-tools.fish` initializes fzf and zoxide only in interactive shells
and when each tool is available. `fzf --fish` installs its own keybindings; do not
also source a package-specific fzf script or add a duplicate
`functions/fish_user_key_bindings.fish` just to call `fzf_key_bindings`.
The duplicate keybinding file is excluded too; back up or remove an old local
copy on another machine if it contains only that redundant setup. Use a recent
fzf with `--fish` support (0.48.0 or newer).

Tools must be on PATH before `10-interactive-tools.fish` executes. If a machine
needs explicit PATH setup, put it in the optional local `00-local.fish`, not in
the later `99-local.fish`. Neither local snippet is required on a fresh install.

Install optional tools separately: fzf and zoxide for interactive integration;
eza for the listing abbreviations; llm, npm, yazi, Docker Compose, and yq v4 for
the corresponding helpers. `unquarantine` is macOS-specific. These helpers are
preserved as-is and only run when invoked. History, secrets, and downloaded tools
are not synced.

Edit existing linked files normally. Add new shared files in
`fish/.config/fish/` and rerun Stow on each machine; files created directly in
the live directory are not automatically imported. Open a new Fish shell to
load startup changes; sourcing `config.fish` alone does not reload `conf.d`.

## Sync

Edit the installed configuration normally: the symlinks point into this repo.
Review changes, then commit and push explicitly. On another machine:

```sh
git pull --ff-only
stow --no-folding --verbose --target="$HOME" kitty rex git fish hypr noctalia darkman rofi
mkdir -p "$HOME/.config/opencode"
stow --verbose --target="$HOME" opencode
mkdir -p "$HOME/.agents"
stow --verbose --target="$HOME" agents
mkdir -p "$HOME/.config/zed"
stow --verbose --target="$HOME" zed
```

On macOS, also stow `aerospace` if you use it (see AeroSpace above).

Pulling updates existing linked files; rerunning Stow creates links for new ones.
Before pulling a change that removes managed files, unstow the old package first
to avoid dangling links, then pull and stow again.

## Unlink

```sh
stow --no-folding --delete --target="$HOME" opencode agents kitty rex zed git fish darkman rofi
```

For AeroSpace, run `stow --no-folding --delete --target="$HOME" aerospace`.

This removes managed symlinks, not repository files or unrelated configuration.
