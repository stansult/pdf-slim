#!/usr/bin/env bash

set -o errexit
set -o nounset

project_dir=$(cd "$(dirname "$0")/.." && pwd)
test_dir=$(mktemp -d "${TMPDIR:-/tmp}/pdf-slim-progress-tty.XXXXXX")

cleanup() {
    rm -rf -- "$test_dir"
}
trap cleanup EXIT HUP INT TERM

run_tty_check() {
    local script_path=$1
    local testing_name=$2
    local output_path=$3
    local runner_path=$project_dir/tests/progress-tty-runner.sh

    expect <<EXPECT >"$output_path"
log_user 1
set timeout 5
spawn -noecho sh -c {stty rows 24 cols 80; exec "\$@"} sh "$runner_path" "$testing_name" "$script_path"
expect eof
catch wait result
exit [lindex \$result 3]
EXPECT

    grep -q 'interactive progress check' "$output_path"
    LC_ALL=C grep -q "$(printf '\033\[2K')" "$output_path"
}

command -v expect >/dev/null

run_tty_check "$project_dir/pdf-slim.sh" PDF_SLIM_TESTING \
    "$test_dir/pdf-slim.out"
run_tty_check "$project_dir/scan-clean.sh" SCAN_CLEAN_TESTING \
    "$test_dir/scan-clean.out"

PROJECT_DIR=$project_dir expect <<'EXPECT'
log_user 0
set timeout 5
proc resize {pty columns} {
    exec stty -echo rows 24 cols $columns < $pty 2>@stderr
    if {[exec stty size < $pty 2>@stderr] ne "24 $columns"} {
        error "test PTY did not resize to $columns columns"
    }
}
proc expect_frame {pattern description} {
    global spawn_id
    expect {
        -re $pattern { return }
        timeout { error "missing $description" }
        eof { error "process exited while waiting for $description" }
    }
}
spawn -noecho $env(PROJECT_DIR)/tests/progress-tty-runner.sh \
    PDF_SLIM_TESTING $env(PROJECT_DIR)/pdf-slim.sh resize
set pty $spawn_out(slave,name)
set prefix {\r\x1b\[2K}
set frame {\[[0-9:]+\] [|/\\-] interactive progress check}
resize $pty 80
send "\r"
expect_frame "$prefix$frame \[^\r\]*elapsed \[0-9\]+s\r" {wide frame with elapsed time}
resize $pty 41
expect_frame "$prefix$frame\r" {frame without elapsed time after narrowing}
resize $pty 20
expect_frame "$prefix\r" {cleared frame while too narrow}
resize $pty 80
expect_frame "$prefix$frame \[^\r\]*elapsed \[0-9\]+s\r" {resumed wide frame}
send "\r"
expect_frame {\[[0-9:]+\] interactive progress check(\r|\n)} {final stage line}
expect {
    eof {}
    timeout { error "stage runner did not exit" }
}
exit [lindex [wait] 3]
EXPECT

printf '%s\n' 'interactive progress tests passed'
