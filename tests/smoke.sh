#!/bin/sh
# Usage: tests/smoke.sh IMAGE
# Runs tests/smoke.jmx in the image and checks a successful sample was recorded.
set -eu

IMAGE="$1"
WORKDIR="$(mktemp -d)"
trap 'rm -rf "$WORKDIR"' EXIT

cp "$(dirname "$0")/smoke.jmx" "$WORKDIR/"
docker run --rm --user "$(id -u):$(id -g)" -v "$WORKDIR:/jmeter" "$IMAGE" -n -t smoke.jmx -l results.jtl -e -o report

samples=$(tail -n +2 "$WORKDIR/results.jtl" | wc -l)
failures=$(tail -n +2 "$WORKDIR/results.jtl" | grep -vc ',true,' || true)
[ "$samples" -eq 1 ] || { echo "Expected 1 sample, got $samples"; exit 1; }
[ "$failures" -eq 0 ] || { echo "Expected 0 failed samples, got $failures"; exit 1; }
[ -f "$WORKDIR/report/index.html" ] || { echo "HTML report was not generated"; exit 1; }

echo "Smoke test passed: $samples sample, HTML report generated."
