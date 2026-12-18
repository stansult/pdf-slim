#!/usr/bin/env bash

set -o errexit
set -o nounset

project_dir=$(cd "$(dirname "$0")/.." && pwd)
test_dir=$(mktemp -d "${TMPDIR:-/tmp}/pdf-slim-timestamps.XXXXXX")

cleanup() {
    rm -rf -- "$test_dir"
}
trap cleanup EXIT HUP INT TERM

PDF_SLIM_TESTING=1
: "$PDF_SLIM_TESTING" # Read by the sourced script.
# shellcheck source=../pdf-slim.sh
# shellcheck disable=SC1091
source "$project_dir/pdf-slim.sh"
# shellcheck source=progress-contract.sh
# shellcheck disable=SC1091
source "$project_dir/tests/progress-contract.sh"

reset_operational_output() {
    # These globals are consumed by functions in the sourced command.
    # shellcheck disable=SC2034
    OPERATIONAL_OUTPUT_STARTED=0
    # shellcheck disable=SC2034
    OPERATIONAL_START_DATE=''
    # shellcheck disable=SC2034
    OPERATIONAL_LAST_STREAM='stderr'
    # shellcheck disable=SC2034
    VERBOSE=0
}

# Invoked indirectly by timestamp functions in the sourced command.
# shellcheck disable=SC2329
date() {
    case ${1:-} in
        +%Y-%m-%d) printf '%s\n' '2026-08-31' ;;
        +%H:%M:%S) printf '%s\n' '14:07:03' ;;
        *) command date "$@" ;;
    esac
}

reset_operational_output
{
    operational_message stdout 'processing: input.pdf'
    operational_message stdout 'created: output.pdf'
    finish_operational_output
} >"$test_dir/same-day.out"
printf '%s\n' \
    '[2026-08-31]' \
    '[14:07:03] processing: input.pdf' \
    '[14:07:03] created: output.pdf' >"$test_dir/same-day.expected"
cmp "$test_dir/same-day.expected" "$test_dir/same-day.out"

reset_operational_output
{
    operational_message stdout 'processing: input.pdf'
    # Invoked indirectly after replacing the first deterministic clock.
    # shellcheck disable=SC2329
    date() {
        case ${1:-} in
            +%Y-%m-%d) printf '%s\n' '2026-09-01' ;;
            +%H:%M:%S) printf '%s\n' '00:01:12' ;;
            *) command date "$@" ;;
        esac
    }
    operational_message stdout 'created: output.pdf'
    finish_operational_output
} >"$test_dir/cross-midnight.out"
printf '%s\n' \
    '[2026-08-31]' \
    '[14:07:03] processing: input.pdf' \
    '[00:01:12] created: output.pdf' \
    '[2026-09-01]' >"$test_dir/cross-midnight.expected"
cmp "$test_dir/cross-midnight.expected" "$test_dir/cross-midnight.out"

reset_operational_output
operational_block stderr $'first line\n\nthird line' \
    2>"$test_dir/multiline.err"
printf '%s\n' \
    '[2026-09-01]' \
    '[00:01:12] first line' \
    '' \
    'third line' >"$test_dir/multiline.expected"
cmp "$test_dir/multiline.expected" "$test_dir/multiline.err"

reset_operational_output
{
    error 'invalid request'
    warn 'careful now'
    operational_continuation stderr $'first detail\nsecond detail'
} 2>"$test_dir/continuation.err"
printf '%s\n' \
    '[2026-09-01]' \
    '[00:01:12] test-timestamps.sh: error: invalid request' \
    '[00:01:12] test-timestamps.sh: warning: careful now' \
    'first detail' \
    'second detail' >"$test_dir/continuation.expected"
cmp "$test_dir/continuation.expected" "$test_dir/continuation.err"

reset_operational_output
# Consumed through Bash dynamic scope by verbose().
# shellcheck disable=SC2034
VERBOSE=1
verbose 'quality: preserve (default)' 2>"$test_dir/verbose.err"
printf '%s\n' \
    '[2026-09-01]' \
    '[00:01:12] quality: preserve (default)' \
    >"$test_dir/verbose.expected"
cmp "$test_dir/verbose.expected" "$test_dir/verbose.err"

reset_operational_output
verbose 'must remain hidden' 2>"$test_dir/nonverbose.err"
[[ ! -s $test_dir/nonverbose.err ]]

# Drive the actual timer functions with a clock independent of local time.
(
    reset_operational_output
    # shellcheck disable=SC2329
    progress_capture_monotonic_tenths() {
        # Read by the sourced timer functions.
        # shellcheck disable=SC2034
        PROGRESS_CAPTURED_TENTHS=$now
    }
    now=100
    start_active_time
    operational_message stdout 'Summary: 2 files'
    now=125
    start_active_time_wait
    now=180
    finish_active_time_wait
    now=182
    start_active_time_wait
    now=250
    finish_active_time_wait
    now=298
    # shellcheck disable=SC2329
    date() {
        case $1 in
            +%Y-%m-%d) printf '%s\n' '2026-09-02' ;;
            +%H:%M:%S) printf '%s\n' '00:00:03' ;;
        esac
    }
    report_active_time
    report_active_time
    finish_operational_output
) >"$test_dir/active.out" 2>&1
printf '%s\n' \
    '[2026-09-01]' \
    '[00:01:12] Summary: 2 files' \
    '[00:00:03] Active time: 7.5s' \
    '[2026-09-02]' >"$test_dir/active.expected"
cmp "$test_dir/active.expected" "$test_dir/active.out"

(
    # A real terminal is covered separately; give these mocked renders a width.
    # shellcheck disable=SC2329
    stty() { printf '%s\n' '24 80'; }
    verify_progress_contract "$test_dir" '2026-09-01' $'\r'
)

printf '%s\n' 'timestamp tests passed'
