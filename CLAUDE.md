# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

This is a macOS dotfiles repository managed by [chezmoi](https://www.chezmoi.io/). The repository uses chezmoi's templating system to handle machine-specific configurations.

## Common Commands

```bash
# Apply changes to home directory
chezmoi apply

# Preview changes before applying
chezmoi diff

# Edit a managed file (opens in $EDITOR)
chezmoi edit ~/.zshrc

# Go to source directory
chezmoi cd

# Regenerate completion cache manually
~/.config/zsh/generate-completions.sh
rm -f ~/.zcompdump && exec zsh
```

## Repository Structure

### Chezmoi Naming Conventions

- `dot_` prefix → `.` (e.g., `dot_zshrc.tmpl` → `~/.zshrc`)
- `private_dot_config/` → `~/.config/`
- `executable_` prefix → file gets execute permission
- `create_` prefix → written only when the target is missing, never overwritten (`~/.gitconfig.local`, which holds the git `user`)
- `.tmpl` suffix → processed as Go template with chezmoi data

### Template Variables

Defined in `.chezmoi.toml.tmpl` and prompted on first run:
- `{{ .email }}` - User email
- `{{ .name }}` - Full name
- `{{ .isWork }}` - Boolean for work machine
- `{{ .chezmoi.homeDir }}` - Home directory path

### Automatic Scripts (`.chezmoiscripts/`)

All scripts are `after_` scripts (run once every file has been applied) and execute in numeric-prefix order:

- `run_onchange_after_00-brew-bundle.sh.tmpl` - Trusts the taps listed in the Brewfile (`brew trust --tap`, required by Homebrew 6+) and runs `brew bundle --no-upgrade` when `dot_Brewfile` changes (uses hash in comment)
- `run_onchange_after_10-mise-install.sh.tmpl` - Runs `mise install` when `private_dot_config/mise/config.toml` changes (same hash trick)
- `run_onchange_after_15-bat-cache.sh.tmpl` - Runs `bat cache --build` when the tokyonight tmTheme changes (bat only sees `~/.config/bat/themes/*.tmTheme` after a cache build)
- `run_after_20-generate-completions.sh.tmpl` - Generates zsh completion cache after each apply

Note: chezmoi applies entries in alphabetical order of target path, and `.chezmoiscripts/...` sorts before `.config/...`, so plain `run_onchange_` scripts would run before their config files are written. Keep them `after_`.

## Key Configuration Files

| Source | Target | Purpose |
|--------|--------|---------|
| `dot_zprofile` | `~/.zprofile` | Login-shell config: Homebrew shellenv + mise shims (so non-interactive shells / IDEs see mise tools) |
| `dot_zshrc.tmpl` | `~/.zshrc` | Main shell config with PATH, aliases, lazy-loading |
| `dot_Brewfile` | `~/.Brewfile` | Homebrew: casks, compiled tools, general-purpose CLIs |
| `private_dot_config/mise/config.toml` | `~/.config/mise/config.toml` | mise: language runtimes and version-pinned CLIs (node, python, go, terraform, kubectl, ...) |
| `private_dot_config/sheldon/plugins.toml` | `~/.config/sheldon/plugins.toml` | zsh plugin manager |
| `private_dot_config/starship.toml` | `~/.config/starship.toml` | Prompt theme |
| `private_dot_config/nvim/` | `~/.config/nvim/` | Neovim: [LazyVim starter](https://github.com/LazyVim/starter) ベース。自分の設定は `lua/config/*.lua` と `lua/plugins/` に書く。`lazy-lock.json` は lazy.nvim が更新のたびに書き換えるので管理しない |
| `private_dot_config/bat/config` | `~/.config/bat/config` | bat: LazyVim と同じ tokyonight moon テーマを指定 |
| `private_dot_config/bat/themes/tokyonight_moon.tmTheme` | `~/.config/bat/themes/...` | tokyonight.nvim の `extras/sublime/` 由来。`bat cache --build` で登録 |
| `private_dot_claude/CLAUDE.md` | `~/.claude/CLAUDE.md` | Claude Code: global instructions |
| `private_dot_claude/executable_statusline-command.sh` | `~/.claude/statusline-command.sh` | Claude Code: status line renderer |
| `private_dot_claude/hooks/executable_ensure-gcloud-auth.sh` | `~/.claude/hooks/ensure-gcloud-auth.sh` | Claude Code: SessionStart hook that opens `gcloud auth login --update-adc` when credentials are expired, only in the repositories passed as arguments |
| `private_dot_{claude,codex}/skills/symlink_setup-git-hooks.tmpl` | `~/.{claude,codex}/skills/setup-git-hooks` | Shared explicit-only hook setup skill; edit `agent-home/skills/setup-git-hooks/` |
| `private_dot_codex/AGENTS.md` | `~/.codex/AGENTS.md` | Codex: global instructions |
| `private_dot_{claude,codex}/skills/symlink_git-wt.tmpl` | `~/.{claude,codex}/skills/git-wt` | Shared explicit-only skill; edit `agent-home/skills/git-wt/` |
| `private_dot_{claude,codex}/skills/symlink_bye.tmpl` | `~/.{claude,codex}/skills/bye` | Shared explicit-only session-end check; edit `agent-home/skills/bye/` |
| `private_dot_{claude,codex}/skills/symlink_clean-gone.tmpl` | `~/.{claude,codex}/skills/clean-gone` | Shared stale-branch cleanup skill; edit `agent-home/skills/clean-gone/` |

## Coding Agent Config (`~/.claude`, `~/.codex`)

Only the **hand-written, non-secret** files are managed. Everything else in those
directories is deliberately left unmanaged:

| Not managed | Why |
|-------------|-----|
| `~/.claude/settings.json` | Claude Code rewrites it constantly (`permissions.allow` grows on every approval, `enabledPlugins`, `feedbackSurveyState`). Its `autoMode.environment` block also holds work-internal GCP project IDs, hostnames, bucket names, and CI secret names — this repo is public. |
| `~/.codex/config.toml` | Codex appends `[projects."..."] trust_level` on every new directory, plus `marketplaces.last_updated`, `tui.model_availability_nux`, `desktop.*`. Same work-internal path leakage. |
| `~/.codex/rules/default.rules` | An append-only approval log written by Codex, full of one-off command history. |
| `~/.codex/auth.json` | Credentials. |
| `sessions/`, `history.jsonl`, `*.sqlite`, `plugins/`, `cache/`, `skills/` | Runtime state, caches, and tool-installed content. Skills installed by the `skills` CLI are recorded in `~/.agents/.skill-lock.json` and overwritten on update, so only hand-written skills or their symlink definitions are managed. Shared `git-wt`, `setup-git-hooks`, `clean-gone`, and `bye` live in `agent-home/skills/`; dotfiles links them into both agents. |
| `~/.claude/commands/` | Slash commands belong to the repository they act on, so they live in that repo's own `.claude/commands/` — which also keeps private repository names out of this public repo. |

chezmoi is one-way (source → target), so managing an app-rewritten file would make
`chezmoi diff` permanently dirty and let `chezmoi apply` revert the app's own writes.
Partial management would require `modify_` scripts that merge via jq — deliberately
not done.

Note `~/.claude/hooks/herdr-agent-state.sh` is installed by herdr itself, so it is not
managed here either.

Orca (used occasionally for reading code) installs its own hooks into `settings.json`
and `~/.codex/hooks.json`, and replaces `statusLine` with its silent reporter. The hooks
are left alone: they sit next to ours and exit at once outside an Orca pane. `statusLine`
holds only one command, so it must point back to `$HOME/.claude/statusline-command.sh`,
which relays the payload to `~/.orca/agent-hooks/claude-statusline.sh`. If Orca rewrites
`statusLine` again, point it back.

Hook scripts are managed here, but their registration lives in the unmanaged
`settings.json`, so it has to be added by hand on a new machine:

```json
"SessionStart": [{ "matcher": "startup|resume", "hooks": [{ "type": "command",
  "command": "$HOME/.claude/hooks/ensure-gcloud-auth.sh <owner>/<repo>", "timeout": 300 }] }]
```

The arguments limit the hook to repositories whose `origin` matches one of them (worktrees
included); with no arguments it runs everywhere. Keep the real repository names in
`settings.json` only, since this repo is public.

`ensure-gcloud-auth.sh` decides with `gcloud config config-helper --force-auth-refresh`, not
`gcloud auth print-access-token`: the latter succeeds on a cached access token even after the
refresh token has been revoked by the reauth policy.

## Tool Management Policy

- **Homebrew** (`dot_Brewfile`) - casks, compiled tools (git, zsh, neovim, php, postgresql), general-purpose CLIs that can always be latest (bat, fd, jq, gh, ...)
- **mise** (`private_dot_config/mise/config.toml`) - language runtimes (node, python, go, bun, pnpm) and CLIs whose version matters per project (terraform, kubectl, helm, k9s, ...). Project-level `mise.toml` / `.mise.toml` overrides the global config.
- **aqua** - binary only, for work repositories that ship their own `aqua.yaml`. No global aqua config.
- Volta / pyenv / rbenv are no longer used.

## Bypass Guard

`private_dot_config/zsh/chezmoi-guard.zsh` wraps `brew` and `mise` so that operations
which bypass the chezmoi flow ask for confirmation first:

| Command | Canonical route |
|---------|-----------------|
| `brew install` / `uninstall` / `remove` / `rm` / `tap` / `untap` | `chezmoi edit ~/.Brewfile` → `chezmoi apply` |
| `mise use -g` / `mise use --global` / `mise global` | `chezmoi edit ~/.config/mise/config.toml` → `chezmoi apply` |

Two constraints keep the guard from doing damage:

- It **passes through silently in non-interactive shells** (`[[ -t 0 ]]`). Without a tty
  `read` hits EOF and returns "no", which would turn the confirmation into a silent
  failure for scripts, CI, and the `run_onchange_after_00-brew-bundle.sh` script itself.
- It must be sourced **after** `eval "$(mise activate zsh)"` — mise's activate output
  starts with `unset -f mise`, so any earlier wrapper is destroyed. The guard copies
  mise's own function to `__chezmoi_guard_mise_orig` and delegates to it.

Claude Code's Bash tool is non-interactive, so it never sees the prompt. It is covered
separately by `permissions.ask` in `~/.claude/settings.json` (not chezmoi-managed).
