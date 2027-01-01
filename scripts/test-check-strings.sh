#!/bin/bash
# Checks that scripts/untranslated.jq, the core of check-strings.sh, finds gaps and accepts plurals.
set -euo pipefail
cd "$(dirname "$0")"

expect() { # <expected output> <localizations as JSON> [extractionState]
  local output
  output=$(jq -nc --argjson all "$2" --arg state "${3:-manual}" \
    '{strings: {Key: {extractionState: $state, localizations: $all}}}' |
    jq -r --argjson languages '["ja","en"]' -f untranslated.jq)
  if [ "$output" != "$1" ]; then
    printf 'test-check-strings: expected "%s", got "%s" for %s\n' "$1" "$output" "$2" >&2
    exit 1
  fi
}
done='{"stringUnit":{"state":"translated","value":"x"}}'
new='{"stringUnit":{"state":"new","value":"x"}}'
expect '' "{\"ja\":$done,\"en\":$done}"
expect '' "{\"ja\":$done,\"en\":{\"variations\":{\"plural\":{\"one\":$done,\"other\":$done}}}}"
expect 'no en translation: Key' "{\"ja\":$done,\"en\":{\"variations\":{\"plural\":{\"one\":$new,\"other\":$done}}}}"
expect 'no en translation: Key' "{\"ja\":$done,\"en\":$new}"
expect 'no ja translation: Key' "{\"en\":$done}"
expect 'not used any more: Key' "{\"ja\":$done,\"en\":$done}" stale
echo 'test-check-strings: ok'
