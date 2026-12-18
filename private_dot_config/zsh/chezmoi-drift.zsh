# chezmoi の適用漏れを 1 日 1 回、対話シェルの起動時に警告する。自動では適用しない。
# run_after_ スクリプトは常に status に出るので対象から外す。
() {
  [[ -o interactive ]] && (( $+commands[chezmoi] )) || return 0
  local stamp="${XDG_CACHE_HOME:-$HOME/.cache}/chezmoi-drift-checked"
  local today="$(date +%F)"
  [[ -r $stamp && "$(<$stamp)" == "$today" ]] && return 0
  local drift
  drift="$(chezmoi status --exclude=scripts)" || return 0
  mkdir -p "${stamp:h}" && print -r -- "$today" >| "$stamp"
  [[ -n $drift ]] || return 0
  print -u2 -- "⚠️  chezmoi に未適用の差分があります (chezmoi diff で確認):"
  print -ru2 -- "$drift"
}
