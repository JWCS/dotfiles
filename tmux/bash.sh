#!/bin/bash
# tmux_functions.sh

# @cmd Status-line message; formats off
# @arg msg!
_disp() { tmux display-message -l "$1"; }

# @cmd Trim stdin lines and drop blanks
_norm_lines() { sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' -e '/^$/d'; }

# @cmd git add one path; try cwd, then git root
# @arg cwd!
# @arg root!
# @arg path!
_git_add() {
  local err
  err=$(git --literal-pathspecs -C "$1" add -- "$3" 2>&1) && return 0
  if [ "$1" != "$2" ]; then
    err=$(git --literal-pathspecs -C "$2" add -- "$3" 2>&1) && return 0
  fi
  _disp "git add: ${err:-failed}"
  return 1
}

# @cmd git add each stdin line
# @arg cwd!
# @arg root!
_git_add_lines() {
  local n=0 last="" path
  while IFS= read -r path || [ -n "${path:-}" ]; do
    _git_add "$1" "$2" "$path" || return 1
    n=$((n + 1))
    last=$path
  done
  if [ "$n" -eq 0 ]; then _disp "git add: empty selection"; return 1; fi
  if [ "$n" -eq 1 ]; then _disp "added: $last"; else _disp "added: $n files"; fi
}

# @cmd git add selection paths from stdin
# @arg pane!
tmux_git_add_stdin() {
  local pane cwd root
  pane="${1:-}"
  if [ -z "$pane" ]; then _disp "git add: missing pane id"; return 1; fi
  cwd="$(tmux display-message -p -t "$pane" '#{pane_current_path}')" || {
    _disp "git add: no pane $pane"; return 1
  }
  root="$(git -C "$cwd" rev-parse --show-toplevel 2>/dev/null)" || {
    _disp "git add: not a git repo"; return 1
  }
  _norm_lines | _git_add_lines "$cwd" "$root"
}

# If not sourced: $1 = fn, rest = args
if ! (return 0 2>/dev/null); then
  set -o pipefail
  "$@"
  exit $?
fi
