#!/bin/bash
# The languages of the screens, one per line: the Localizations of the Xcode project.
# Usage: scripts/languages.sh [root]
set -euo pipefail
cd "${1:-$(dirname "$0")/..}"
regions=$(sed -n '/knownRegions = (/,/);/p' ./*.xcodeproj/project.pbxproj |
  sed '1d;$d' | tr -d '",\t ' | grep -vx Base || true)
if [ -z "$regions" ]; then
  echo 'languages: the Xcode project lists no language' >&2
  exit 1
fi
echo "$regions"
