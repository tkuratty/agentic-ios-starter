#!/bin/bash
# Gives the project its names. Every value is checked before any file changes.
# The first run, right after creating the repository from the template:
#   scripts/rename.sh --project Kakeibo --name 'My Kakeibo' --bundle-id com.yourname.kakeibo [--min-ios 26.0]
# Later, to change the name on the Home Screen, the bundle ID or the oldest iOS:
#   scripts/rename.sh [--name ...] [--bundle-id ...] [--min-ios ...]
# --project is the internal name (Xcode project, folder, scheme). Users never see it, so it stays.
# Tests: scripts/test-rename.sh (only in the template)
set -euo pipefail
cd "$(dirname "$0")/.."

fail() {
  echo "rename: $1. Nothing was changed." >&2
  exit 1
}
setting() { sed -n "s/^$1 = //p" Config/App.xcconfig; }
# set_setting <key> <value>: the value is taken literally
set_setting() {
  KEY=$1 VALUE=$2 perl -pi -e 's/^\Q$ENV{KEY}\E = .*/$ENV{KEY} = $ENV{VALUE}/' Config/App.xcconfig
}

main() {
  local project='' name='' bundle='' minimum='' first=no current old file left
  while [ $# -gt 0 ]; do
    [ $# -ge 2 ] || fail "$1 needs a value"
    case "$1" in
      --project) project=$2 ;;
      --name) name=$2 ;;
      --bundle-id) bundle=$2 ;;
      --min-ios) minimum=$2 ;;
      *) fail "$1 is not an option" ;;
    esac
    shift 2
  done
  # The file, not the folder: Git leaves the folder where Finder has put a .DS_Store in it
  [ -f docs/template/README.md ] && first=yes
  current=$(scripts/project-name.sh) || fail 'it is not clear which Xcode project is the app'
  [ -d "$current" ] || fail "there is no folder $current for $current.xcodeproj"

  if [ $first = yes ]; then
    [ -n "$project" ] && [ -n "$name" ] && [ -n "$bundle" ] ||
      fail 'the first run needs --project, --name and --bundle-id'
    [[ $project =~ ^[A-Z][A-Za-z0-9]{1,29}$ ]] ||
      fail '--project must be 2 to 30 letters and digits, starting with a capital'
    case "$project" in
      App | AppCore | AppMain | Swift | SwiftUI | SwiftData | Foundation | UIKit | Testing | Config | docs)
        fail "--project cannot be $project, which is the name of something else" ;;
    esac
    for file in "$project" "$project.xcodeproj"; do
      [ ! -e "$file" ] || fail "$file already exists"
    done
    # Such as Build: Git would leave the whole app out
    ! git check-ignore -q "$project/file" || fail "--project cannot be $project, which .gitignore skips"
  else
    [ -z "$project" ] || fail '--project can be set only once, right after creating the repository'
    [ -n "$name$bundle$minimum" ] || fail 'give --name, --bundle-id or --min-ios'
  fi
  if [ -n "$name" ]; then
    [ "$(printf %s "$name" | jq -Rs length)" -le 30 ] ||
      fail '--name can have 30 characters, the limit of the App Store'
    # These characters mean something else in Config/App.xcconfig
    case "$name" in
      *[\$\"\;\{\}\\]* | *//* | *$'\n'* | ' '* | *' ')
        fail '--name cannot have $ " ; { } \ // or a space at its ends' ;;
    esac
    [ "$name" != 'Working Name' ] || fail '--name is still the name of the template'
  fi
  if [ -n "$bundle" ]; then
    [[ $bundle =~ ^[A-Za-z][A-Za-z0-9-]*(\.[A-Za-z0-9][A-Za-z0-9-]*)+$ ]] ||
      fail '--bundle-id must look like com.yourname.app, with letters, digits, hyphens and periods'
    case "$bundle" in com.example.*) fail '--bundle-id cannot start with com.example' ;; esac
  fi
  if [ -n "$minimum" ]; then
    [[ $minimum =~ ^[0-9]{2}\.[0-9]$ ]] && [ "${minimum%.*}" -ge 17 ] ||
      fail '--min-ios must be 17.0 or later, such as 26.0'
  fi

  old=$(setting INFOPLIST_KEY_CFBundleDisplayName)
  [ -z "$name" ] || set_setting INFOPLIST_KEY_CFBundleDisplayName "$name"
  [ -z "$bundle" ] || set_setting PRODUCT_BUNDLE_IDENTIFIER "$bundle"
  if [ -n "$minimum" ]; then
    set_setting IPHONEOS_DEPLOYMENT_TARGET "$minimum"
    MINIMUM=$minimum perl -pi -e 's/\.iOS\("[0-9.]+"\)/.iOS("$ENV{MINIMUM}")/' AppCore/Package.swift
  fi

  if [ $first = yes ]; then
    mv docs/template/README.md README.md
    mv LICENSE docs/LICENSE-template
    rm -r docs/template
    rm scripts/test-rename.sh
    mv "$current" "$project"
    mv "$current.xcodeproj" "$project.xcodeproj"
    mv "$project.xcodeproj/xcshareddata/xcschemes/$current.xcscheme" \
      "$project.xcodeproj/xcshareddata/xcschemes/$project.xcscheme"
    while IFS= read -r file; do
      OLD=$current NEW=$project perl -pi -e 's/\Q$ENV{OLD}\E/$ENV{NEW}/g' "$file"
    done < <(files_with "$current")
    while IFS= read -r file; do
      case "$file" in
        *.html) NAME=$(printf %s "$name" | escaped) ;;
        *) NAME=$name ;;
      esac
      NAME=$NAME perl -pi -e 's/\{APP_NAME\}/$ENV{NAME}/g' "$file"
    done < <(files_with '{APP_NAME}' | grep -v '^\./scripts/')
    swift format --in-place --recursive "$project"
    echo "rename: the project is $project. Next: scripts/check.sh"
  else
    echo 'rename: done. Next: scripts/check.sh'
    if [ -n "$name" ] && [ "$name" != "$old" ]; then
      # Only the texts for people: elsewhere the same letters can be the internal name
      left=$(grep -rlIF -e "$old" -e "$(printf %s "$old" | escaped)" \
        README.md docs/release/store docs/release/site || true)
      [ -z "$left" ] ||
        printf 'rename: these texts still have the old name "%s". Change them by hand:\n%s\n' "$old" "$left"
    fi
  fi
}

# As the web pages write it
escaped() { sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g'; }
# files_with <text>: the files of the project that contain it, without build products
files_with() {
  grep -rlIF --exclude-dir=.git --exclude-dir=build --exclude-dir=.build --exclude-dir=worktrees \
    -- "$1" . || true
}

main "$@"
