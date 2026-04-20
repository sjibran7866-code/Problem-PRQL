#!/bin/bash
set -euo pipefail

OUTPUT_PATH=""
MODE=""

while [[ $# -gt 0 ]]; do
  case $1 in
    --output_path) OUTPUT_PATH="$2"; shift 2;;
    base|new) MODE="$1"; shift;;
    *) shift;;
  esac
done

if [ -z "$OUTPUT_PATH" ] || [ -z "$MODE" ]; then
  echo "Usage: ./test.sh --output_path <path> <base|new>"
  exit 1
fi

cd /app/prql

if [ "$MODE" == "base" ]; then
  # Run all existing tests (excluding new case_in_aggregate tests) as regression check.
  cargo test --package prqlc --test integration -- --skip test_case_in_aggregate 2>&1 \
    | cargo2junit > "$OUTPUT_PATH" 2>/dev/null || true

elif [ "$MODE" == "new" ]; then
  # Run only the new tests that target the case-in-aggregate bug.
  cargo test --package prqlc --test integration -- test_case_in_aggregate 2>&1 \
    | cargo2junit > "$OUTPUT_PATH" 2>/dev/null || true
fi
