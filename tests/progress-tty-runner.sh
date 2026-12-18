#!/usr/bin/env bash

set -o errexit
set -o nounset

export "$1=1"
# shellcheck disable=SC1090
source "$2"
if [[ $# -ge 3 && $3 == resize ]]; then
    # Keep frames deterministic and hold the stage open until Expect is done.
    # shellcheck disable=SC2034
    PROGRESS_ELAPSED_THRESHOLD_TENTHS=0
    IFS= read -r
    progress_start 'interactive progress check'
    IFS= read -r
    progress_finish
    exit
fi
progress_start 'interactive progress check'
sleep 0.4
progress_finish
