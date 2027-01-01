#!/bin/bash
# Checks that scripts/check-store-text.sh accepts text within the limits and reports the rest.
set -euo pipefail
check="$(cd "$(dirname "$0")" && pwd)/check-store-text.sh"
root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT
export VERSION=1.0

mkdir "$root/store" "$root/site" "$root/site/privacy" "$root/site/support"
for language in ja en-US; do
  mkdir "$root/store/$language"
  for field in name subtitle promotional_text keywords description; do
    echo 'some text' >"$root/store/$language/$field.txt"
  done
done
echo 'some text' >"$root/store/review_notes.txt"
echo '<p>text</p>' | tee "$root/site/privacy/index.html" >"$root/site/support/index.html"

repeat() { printf "%0.s$2" $(seq "$1"); }
run() { "$check" ${1:-} "$root/store" "$root/site" >/dev/null 2>&1; }

expect() { # <pass|fail> <file> <text> [option]
  local result=pass
  cp "$root/$2" "$root/saved"
  printf '%s\n' "$3" >"$root/$2"
  run "${4:-}" || result=fail
  mv "$root/saved" "$root/$2"
  if [ "$result" != "$1" ]; then
    echo "test-check-store-text: expected $1 for $2: $3" >&2
    exit 1
  fi
}
problem() {
  echo "test-check-store-text: $1" >&2
  exit 1
}

expect pass store/ja/subtitle.txt "$(repeat 30 写)"
expect fail store/ja/subtitle.txt "$(repeat 31 写)"
expect fail store/en-US/name.txt "$(repeat 31 a)"
expect fail store/en-US/promotional_text.txt "$(repeat 171 a)"
expect pass store/ja/keywords.txt "$(repeat 33 写)"
expect fail store/ja/keywords.txt "$(repeat 34 写)"
expect fail store/ja/keywords.txt '家計,メモ帳'
expect fail store/en-US/description.txt "$(repeat 4001 a)"
expect fail store/en-US/description.txt ''
expect fail store/review_notes.txt "$(repeat 1334 写)"
expect pass store/en-US/name.txt '{NAME}'
expect fail store/en-US/name.txt '{NAME}' --final
expect fail store/review_notes.txt '{STEPS}' --final
expect pass store/en-US/name.txt 'A Name' --final
expect pass site/privacy/index.html '<p>{DATE}</p>'
expect fail site/privacy/index.html '<p>{DATE}</p>' --final

VERSION=1.1 run && problem 'the second version must have the text for "What is New"'
for language in ja en-US; do echo 'New things' >"$root/store/$language/whats_new.txt"; done
VERSION=1.1 run || problem 'the second version has the text for "What is New"'
rm "$root/store/ja/description.txt"
run && problem 'a missing file must fail'
rm -r "$root/store/ja" "$root/store/en-US"
run && problem 'no language must fail'
echo 'test-check-store-text: ok'
