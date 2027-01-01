#!/bin/bash
# Every string on the screen has a translation in every language. Run it after building the app into
# the folder given as $1: the compiler lists the strings the code uses there. scripts/check.sh does both.
set -euo pipefail
cd "$(dirname "$0")/.."

# The language written in the code is checked too: without its own entry, a string would appear in the
# fallback language
languages=$(scripts/languages.sh | jq -Rnc '[inputs]')
used=$(mktemp -d)
trap 'rm -rf "$used"' EXIT

objects="$1/Build/Intermediates.noindex/StarterApp.build/Debug-iphonesimulator/StarterApp.build/Objects-normal/$(uname -m)"
arguments=()
while IFS= read -r source; do
  arguments+=(--stringsdata "$objects/$(basename "$source" .swift).stringsdata")
  if [ ! -f "${arguments[${#arguments[@]}-1]}" ]; then
    echo "check-strings: the build has no string list for $source" >&2
    exit 1
  fi
done < <(find StarterApp -name '*.swift')

cp StarterApp/Localizable.xcstrings StarterApp/InfoPlist.xcstrings "$used"
# Adds the strings missing from the catalog and marks the ones the code no longer uses
xcrun xcstringstool sync "$used/Localizable.xcstrings" "${arguments[@]}"

problems=$(jq -r --argjson languages "$languages" -f scripts/untranslated.jq \
  "$used/Localizable.xcstrings" "$used/InfoPlist.xcstrings")
if [ -n "$problems" ]; then
  printf 'check-strings: fix StarterApp/*.xcstrings\n%s\n' "$problems" >&2
  exit 1
fi
