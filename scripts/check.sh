#!/bin/bash
# Everything to run before a change is done. --core runs only what needs no Mac (used by CI).
set -euo pipefail
cd "$(dirname "$0")/.."

echo '== format'
swift format lint --strict --recursive StarterApp AppCore/Package.swift AppCore/Sources AppCore/Tests
echo '== rules'
scripts/test-rules.sh
scripts/rules.sh
echo '== instructions and links'
scripts/test-check-docs.sh
scripts/check-docs.sh
echo '== tests'
swift test --package-path AppCore --quiet

[ "${1:-}" = --core ] && exit 0

echo '== commit emails'
# T1: every commit that is not on main yet has an anonymous author and committer address
if git rev-parse --verify --quiet refs/remotes/origin/main >/dev/null; then
  named=$(git log --format='%h %ae%n%h %ce' origin/main..HEAD |
    grep -viE ' ([^@ ]+@users\.noreply\.github\.com|noreply@(github|anthropic)\.com)$' |
    cut -d' ' -f1 | sort -u || true)
  if [ -n "$named" ]; then
    echo "These commits carry a personal email address:" $named >&2
    exit 1
  fi
else
  echo 'origin/main is missing, so no commit was checked'
fi

echo '== release material'
scripts/test-check-store-text.sh
scripts/check-store-text.sh
scripts/test-check-release.sh
scripts/test-check-strings.sh
if [ -f scripts/test-rename.sh ]; then
  echo '== rename'
  scripts/test-rename.sh
fi
echo '== app'
xcodebuild -project StarterApp.xcodeproj -scheme StarterApp \
  -destination 'generic/platform=iOS Simulator' -derivedDataPath build -quiet build
echo '== translations'
scripts/check-strings.sh build
echo 'All checks passed'
