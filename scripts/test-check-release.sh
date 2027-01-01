#!/bin/bash
# Checks that scripts/check-release.sh accepts a complete app and reports each kind of gap.
set -euo pipefail
check="$(cd "$(dirname "$0")" && pwd)/check-release.sh"
root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT
app="$root/Test.app"
export TODAY=20270101

complete_app() {
  rm -rf "$app" "$root/docs" "$root/Config" "$root/Test.xcodeproj"
  mkdir -p "$app" "$root/docs/release/icon" "$root/Config" "$root/Test.xcodeproj"
  echo '<svg/>' >"$root/docs/release/icon/light.svg"
  echo 'COLLECTS_DATA=no' >"$root/Config/project.conf"
  printf 'knownRegions = (\n\tja,\n\tBase,\n\t"zh-Hans",\n);\n' >"$root/Test.xcodeproj/project.pbxproj"
  plutil -create xml1 "$app/Info.plist"
  plutil -insert CFBundleIcons -json '{"CFBundlePrimaryIcon":{"CFBundleIconName":"AppIcon"}}' \
    "$app/Info.plist"
  plutil -insert CFBundleDisplayName -string 'A Name' "$app/Info.plist"
  plutil -insert CFBundleExecutable -string Test "$app/Info.plist"
  echo 'https://example.com/support' >"$app/Test"
  plutil -insert CFBundleIdentifier -string com.acme.app "$app/Info.plist"
  plutil -insert ITSAppUsesNonExemptEncryption -bool NO "$app/Info.plist"
  plutil -insert DTSDKName -string iphoneos26.4 "$app/Info.plist"
  plutil -insert NSCameraUsageDescription -string Reason "$app/Info.plist"
  local language
  for language in ja zh-Hans; do
    mkdir "$app/$language.lproj"
    plutil -create binary1 "$app/$language.lproj/InfoPlist.strings"
    plutil -insert NSCameraUsageDescription -string Reason "$app/$language.lproj/InfoPlist.strings"
  done
  plutil -create xml1 "$app/PrivacyInfo.xcprivacy"
  plutil -insert NSPrivacyTracking -bool NO "$app/PrivacyInfo.xcprivacy"
  plutil -insert NSPrivacyCollectedDataTypes -json '[]' "$app/PrivacyInfo.xcprivacy"
}

expect() { # <message, or nothing for a pass> <command that changes the complete app>...
  local message=$1 output status=0
  shift
  complete_app
  "$@"
  output=$("$check" "$app" "$root" 2>&1) || status=$?
  if [ -z "$message" ]; then
    [ $status -eq 0 ] && return
  elif [ $status -ne 0 ] && [ "$(grep -c '^check-release: ' <<<"$output")" = 1 ] &&
    grep -qF "$message" <<<"$output"; then
    return
  fi
  printf 'test-check-release: after "%s" expected "%s", got status %s:\n%s\n' \
    "$*" "${message:-a pass}" "$status" "$output" >&2
  exit 1
}
write() { echo "$2" >"$1"; }
collecting() {
  echo 'COLLECTS_DATA=yes' >"$root/Config/project.conf"
  plutil -replace NSPrivacyCollectedDataTypes -json "$1" "$app/PrivacyInfo.xcprivacy"
}

info="$app/Info.plist"
privacy="$app/PrivacyInfo.xcprivacy"
expect '' true
expect 'no icon' plutil -remove CFBundleIcons "$info"
expect 'placeholder' write "$root/docs/release/icon/dark.svg" '<!-- placeholder: x -->'
expect 'working name' plutil -replace CFBundleDisplayName -string 'Working Name' "$info"
expect 'working name' plutil -remove CFBundleDisplayName "$info"
expect 'bundle identifier' plutil -replace CFBundleIdentifier -string com.example.workingname "$info"
expect 'NonExemptEncryption' plutil -remove ITSAppUsesNonExemptEncryption "$info"
expect 'NonExemptEncryption' plutil -replace ITSAppUsesNonExemptEncryption -bool YES "$info"
expect 'iOS 26 SDK' plutil -replace DTSDKName -string iphoneos18.5 "$info"
TODAY=20270401 expect 'iOS 27 SDK' true
TODAY=20270401 expect '' plutil -replace DTSDKName -string iphoneos27.3 "$info"
expect 'no program' rm "$app/Test"
expect 'published pages' write "$app/Test" 'https://example.invalid/support/'
expect 'NSCameraUsageDescription is missing in zh-Hans' rm "$app/zh-Hans.lproj/InfoPlist.strings"
expect 'no privacy manifest' rm "$privacy"
expect 'no tracking' plutil -replace NSPrivacyTracking -bool YES "$privacy"
expect 'lists collected data' plutil -replace NSPrivacyCollectedDataTypes -json '[{}]' "$privacy"
expect 'lists none' collecting '[]'
expect '' collecting '[{}]'
expect 'no app' rm -r "$app"
echo 'test-check-release: ok'
