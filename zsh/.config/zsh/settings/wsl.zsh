#!/bin/zsh

# What sway and foot do on a Linux desktop, done from inside a WSL tab, so
# nothing is configured on the Windows side. Once per tab: not in tmux panes,
# nested shells or ssh sessions. WSL_PROC_VERSION is overridable for the tests.
[[ $SHLVL == 1 && -z $TMUX$SSH_CONNECTION &&
    "$(<${WSL_PROC_VERSION:-/proc/version})" == *[Mm]icrosoft* ]] || return 0

# gruvbox dark: the 16 ansi colours, then foreground, background and cursor
() {
    local i=0 c
    for c in 282828 cc241d 98971a d79921 458588 b16286 689d6a a89984 \
        928374 fb4934 b8bb26 fabd2f 83a598 d3869b 8ec07c ebdbb2; do
        printf '\e]4;%d;#%s\a' $((i++)) $c
    done
    printf '\e]10;#ebdbb2\a\e]11;#282828\a\e]12;#ebdbb2\a'
}

# Caps Lock <-> Escape in this terminal window, see wsl_caps_esc.ahk. Windows
# runs the exe straight off the Linux disk, where bootstrap put it.
if (( $+commands[AutoHotkey64.exe] )); then
    (AutoHotkey64.exe /ErrorStdOut "$(wslpath -w ~/.scripts/wsl_caps_esc.ahk)" \
        </dev/null &>/dev/null &!)
fi
