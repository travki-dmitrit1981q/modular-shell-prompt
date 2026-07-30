# shellcheck shell=bash
# Last command status segment.

prompt_capture_status() {
  PROMPT_LAST_STATUS=$?
  return 0
}

prompt_exit_segment() {
  local status=${PROMPT_LAST_STATUS:-0}
  local label
  local color
  if [[ $status -eq 0 ]]; then
    prompt_config_bool show_exit_ok true || return 0
    label=$(prompt_config_get exit_ok_label ok)
    color=$(prompt_config_get color_ok 32)
  else
    label=$(prompt_config_get exit_fail_label err)
    color=$(prompt_config_get color_error 31)
    label="${label}:${status}"
  fi
  prompt_color "$color" "$label"
}
