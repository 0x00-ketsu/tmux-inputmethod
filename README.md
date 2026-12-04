# Tmux inputmethod

This plugin can show the input method or keyboard layout on tmux status line.  

This plugin works only on macOS.  

## Demo

![Demo](https://cloud.githubusercontent.com/assets/5780297/24564183/ff233cd4-168b-11e7-9c96-f6bfa3c1f9cc.gif)

## Installation with TPM

You can easily install this plugin with [Tmux Plugin Manager](https://github.com/tmux-plugins/tpm). Put following code in `.tmux.conf`.

```tmux
# Install The Plugin
set -g @plugin '0x00-ketsu/tmux-inputmethod'
```

Then, add `#{iptmthd}` strings in your `status-right` or `status-left` option in `.tmux.conf`.

```tmux
# Example
set-option -g status-right '#{iptmthd}'
```

Push `prefix + I(shift+i)`, and the installation will finish.

## Configuration

### Change output length (default: 16)

```tmux
set -g @iptmthd:length 6
```

### Show the input method in the terminal title (default: off)

```tmux
set -g @iptmthd:title on
```

Set the option before loading the plugin. The existing terminal title is preserved and the
input method is appended. Set the option to `off` and reload the plugin to remove it.

Control its position and separator with these options:

```tmux
set -g @iptmthd:title-position front  # front or back (default: back)
set -g @iptmthd:title-separator '|'   # default: │
```

The plugin adds spaces around the separator. Set it to an empty string to use a single space.
Reload the plugin after changing these options. Invalid positions fall back to `back`.

The plugin listens for macOS input source changes and updates the status line without
changing `status-interval`. It compiles the listener with `swiftc` on first use and caches
the binary in `~/Library/Caches/tmux-inputmethod`. If the compiler or listener is
unavailable, it falls back to polling every five seconds.

## License

This plugin is licensed under the MIT License.
