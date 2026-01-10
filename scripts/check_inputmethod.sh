#!/usr/bin/env bash

CURRENT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

source "${CURRENT_DIR}/helpers.sh"

LAYOUT_LENGTH='@iptmthd:length'

length="$(get_tmux_option "$LAYOUT_LENGTH" "16")"

iminfo=$(defaults read ~/Library/Preferences/com.apple.HIToolbox AppleSelectedInputSources)
inputsourcekind=$(echo -e "$iminfo" | grep 'InputSourceKind' | grep -v 'Non Keyboard Input Method' |  sed -e 's/[^"]*"\([^"]*\)".*/\1/')

if [ "${inputsourcekind}" = "Input Mode" ]; then
    inputmode=$(echo -e "$iminfo" | grep -v 'InputSourceKind' | grep 'Input Mode' | sed -e 's/^.*com/com/' | sed -e 's/.\{2\}$//' | sed -e 's/^.*\.//')
    printf "%-${length}s\n" "${inputmode:0:$length}"
elif [ "${inputsourcekind}" = "Keyboard Layout" ]; then
    keyboardlayoutname=$(echo -e "$iminfo$" | grep -v 'InputSourceKind' | grep 'KeyboardLayout Name' | sed -e 's/^.*= //' | sed -e 's/.\{1\}$//')
    printf "%-${length}s\n" "${keyboardlayoutname:0:$length}"
else
    echo "Loading..."  # sometimes error occurs
fi
