#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
export PROMPT_ROOT="$ROOT"
export PROMPT_CONFIG="${ROOT}/config/prompt.yml"
export TERM=dumb

# shellcheck source=/dev/null
. "${ROOT}/prompt.d/core.sh"
# shellcheck source=/dev/null
. "${ROOT}/prompt.d/git.sh"
# shellcheck source=/dev/null
. "${ROOT}/prompt.d/exit.sh"

failures=0

check_equal() {
  local label=$1
  local expected=$2
  local actual=$3
  if [[ $expected != "$actual" ]]; then
    printf 'not ok: %s (expected %s, got %s)\n' "$label" "$expected" "$actual"
    failures=$((failures + 1))
  else
    printf 'ok: %s\n' "$label"
  fi
}

check_contains() {
  local label=$1
  local needle=$2
  local haystack=$3
  if [[ $haystack != *"$needle"* ]]; then
    printf 'not ok: %s (missing %s in %s)\n' "$label" "$needle" "$haystack"
    failures=$((failures + 1))
  else
    printf 'ok: %s\n' "$label"
  fi
}

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "${tmp}/src"

check_equal "symbol" ">" "$(prompt_config_get symbol '?')"
check_equal "separator" " " "$(prompt_config_get separator '_')"
check_equal "basename path" "src" "$(cd "${tmp}/src" && prompt_path_segment)"
check_equal "home path" "~" "$(HOME="$tmp"; cd "$tmp"; prompt_path_segment)"
printf 'path_style: full\n' > "${tmp}/full.yml"
check_equal "full path style" "${tmp}/src" "$(PROMPT_CONFIG="${tmp}/full.yml"; cd "${tmp}/src"; prompt_path_segment)"

PROMPT_LAST_STATUS=0
check_equal "exit ok" "ok" "$(prompt_exit_segment)"
PROMPT_LAST_STATUS=7
check_equal "exit fail" "err:7" "$(prompt_exit_segment)"

if command -v git >/dev/null 2>&1; then
  repo="${tmp}/repo"
  mkdir -p "$repo"
  git -C "$repo" init -q
  git -C "$repo" symbolic-ref HEAD refs/heads/feature/prompt
  check_equal "git clean branch" "git:feature/prompt" "$(cd "$repo" && prompt_git_segment)"
  touch "${repo}/tracked.txt"
  git -C "$repo" add tracked.txt
  check_contains "git dirty marker" "git:feature/prompt*" "$(cd "$repo" && prompt_git_segment)"
  render=$(cd "$repo" && PROMPT_LAST_STATUS=0 && prompt_render && printf '%s' "$PS1")
  check_contains "render includes git" "git:feature/prompt" "$render"
  check_contains "render includes exit" "ok" "$render"
  check_contains "render includes symbol" "> " "$render"
else
  printf 'skip: git not available\n'
fi

if (( failures > 0 )); then
  printf '%d checks failed\n' "$failures" >&2
  exit 1
fi
printf 'all checks passed\n'
