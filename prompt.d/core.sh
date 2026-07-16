# shellcheck shell=bash
# Core rendering: config parsing, colors, and the path segment.

: "${PROMPT_CONFIG:=${HOME}/.config/prompt.yml}"
export PROMPT_CONFIG

prompt_config_get() {
  local key=$1
  local default=${2-}
  local file=${PROMPT_CONFIG:-}
  local value=""
  if [[ -r $file ]]; then
    value=$(awk -v key="$key" '
      index($0, key ":") == 1 {
        sub(/^[^:]*:[[:space:]]*/, "", $0)
        sub(/[[:space:]]*#.*/, "", $0)
        gsub(/^"|"$/, "", $0)
        print
        exit
      }
    ' "$file")
  fi
  printf '%s\n' "${value:-$default}"
}

prompt_config_bool() {
  local value
  value=$(prompt_config_get "$1" "$2")
  case "${value,,}" in
    true|yes|1|on) return 0 ;;
    *) return 1 ;;
  esac
}

prompt_color() {
  local code=$1
  local text=$2
  if [[ -t 1 && ${TERM:-dumb} != dumb ]]; then
    printf '\[\e[%sm\]%s\[\e[0m\]' "$code" "$text"
  else
    printf '%s' "$text"
  fi
}

prompt_path_segment() {
  local style
  local dir
  local color
  style=$(prompt_config_get path_style basename)
  dir=${PWD:-$HOME}
  if [[ $style == full ]]; then
    if [[ $dir == "$HOME" ]]; then
      dir="~"
    elif [[ $dir == "$HOME"/* ]]; then
      dir="~${dir#"$HOME"}"
    fi
  else
    dir=${dir##*/}
    if [[ -z $dir ]]; then
      dir="/"
    fi
  fi
  color=$(prompt_config_get color_path 36)
  prompt_color "$color" "$dir"
}

prompt_render() {
  local symbol
  local separator
  local segment
  local joined
  local -a parts=()
  symbol=$(prompt_config_get symbol ">")
  separator=$(prompt_config_get separator " ")
  if prompt_config_bool show_exit true; then
    segment=$(prompt_exit_segment)
    if [[ -n $segment ]]; then
      parts+=("$segment")
    fi
  fi
  if prompt_config_bool show_git true; then
    segment=$(prompt_git_segment)
    if [[ -n $segment ]]; then
      parts+=("$segment")
    fi
  fi
  if prompt_config_bool show_path true; then
    segment=$(prompt_path_segment)
    if [[ -n $segment ]]; then
      parts+=("$segment")
    fi
  fi
  joined=$(IFS="$separator"; printf '%s' "${parts[*]}")
  PS1="${joined}${symbol} "
}
