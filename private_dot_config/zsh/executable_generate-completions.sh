#!/bin/bash
# Completion files generator
# chezmoi apply のたびに呼ばれる。CLI を追加・更新したときに手動で実行してもよい
# Usage: ./generate-completions.sh

# brew / mise 管理のツールが見えるように PATH を補う (非対話 shell のため)
export PATH="${HOME}/.local/share/mise/shims:/opt/homebrew/bin:/usr/local/bin:$PATH"

CACHE_DIR="${HOME}/.zfunc"
TIMEOUT_SECONDS=20
mkdir -p "$CACHE_DIR"
WORK_DIR="$(mktemp -d)"
trap 'rm -rf "$WORK_DIR"' EXIT

# generate <name> <command...>
# 一時ファイルに書き、成功したときだけ置き換える。失敗や時間切れでは既存の補完を残す
generate() {
  local name="$1" out="$WORK_DIR/_$1" pid ticks=0
  shift
  command -v "$name" &> /dev/null || return 0
  echo "  - $name"
  "$@" > "$out" < /dev/null &
  pid=$!
  while kill -0 "$pid" 2> /dev/null; do
    if (( ticks++ >= TIMEOUT_SECONDS * 10 )); then
      kill -KILL "$pid" 2> /dev/null
      break
    fi
    sleep 0.1
  done
  if wait "$pid" 2> /dev/null && [[ -s "$out" ]]; then
    mv "$out" "$CACHE_DIR/_$name"
  else
    echo "Warning: failed to generate completion for $name, keeping the existing one" >&2
  fi
}

echo "Generating completion files to $CACHE_DIR ..."

generate kubectl kubectl completion zsh
generate gh gh completion -s zsh
generate skaffold skaffold completion zsh
# op は普段の HOME の設定を読むと応答待ちで止まることがあるため、空の HOME で実行する
mkdir "$WORK_DIR/home"
generate op env HOME="$WORK_DIR/home" op completion zsh
generate mise mise completion zsh

echo "Done! To apply changes, run: rm -f ~/.zcompdump && exec zsh"
