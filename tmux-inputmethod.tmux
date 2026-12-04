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
  local current previous legacy enabled position separator fragment escaped
  current="$(get_tmux_option 'set-titles-string')"
  previous="$(get_tmux_option '@iptmthd:_title-fragment')"
  if [[ -n "$previous" ]]; then
    current="${current#"$previous"}"
    current="${current%"$previous"}"
  fi
  # Remove the suffix used by versions before configurable title placement.
  legacy=" #{?#{!=:${iptmthd},},│ ${iptmthd},}"
  current="${current%"$legacy"}"
  enabled="$(get_tmux_option '@iptmthd:title' 'off')"
  if [[ "$enabled" == 'on' ]]; then
    position="$(get_tmux_option '@iptmthd:title-position' 'back')"
    if tmux show-option -gq '@iptmthd:title-separator' | grep -q .; then
      separator="$(tmux show-option -gqv '@iptmthd:title-separator')"
    else
      separator='│'
    fi
    escaped="${separator//\#/\#\#}"
    escaped="${escaped//,/\#,}"
    escaped="${escaped//\}/\#\}}"
    if [[ "$position" == 'front' ]]; then
      if [[ -n "$separator" ]]; then
        fragment="#{?#{!=:${iptmthd},},${iptmthd} ${escaped} ,}"
      else
        fragment="#{?#{!=:${iptmthd},},${iptmthd} ,}"
      fi
      current="${fragment}${current}"
    else
      if [[ -n "$separator" ]]; then
        fragment="#{?#{!=:${iptmthd},}, ${escaped} ${iptmthd},}"
      else
        fragment="#{?#{!=:${iptmthd},}, ${iptmthd},}"
      fi
      current="${current}${fragment}"
    fi
    set_tmux_option '@iptmthd:_title-fragment' "$fragment"
  else
    tmux set-option -guq '@iptmthd:_title-fragment'
  fi
  set_tmux_option 'set-titles-string' "$current"
}

update_terminal_title
