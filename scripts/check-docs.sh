#!/bin/bash
# The instructions stay short, complete and connected. Usage: scripts/check-docs.sh [root]
# - every skill has the frontmatter Claude Code reads and the four sections of a stage
# - AGENTS.md routes to every skill, and to no skill that does not exist
# - every relative link in a Markdown file leads to a file
# Tests: scripts/test-check-docs.sh
set -uo pipefail
cd "${1:-$(dirname "$0")/..}" || exit 2
failed=0
problem() {
  echo "check-docs: $1" >&2
  failed=1
}

for file in AGENTS.md CLAUDE.md; do
  [ -f "$file" ] || { problem "$file is missing"; continue; }
  # Every session loads both files
  [ "$(wc -l <"$file")" -le 120 ] || problem "$file has more than 120 lines: move detail to a skill"
done

skills=0
for folder in .claude/skills/*/; do
  [ -d "$folder" ] || continue
  skills=$((skills + 1))
  name=$(basename "$folder")
  file="${folder}SKILL.md"
  [ -f "$file" ] || { problem "$file is missing"; continue; }
  [ "$(sed -n 1p "$file")" = --- ] || problem "$file does not start with frontmatter"
  [ "$(sed -n 2p "$file")" = "name: $name" ] || problem "$file: line 2 must be \"name: $name\""
  description=$(sed -n '3s/^description: //p' "$file")
  [ -n "$description" ] || problem "$file: line 3 must be the description"
  # Claude Code cuts the listing at 1536 characters. Every session loads all of them, so less is better
  [ ${#description} -le 500 ] || problem "$file: the description has more than 500 characters"
  # Without quotes, YAML reads ": " and " #" as syntax and drops the description
  case "$description" in *': '* | *' #'*) problem "$file: no \": \" or \" #\" in the description" ;; esac
  [ "$(sed -n 4p "$file")" = --- ] || problem "$file: line 4 must close the frontmatter"
  [ "$(wc -l <"$file")" -le 150 ] || problem "$file has more than 150 lines: split it"
  for section in 'Start when' 'Steps' 'Checkpoint' 'Left to the user'; do
    grep -qx "## $section" "$file" || problem "$file has no section \"$section\""
  done
  grep -qE "^\|.*\`$name\`" AGENTS.md || problem "AGENTS.md does not route to the skill $name"
done
[ $skills -gt 0 ] || problem 'there is no skill in .claude/skills'

# The routing table of AGENTS.md, and mentions such as "the `name` skill" anywhere
while IFS= read -r name; do
  [ -d ".claude/skills/$name" ] || problem "the skill $name is named but does not exist"
done < <({
  sed -n '/^## Which skill/,/^## [^W]/p' AGENTS.md | grep -E '^\|' | grep -oE '`[a-z][a-z-]+`'
  grep -rhoE --include='*.md' '`[a-z][a-z-]+` skill' .claude/skills .claude/agents AGENTS.md docs
} 2>/dev/null | grep -oE '`[^`]+`' | tr -d '`' | sort -u)

while IFS= read -r file; do
  while IFS= read -r link; do
    case "$link" in '' | http://* | https://* | mailto:* | '#'* | '{'*) continue ;; esac
    link=${link%%#*}
    [ -e "$(dirname "$file")/$link" ] || problem "$file links to $link, which does not exist"
  done < <(grep -oE '\]\([^) ]+\)' "$file" | sed 's/^](//; s/)$//')
done < <(find . -name '*.md' -not -path './.git/*' -not -path '*/.build/*' -not -path './build/*' \
  -not -path './.claude/worktrees/*' -not -path './docs/template/*')

[ $failed -eq 0 ] && echo 'check-docs: ok'
exit $failed
