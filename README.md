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
| `.vimrc` | Vim 設定 |
| `.config/starship.toml` | Starship プロンプト |
| `.config/sheldon/` | zsh プラグイン管理 |
| `.config/ghostty/` | Ghostty ターミナル |
| `.config/karabiner/` | キーリマップ |
| `.Brewfile` | Homebrew パッケージ |
| `.docker/cli-plugins/` | docker compose / buildx プラグインへのシンボリックリンク（brew の `lib/docker/cli-plugins` を指す） |
| `.config/mise/config.toml` | mise で管理するランタイム / CLI |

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
