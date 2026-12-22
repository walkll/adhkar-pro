#!/usr/bin/env bash
set -euo pipefail

# Runs unit + widget tests with coverage and strips generated Isar/Freezed files.
flutter test test/unit test/widget --coverage

if command -v lcov >/dev/null 2>&1; then
  lcov --remove coverage/lcov.info \
    '**/*.g.dart' \
    '**/*.freezed.dart' \
    '**/features/_demo/**' \
    -o coverage/lcov.filtered.info
  lcov --summary coverage/lcov.filtered.info

  if command -v genhtml >/dev/null 2>&1; then
    genhtml coverage/lcov.filtered.info -o coverage/html
    echo "HTML report generated at coverage/html/index.html"
  fi
else
  echo "lcov not installed; raw report available at coverage/lcov.info"
fi
