#!/bin/bash
# Checks scripts/rename.sh on copies of this repository. rename.sh deletes this file on its first
# run, because an app that has its name cannot run the first run again.
set -euo pipefail
cd "$(dirname "$0")/.."
source=$PWD
root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT

fresh() {
  rm -rf "$root/copy"
  mkdir "$root/copy"
  git -C "$source" ls-files -co --exclude-standard -z | while IFS= read -r -d '' file; do
    [ ! -e "$source/$file" ] || printf '%s\0' "$file"
  done | tar -C "$source" --null -T - -cf - | tar -C "$root/copy" -xf -
  cd "$root/copy"
  git init -q
}
problem() {
  echo "test-rename: $1" >&2
  exit 1
}
state() { find . -type f -not -path './.git/*' -exec shasum {} + | sort; }
refused() { # <arguments of rename.sh>...
  local before
  before=$(state)
  if scripts/rename.sh "$@" >/dev/null 2>&1; then problem "expected a refusal for: $*"; fi
  [ "$before" = "$(state)" ] || problem "a refused run changed files: $*"
}
has() { grep -qF -- "$2" "$1" || problem "$1 does not have: $2"; }

fresh
refused
refused --project Tea --name Tea
refused --project tea --name Tea --bundle-id com.acme.tea
refused --project 'My Tea' --name Tea --bundle-id com.acme.tea
refused --project AppCore --name Tea --bundle-id com.acme.tea
refused --project Build --name Tea --bundle-id com.acme.tea
refused --project Tea --name "$(printf 'a%.0s' $(seq 31))" --bundle-id com.acme.tea
refused --project Tea --name 'Tea $(HOME)' --bundle-id com.acme.tea
refused --project Tea --name 'Tea // Time' --bundle-id com.acme.tea
refused --project Tea --name Tea --bundle-id tea
refused --project Tea --name Tea --bundle-id com.example.tea
refused --project Tea --name Tea --bundle-id com.acme.tea_time
refused --project Tea --name Tea --bundle-id com.acme.tea --min-ios 12.0
refused --project Tea --name Tea --bundle-id com.acme.tea --colour red
refused --project Tea --name Tea --bundle-id
mkdir Tea.xcodeproj
refused --project Tea --name Tea --bundle-id com.acme.tea
rmdir Tea.xcodeproj

scripts/rename.sh --project TeaTimer --name "お茶 & Leaf's 1/2" --bundle-id com.acme.tea-timer \
  --min-ios 18.0 >/dev/null
has Config/App.xcconfig "INFOPLIST_KEY_CFBundleDisplayName = お茶 & Leaf's 1/2"
has Config/App.xcconfig 'PRODUCT_BUNDLE_IDENTIFIER = com.acme.tea-timer'
has Config/App.xcconfig 'IPHONEOS_DEPLOYMENT_TARGET = 18.0'
has AppCore/Package.swift '.iOS("18.0")'
has docs/release/store/ja/name.txt "お茶 & Leaf's 1/2"
has docs/release/site/privacy/index.html "お茶 &amp; Leaf's 1/2"
[ -f TeaTimer.xcodeproj/xcshareddata/xcschemes/TeaTimer.xcscheme ] || problem 'the scheme was not renamed'
[ -f TeaTimer/AppMain.swift ] || problem 'the app folder was not renamed'
left=$(grep -rnIiE 'Starter ?App|agentic-ios-starter|Working Name|\{APP_NAME\}|com\.example\.workingname' . |
  grep -vE '^\./scripts/(rename|check-release|test-check-release)\.sh:' || true)
[ -z "$left" ] || problem "the template is still named in:
$left"
[ -z "$(find . -iname '*StarterApp*')" ] || problem 'a file still has the name of the template'
plutil -lint -s TeaTimer.xcodeproj/project.pbxproj
scripts/rules.sh
scripts/check-docs.sh >/dev/null

# What Git leaves of the old name where Xcode or a build has run must not confuse the next run
mkdir -p StarterApp StarterApp.xcodeproj/project.xcworkspace/xcuserdata docs/template
scripts/rules.sh
refused --project Coffee
refused
refused --bundle-id com.example.tea
scripts/rename.sh --name 'Tea Room' --bundle-id com.acme.room --min-ios 26.1 >"$root/output"
has Config/App.xcconfig 'INFOPLIST_KEY_CFBundleDisplayName = Tea Room'
has Config/App.xcconfig 'PRODUCT_BUNDLE_IDENTIFIER = com.acme.room'
has AppCore/Package.swift '.iOS("26.1")'
has "$root/output" docs/release/store/ja/name.txt
has "$root/output" docs/release/site/privacy/index.html
has "$root/output" README.md
if grep -v '^rename:' "$root/output" | grep -qE 'xcodeproj|scripts/'; then problem 'the list names files of the project'; fi
echo 'test-rename: ok'
