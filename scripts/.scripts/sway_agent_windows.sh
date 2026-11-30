#!/bin/sh
# Agents drive browsers (Selenium's Firefox, Playwright's Chrome); their windows
# look like his own Firefox to sway's criteria, so each new window's process is
# read: one started for automation goes to workspace 10.
set -eu

swaymsg -m -t subscribe '["window"]' |
    jq --unbuffered -r 'select(.change == "new") | "\(.container.id) \(.container.pid)"' |
    while read -r con pid; do
        args=$(tr '\0' ' ' <"/proc/$pid/cmdline" 2>/dev/null) || continue
        case $args in
        *--marionette* | *--remote-debugging*)
            swaymsg "[con_id=$con] move container to workspace number 10" >/dev/null
            ;;
        esac
    done
