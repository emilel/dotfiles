#!/usr/bin/env bats
# Load the real tmux.conf in a private tmux server.
load ../helpers/load

setup() {
    command -v tmux >/dev/null || skip "tmux not installed"
    unset TMUX TMUX_SESSION_BG
    export TMUX_TMPDIR="$BATS_TEST_TMPDIR"
    CONF="$REPO_ROOT/tmux/.config/tmux/tmux.conf"
}

teardown() {
    tmux kill-server 2>/dev/null || true
}

status_left() {
    tmux -f "$CONF" new-session -d \; show -gv status-left
}

@test "tmux.conf loads cleanly with the default session colour" {
    run --separate-stderr status_left
    assert_success
    assert_equal "$stderr" ""
    assert_output --partial "bg=colour172,"
}

@test "TMUX_SESSION_BG from ~/.setup/env recolours the session" {
    export TMUX_SESSION_BG=colour109
    run status_left
    assert_success
    assert_output --partial "bg=colour109,"
}
