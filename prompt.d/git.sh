# shellcheck shell=bash
# Git branch and dirty marker segment.

prompt_git_segment() {
  command -v git >/dev/null 2>&1 || return 0
  local branch
  local marker
  local color
  local status
  branch=$(git symbolic-ref --quiet --short HEAD 2>/dev/null) || branch=""
  if [[ -z $branch ]]; then
    branch=$(git rev-parse --short HEAD 2>/dev/null) || return 0
  fi
  if [[ -z $branch ]]; then
    return 0
  fi
  status=$(git status --porcelain --ignore-submodules -uno 2>/dev/null || true)
  if [[ -n $status ]]; then
    marker=$(prompt_config_get git_dirty_marker "*")
    branch="${branch}${marker}"
  fi
  color=$(prompt_config_get color_git 35)
  prompt_color "$color" "git:${branch}"
}
