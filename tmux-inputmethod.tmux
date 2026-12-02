#!/usr/bin/env bash

CURRENT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

iptmthd="#($CURRENT_DIR/scripts/watch_inputmethod.sh)"
iptmthd_interpolation_string="\#{iptmthd}"

source "${CURRENT_DIR}/scripts/helpers.sh"

do_interpolation() {
  local string="$1"
  local interpolated="${string/$iptmthd_interpolation_string/$iptmthd}"

  echo "$interpolated"
}

update_tmux_option() {
  local option="$1"
  local option_value="$(get_tmux_option "$option")"
  local new_option_value="$(do_interpolation "$option_value")"

  set_tmux_option "$option" "$new_option_value"
}

update_tmux_option "status-right"
update_tmux_option "status-left"
update_terminal_title() {
  local current suffix enabled
  current="$(get_tmux_option 'set-titles-string')"
  suffix=" #{?#{!=:${iptmthd},},│ ${iptmthd},}"
  current="${current%"$suffix"}"
  enabled="$(get_tmux_option '@iptmthd:title' 'off')"
  if [[ "$enabled" == 'on' ]]; then
    current="${current}${suffix}"
  fi
  set_tmux_option 'set-titles-string' "$current"
}

update_terminal_title
