#!/bin/bash
# Checks that scripts/check-docs.sh accepts complete instructions and reports each kind of gap.
set -euo pipefail
check="$(cd "$(dirname "$0")" && pwd)/check-docs.sh"
root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT
skill="$root/.claude/skills/bake/SKILL.md"

complete() {
  rm -rf "$root/.claude" "$root/docs"
  mkdir -p "$root/.claude/skills/bake" "$root/docs"
  printf '## Which skill\n\n| Work | Skill |\n|---|---|\n| Baking | `bake` |\n\n## Language\n' >"$root/AGENTS.md"
  echo '@AGENTS.md' >"$root/CLAUDE.md"
  echo 'See [the rules](../AGENTS.md#language) and [Apple](https://developer.apple.com/).' >"$root/docs/A.md"
  printf -- '---\nname: bake\ndescription: Bakes bread.\n---\n\n## Start when\n\n## Steps\n\n## Checkpoint\n\n## Left to the user\n' >"$skill"
}
expect() { # <message, or nothing for a pass> <command that changes the complete instructions>...
  local message=$1 output status=0
  shift
  complete
  "$@"
  output=$("$check" "$root" 2>&1) || status=$?
  if [ -z "$message" ]; then
    [ $status -eq 0 ] && return
  elif [ $status -ne 0 ] && grep -qF -- "$message" <<<"$output"; then
    return
  fi
  printf 'test-check-docs: after "%s" expected "%s", got status %s:\n%s\n' \
    "$*" "${message:-a pass}" "$status" "$output" >&2
  exit 1
}
change() { perl -pi -e "$1" "$2"; }
add() { echo "$2" >>"$1"; }
lines() { printf "text\n%.0s" $(seq "$2") >>"$1"; }

expect '' true
expect 'CLAUDE.md is missing' rm "$root/CLAUDE.md"
expect 'more than 120 lines' lines "$root/AGENTS.md" 120
expect 'SKILL.md is missing' rm "$skill"
expect 'does not start' change 's/^---$// if $. == 1' "$skill"
expect 'line 2' change 's/^name: bake/name: cook/' "$skill"
expect 'line 3' change 's/^description: .*/description: /' "$skill"
expect 'no ": "' change 's/Bakes bread/Bakes: bread/' "$skill"
expect 'more than 500' change 's/Bakes bread/"a" x 501/e' "$skill"
expect 'no section "Checkpoint"' change 's/^## Checkpoint/## Check/' "$skill"
expect 'more than 150 lines' lines "$skill" 150
expect 'does not route' change 's/`bake`/-/' "$root/AGENTS.md"
expect 'skill fry is named' change 's/`bake`/`bake`, `fry`/' "$root/AGENTS.md"
expect 'skill fry is named' add "$skill" 'Then use the `fry` skill.'
expect 'links to b.md' add "$root/docs/A.md" '[b](b.md)'
expect 'there is no skill' rm -r "$root/.claude"
echo 'test-check-docs: ok'
