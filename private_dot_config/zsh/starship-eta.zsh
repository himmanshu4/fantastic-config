# Predict command duration before execution and learn from the actual duration.
zmodload zsh/datetime
autoload -Uz add-zsh-hook

typeset -g _starship_eta_command=""
typeset -gF _starship_eta_started=0
typeset -g _starship_eta_cwd=""
typeset -gx STARSHIP_CMD_START=""

_starship_eta_preexec() {
  _starship_eta_command="$1"
  _starship_eta_cwd="$PWD"
  _starship_eta_started=$EPOCHREALTIME
  STARSHIP_CMD_START=${(%):-%D{%H:%M:%S}}
  local prediction
  prediction=$(print -rn -- "$1" | starship-eta predict "$PWD" 2>/dev/null)
  [[ -n "$prediction" ]] && print -P "%F{244}󱎫 ${prediction}%f"
}

_starship_eta_precmd() {
  if (( _starship_eta_started > 0 )); then
    local -F elapsed=$(( EPOCHREALTIME - _starship_eta_started ))
    print -rn -- "$_starship_eta_command" |
      starship-eta learn "$_starship_eta_cwd" "$elapsed" 2>/dev/null
    _starship_eta_started=0
    _starship_eta_command=""
  fi
}

add-zsh-hook -d preexec _starship_eta_preexec 2>/dev/null
add-zsh-hook -d precmd _starship_eta_precmd 2>/dev/null
add-zsh-hook preexec _starship_eta_preexec
add-zsh-hook precmd _starship_eta_precmd
