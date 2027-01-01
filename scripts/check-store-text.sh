#!/bin/bash
# The store text fits the limits of App Store Connect (docs/release/checklist.md has the sources).
# Usage: scripts/check-store-text.sh [--final] [folder] [folder of the web pages].
# --final also refuses placeholders, in the web pages too. VERSION overrides the version of the app.
# Tests: scripts/test-check-store-text.sh
set -uo pipefail
cd "$(dirname "$0")/.."
final=no
if [ "${1:-}" = --final ]; then
  final=yes
  shift
fi
folder=${1:-docs/release/store}
pages=${2:-docs/release/site}
version=${VERSION:-$(sed -n 's/^MARKETING_VERSION = //p' Config/App.xcconfig)}
failed=0
problem() {
  echo "check-store-text: $1" >&2
  failed=1
}

# within <file> <most> <length|utf8bytelength>
within() {
  local used
  if ! grep -qs '[^[:space:]]' "$1"; then
    problem "$1 is missing or empty"
    return
  fi
  used=$(jq -Rs "rtrimstr(\"\\n\") | $3" "$1")
  [ "$used" -le "$2" ] || problem "$1 is $used long, and the limit is $2"
  if [ $final = yes ] && grep -q '[{}]' "$1"; then
    problem "$1 still has a placeholder"
  fi
}

languages=0
for language in "$folder"/*/; do
  [ -d "$language" ] || continue
  languages=$((languages + 1))
  language=${language%/}
  within "$language/name.txt" 30 length
  within "$language/subtitle.txt" 30 length
  within "$language/promotional_text.txt" 170 length
  within "$language/description.txt" 4000 length
  # Keywords are limited in bytes: a Japanese character takes three
  within "$language/keywords.txt" 100 utf8bytelength
  short=$(jq -Rrs 'rtrimstr("\n") | split(",")[] | select(length < 3)' \
    "$language/keywords.txt" 2>/dev/null)
  [ -z "$short" ] || problem "$language has keywords of less than three characters: $short"
  # The first version has no "What's New", and every later one needs it
  if [ -e "$language/whats_new.txt" ]; then
    within "$language/whats_new.txt" 4000 length
  elif [ "$version" != 1.0 ]; then
    problem "$language/whats_new.txt is missing, and version $version needs it"
  fi
done
[ $languages -gt 0 ] || problem "there is no language in $folder"
within "$folder/review_notes.txt" 4000 utf8bytelength

if [ $final = yes ]; then
  for page in privacy support; do
    [ -f "$pages/$page/index.html" ] || problem "there is no $page page in $pages"
  done
  while IFS= read -r page; do
    [ -z "$page" ] || problem "$page still has a placeholder"
  done <<<"$(grep -rlE --include='*.html' '[{}]' "$pages" 2>/dev/null)"
fi

[ $failed -eq 0 ] && echo 'check-store-text: ok'
exit $failed
