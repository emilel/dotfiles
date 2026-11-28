#!/usr/bin/env bats
load ../helpers/load

setup() {
    use_stubs
    W="$REPO_ROOT/zsh/.config/zsh/settings/wsl.zsh"
    export AHK_LOG="$BATS_TEST_TMPDIR/ahk.log"
    export WSL_PROC_VERSION="$BATS_TEST_TMPDIR/version"
    echo "Linux version 6.6 (microsoft-standard-WSL2)" >"$WSL_PROC_VERSION"
    unset TMUX SSH_CONNECTION
    export SHLVL=0 # the zsh under test is the tab's first shell
}

@test "a new wsl tab gets gruvbox and the caps lock helper" {
    run zsh -c "source '$W'"
    assert_success
    assert_output --partial $'\e]4;1;#cc241d\a'
    assert_output --partial $'\e]11;#282828\a'
    # the helper is started in the background
    for _ in 1 2 3 4 5 6 7 8 9 10; do
        [ -s "$AHK_LOG" ] && break
        sleep 0.1
    done
    run cat "$AHK_LOG"
    assert_output "/ErrorStdOut W:$HOME/.scripts/wsl_caps_esc.ahk"
}

@test "tmux panes, nested shells, ssh and other hosts are left alone" {
    TMUX=x run zsh -c "source '$W'"
    assert_output ""
    SHLVL=1 run zsh -c "source '$W'"
    assert_output ""
    SSH_CONNECTION=x run zsh -c "source '$W'"
    assert_output ""
    WSL_PROC_VERSION=/dev/null run zsh -c "source '$W'"
    assert_output ""
    sleep 0.3
    assert [ ! -f "$AHK_LOG" ]
}
