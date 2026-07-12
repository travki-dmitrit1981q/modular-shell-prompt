# shellcheck shell=bash
# Entry point: load prompt modules and register PROMPT_COMMAND.

: "${PROMPT_ROOT:=${HOME}/.bash_prompt}"
: "${PROMPT_CONFIG:=${PROMPT_ROOT}/config/prompt.yml}"
export PROMPT_ROOT PROMPT_CONFIG

if [[ -r ${PROMPT_ROOT}/prompt.d/core.sh ]]; then
  # shellcheck source=/dev/null
  . "${PROMPT_ROOT}/prompt.d/core.sh"
  # shellcheck source=/dev/null
  . "${PROMPT_ROOT}/prompt.d/git.sh"
  # shellcheck source=/dev/null
  . "${PROMPT_ROOT}/prompt.d/exit.sh"
fi

if declare -F prompt_render >/dev/null 2>&1; then
  PROMPT_COMMAND="prompt_capture_status; prompt_render${PROMPT_COMMAND:+; ${PROMPT_COMMAND}}"
fi
