#!/usr/bin/env bash

set -o errexit
set -o nounset

test_dir=$(cd "$(dirname "$0")" && pwd)

for test_script in \
    test-conversion.sh \
    test-fingerprints.sh \
    test-publication.sh \
    test-logging.sh \
    test-concurrent-logging.sh \
    test-performance-metrics.sh \
    test-timestamps.sh \
    test-scan-clean-timestamps.sh \
    test-progress-tty.sh \
    test-cli.sh \
    test-real-gs.sh \
    test-scan-inspection.sh \
    test-scan-content-choice.sh \
    test-pdf-title.sh \
    test-scan-cleanup.sh \
    test-scan-parallel.sh \
    test-scan-clean-delegation.sh \
    test-image-to-pdf.sh \
    test-pdf-scan-tones.sh \
    test-scan-clean-tones.sh \
    test-scan-clean-command.sh
do
    printf 'running %s\n' "$test_script"
    "$BASH" "$test_dir/$test_script"
done

printf '%s\n' 'all tests passed'
