#!/bin/zsh

export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/.setup/:$PATH"

# WSL entered through `su -` (a second account behind a shortcut) loses the
# Windows dirs WSL puts on PATH: clip.exe, powershell.exe, explorer.exe.
# WINDOWS_DIR is overridable for the tests.
(( $+commands[clip.exe] )) ||
    path+=(${WINDOWS_DIR:-/mnt/c/Windows}{,/System32,/System32/WindowsPowerShell/v1.0}(N/))
