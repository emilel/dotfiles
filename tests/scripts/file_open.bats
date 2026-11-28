#!/usr/bin/env bats
load ../helpers/load

setup() {
    use_stubs
    S="$REPO_ROOT/scripts/.scripts/file_open.sh"
    export XDG_OPEN_LOG="$BATS_TEST_TMPDIR/xdg.log"
    export OPEN_PROC_VERSION=/dev/null # not WSL, whatever the host is
    F="$BATS_TEST_TMPDIR/x.pdf"
    : >"$F"
}

@test "hands the file to the opener" {
    run sh "$S" "$F"
    assert_success
    run cat "$XDG_OPEN_LOG"
    assert_output "$F"
}

@test "a url goes through without an existence check" {
    run sh "$S" https://example.com
    assert_success
    run cat "$XDG_OPEN_LOG"
    assert_output "https://example.com"
}

@test "a missing file is rejected before anything is launched" {
    run sh "$S" "$BATS_TEST_TMPDIR/nope.pdf"
    assert_failure 66
    assert_output --partial "no such file"
    assert [ ! -f "$XDG_OPEN_LOG" ]
}

@test "no arguments prints usage" {
    run sh "$S"
    assert_failure 64
    assert_output --partial "usage:"
}

@test "a launcher that fails shows its message and its status" {
    XDG_OPEN_MODE=fail run sh "$S" "$F"
    assert_failure 3
    assert_output --partial "no method available"
}

@test "an app that stays up returns straight away and is not heard from" {
    local start=$SECONDS
    XDG_OPEN_MODE=linger run sh "$S" "$F"
    assert_success
    assert_output ""
    assert [ $((SECONDS - start)) -lt 4 ]
}

@test "files that share an app open in one launch of it" {
    export GTK_LAUNCH_LOG="$BATS_TEST_TMPDIR/gtk.log"
    : >"$BATS_TEST_TMPDIR/a.png"
    : >"$BATS_TEST_TMPDIR/b.png"
    run sh "$S" "$BATS_TEST_TMPDIR/a.png" "$BATS_TEST_TMPDIR/b.png" "$F"
    assert_success
    run cat "$GTK_LAUNCH_LOG"
    assert_output "imv.desktop $BATS_TEST_TMPDIR/a.png $BATS_TEST_TMPDIR/b.png"
    # the lone pdf and anything without an app go through xdg-open, one each
    run cat "$XDG_OPEN_LOG"
    assert_output "$F"
}

@test "several urls are opened one by one" {
    run sh "$S" https://a.example https://b.example
    assert_success
    run sort "$XDG_OPEN_LOG"
    assert_output "https://a.example
https://b.example"
}

@test "one failing launch among several shows its message and status" {
    XDG_OPEN_MODE=fail run sh "$S" https://a.example "$F"
    assert_failure 3
    assert_output --partial "no method available"
}

@test "on WSL a file reaches explorer.exe as a windows path, its exit 1 ignored" {
    echo "Linux version 6.6 (microsoft-standard-WSL2)" >"$BATS_TEST_TMPDIR/version"
    OPEN_PROC_VERSION="$BATS_TEST_TMPDIR/version" run sh "$S" "$F" https://example.com
    assert_success
    assert_output ""
    run sort "$XDG_OPEN_LOG"
    assert_output "W:$F
https://example.com"
}
