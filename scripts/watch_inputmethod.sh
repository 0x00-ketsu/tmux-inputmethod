#!/usr/bin/env bash

CURRENT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${CURRENT_DIR}/helpers.sh"

length="$(get_tmux_option '@iptmthd:length' '16')"
case "$length" in
  ''|*[!0-9]*|0) length=16 ;;
esac

# Display a value immediately while the listener is prepared.
"${CURRENT_DIR}/check_inputmethod.sh"
cache_dir="${HOME}/Library/Caches/tmux-inputmethod"
binary="${cache_dir}/watch-inputmethod"
source_file="${CURRENT_DIR}/watch_inputmethod.swift"

if command -v swiftc >/dev/null 2>&1 && mkdir -p "$cache_dir"; then
  if [[ ! -x "$binary" || "$source_file" -nt "$binary" ]]; then
    temporary="$(mktemp "${cache_dir}/watch-inputmethod.XXXXXX")"
    if [[ -n "$temporary" ]] && swiftc "$source_file" -o "$temporary" 2>/dev/null; then
      chmod +x "$temporary"
      mv -f "$temporary" "$binary"
    else
      rm -f "$temporary"
    fi
  fi
  if [[ -x "$binary" ]]; then
    "$binary" "$length"
  fi
fi

# Keep status output available if compilation or the listener fails.
while :; do
  "${CURRENT_DIR}/check_inputmethod.sh" || exit
  sleep 5
done
