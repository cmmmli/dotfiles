# dotfiles

macOS 用の dotfiles。[chezmoi](https://www.chezmoi.io/) で管理。

## 新マシンでのセットアップ

前提: Homebrew は導入済み

```bash
# chezmoi インストール
brew install chezmoi

# リポジトリをクローン（GOPATH スタイル。.chezmoi.toml.tmpl がこのパスを sourceDir として書き込むので、別の場所に clone した場合はここへ移動する）
mkdir -p ~/dev/src/github.com/cmmmli
git clone https://github.com/cmmmli/dotfiles ~/dev/src/github.com/cmmmli/dotfiles

# chezmoi 設定を生成（対話的に name, email, isWork を入力。sourceDir も一緒に書き込まれる）
chezmoi init --source ~/dev/src/github.com/cmmmli/dotfiles

# 差分確認 → 適用
# → 00: Brewfile の tap trust + brew bundle、10: mise install、20: 補完キャッシュ生成まで自動で走る
chezmoi diff
chezmoi apply
exec zsh
```

## 日常的な使い方

```bash
# 設定ファイルを編集
chezmoi edit ~/.zshrc

# 変更を適用
chezmoi apply

# 差分を確認
chezmoi diff

# ソースディレクトリに移動
chezmoi cd
```

## ツールの追加

置き場所の方針:

| 種類 | 置き場所 |
|------|---------|
| GUI アプリ (cask)、コンパイル物 (git, zsh, neovim, php, postgresql)、常に最新でよい汎用 CLI (bat, fd, jq, gh, ...) | `~/.Brewfile` (Homebrew) |
| 言語ランタイム (node, python, go, bun, pnpm)、プロジェクトごとにバージョンが効く CLI (terraform, kubectl, helm, k9s, ...) | `~/.config/mise/config.toml` (mise) |
| 仕事リポジトリが `aqua.yaml` を持っているもの | そのリポジトリの aqua.yaml (aqua バイナリだけ Homebrew で入れる) |

```bash
# Homebrew: Brewfile を編集して apply (brew bundle が自動実行される)
chezmoi edit ~/.Brewfile
chezmoi apply

# mise: config.toml を編集して apply (mise install が自動実行される)
chezmoi edit ~/.config/mise/config.toml
chezmoi apply
#   もしくは mise use -g <tool>@<version> で追加し、chezmoi re-add ~/.config/mise/config.toml
```

Brewfile の書き方:
- `brew "package"` - CLI ツール
- `cask "app"` - GUI アプリ
- `mas "App Name", id: 123456` - Mac App Store アプリ

## 含まれる設定

| ファイル | 説明 |
|---------|------|
| `.zprofile` | login shell 用 (Homebrew shellenv, mise shims, `COLIMA_HOME`) |
| `.zshrc` | zsh メイン設定 |
| `.gitconfig` | Git 設定 |
| `.gitconfig.local` | マシン固有の Git 設定 (user)。無いときだけ生成し、以後は上書きしない |
| `.vimrc` | Vim 設定 |
| `.config/starship.toml` | Starship プロンプト |
| `.config/sheldon/` | zsh プラグイン管理 |
| `.config/ghostty/` | Ghostty ターミナル |
| `.config/karabiner/` | キーリマップ |
| `.Brewfile` | Homebrew パッケージ |
| `.docker/cli-plugins/` | docker compose / buildx プラグインへのシンボリックリンク（brew の `lib/docker/cli-plugins` を指す） |
| `.config/mise/config.toml` | mise で管理するランタイム / CLI |

## Claude Code / Codex

自作スキルの原本は `~/dev/src/github.com/cmmmli/agent-home/skills/` に置く。
新マシンでは先に同じ場所へ agent-home を配置し、chezmoi でリンクを適用する。

| スキル | 配置先 | 呼び出し方 |
|--------|--------|------------|
| `bye` | Claude Code / Codex共通 | 明示呼び出し限定。終了前に取り残しを確認 |
| `git-wt` | Claude Code / Codex共通 | 明示呼び出し限定 |
| `setup-git-hooks` | Claude Code / Codex共通 | 明示呼び出し限定 |
| `clean-gone` | Claude Code / Codex共通 | 削除済みupstreamに対応するローカルブランチの掃除を依頼したとき |

### 外部スキル・plugin・MCPの構成

2026-12-14時点の選択。以下は再セットアップ時の確認用で、chezmoiによる自動導入・削除の対象ではない。
CLI導入の外部スキルは `skills` CLI、Claude pluginはClaudeのplugin管理から操作する。

| 対象 | 維持する構成 |
|------|--------------|
| Claudeの有効plugin | `pstack@cursor-plugins`、`context7`、`slack`、`hookify`、`claude-md-management`、`typescript-lsp`、`gopls-lsp`（以上、pstack以外は `@claude-plugins-official`）、`codex@openai-codex` |
| Claudeの無効plugin | `mattpocock-skills`、`frontend-design`、`vercel`（いずれも `@claude-plugins-official`）。インストール済みのまま保管 |
| Firecrawl | `firecrawl-scrape`だけ。全スキルの一括導入はしない |
| その他の個別スキル | `agmsg`、`herdr-core`、`nippo`を維持。`difit-review`はClaudeで無効、Codexで有効。`bye`はClaude・Codex共通で明示呼び出し限定 |
| skill-creator | Claude同期版・Codex標準版を使用。個人コピーとClaude公式pluginの重複は持たない |
| Claudeの直接MCP | Playwright、Chrome DevTools。Context7・Slackはplugin経由 |
| Codexの直接MCP | Context7、Playwright、Chrome DevTools、node_repl、computer-use。Slackは接続pluginを維持 |

削除済み: Superpowers、個人ask-codex、slack-agent、handoff、media-for-transcription、
test-design-with-qa-techniques、find-skills、commit / commit-push-pr、dbt plugin、
Sentry / Pencil / Figma Desktopの対象ユーザーMCP設定。
Claudeの `commit-commands` pluginは入れず、上記の共通 `clean-gone` だけを使う。

アプリが提供する標準スキル・接続pluginはアプリ側で管理する。
`~/.claude/settings.json`、`~/.claude.json`、`~/.codex/config.toml`、認証情報・キャッシュ・
履歴は取り込まない。詳細は [CLAUDE.md](CLAUDE.md#coding-agent-config-claude-codex) を参照。

## Colima の保存先

Colima の VM・設定は `~/.colima` の 1 か所に置く。`~/.zprofile` で `COLIMA_HOME="$HOME/.colima"` を export している。

`COLIMA_HOME` が無いと、Colima は `~/.colima` が無い場合に `$XDG_CONFIG_HOME/colima` を使う。そのため `XDG_CONFIG_HOME` が渡る shell と渡らない経路 (別ツールからの起動など) で、別々の VM ができることがある。

`~/.config/colima` に古い環境が残っている場合の移行。次の 3 つをすべて確かめてから実行する。

- `~/.config/colima` が実ディレクトリである (リンクではない)
- 古い側の VM が停止している
- 退避先がまだ存在しない (存在すると `mv` で既存のバックアップの中に入れ子で移動してしまう)

```bash
colima list                     # ~/.colima 側の VM が稼働していることを確認
COLIMA_HOME=~/.config/colima colima list   # 古い側が Stopped であることを確認
docker context inspect colima   # Host が ~/.colima/default/docker.sock を指しているか確認
# 古い側を名前変更して退避 (削除はしない)
backup=~/.config/colima-backup-$(date +%Y%m%d)
[ -d ~/.config/colima ] && [ ! -L ~/.config/colima ] && [ ! -e "$backup" ] \
  && mv ~/.config/colima "$backup"
# XDG_CONFIG_HOME を見るツールのために旧パスをリンクにする (旧パスが空いたときだけ)
[ ! -e ~/.config/colima ] && ln -s ~/.colima ~/.config/colima
```

退避した環境が不要だと確認できてから、バックアップを手動で削除する。

## 自動スクリプト

すべて `after_` スクリプト（全ファイル適用後に番号順で実行）:

- **00-brew-bundle.sh** - Brewfile 変更時に、記載 tap の `brew trust` と `brew bundle` を実行
- **10-mise-install.sh** - mise の config.toml 変更時に `mise install` を実行
- **20-generate-completions.sh** - apply 後に毎回補完キャッシュを生成

## 補完キャッシュの手動再生成

```bash
~/.config/zsh/generate-completions.sh
rm -f ~/.zcompdump && exec zsh
```

## ツール管理

| ツール | 用途 |
|--------|------|
| [Homebrew](https://brew.sh/) | cask、コンパイル物、汎用 CLI |
| [mise](https://mise.jdx.dev/) | 言語ランタイム (node, python, go, bun, pnpm) と pin したい CLI (terraform, kubectl, helm, ...) |
| [aqua](https://aquaproj.github.io/) | 仕事リポジトリの aqua.yaml 用 (バイナリのみ) |
