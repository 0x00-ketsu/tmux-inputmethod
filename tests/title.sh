#!/usr/bin/env bash
set -eu
socket="codex-title-test-$$"
trap 'tmux -L "$socket" kill-server 2>/dev/null || true' EXIT
export TMUX= TmuxTestSocket="$socket"
export TmuxTestBinary="$(command -v tmux)"
mkdir -p "${TMPDIR:-/tmp}/tmux-title-bin-$$"
trap 'tmux -L "$socket" kill-server 2>/dev/null || true; rm -rf "${TMPDIR:-/tmp}/tmux-title-bin-$$"' EXIT
cat > "${TMPDIR:-/tmp}/tmux-title-bin-$$/tmux" <<'WRAPPER'
#!/bin/sh
exec "$TmuxTestBinary" -L "$TmuxTestSocket" "$@"
WRAPPER
chmod +x "${TMPDIR:-/tmp}/tmux-title-bin-$$/tmux"
export PATH="${TMPDIR:-/tmp}/tmux-title-bin-$$:$PATH"
tmux new-session -d -s test
tmux set -g set-titles-string 'original title'
tmux set -g @iptmthd:title on
tmux set -g @iptmthd:title-position front
bash ./tmux-inputmethod.tmux
title=$(tmux show -gv set-titles-string)
case "$title" in 'original title'*) echo 'FAIL: input method should precede the title'; exit 1;; esac
echo PASS
first="$title"
bash ./tmux-inputmethod.tmux
[[ "$(tmux show -gv set-titles-string)" == "$first" ]] || { echo 'FAIL: reload duplicates title'; exit 1; }
tmux set -g @iptmthd:title-separator '|'
tmux set -g @iptmthd:title-position back
bash ./tmux-inputmethod.tmux
title=$(tmux show -gv set-titles-string)
[[ "$title" == 'original title'* && "$title" == *' | '* ]] || { echo "FAIL: back and custom separator: $title"; exit 1; }
tmux set -g @iptmthd:title-separator ''
bash ./tmux-inputmethod.tmux
title=$(tmux show -gv set-titles-string)
[[ "$title" == 'original title'* && "$title" != *' | '* ]] || { echo 'FAIL: empty separator'; exit 1; }
tmux set -g @iptmthd:title-position invalid
bash ./tmux-inputmethod.tmux
[[ "$(tmux show -gv set-titles-string)" == 'original title'* ]] || { echo 'FAIL: invalid position'; exit 1; }
tmux set -g @iptmthd:title off
bash ./tmux-inputmethod.tmux
[[ "$(tmux show -gv set-titles-string)" == 'original title' ]] || { echo 'FAIL: restore title'; exit 1; }
echo 'PASS: reload, position, separator, fallback and disable'
