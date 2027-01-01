#!/bin/bash
# What a version for the App Store needs in the built app. Run it before every upload.
# Usage: scripts/check-release.sh [built .app] [root of the repository].
# Without an app, it builds an unsigned Release archive.
# Tests: scripts/test-check-release.sh. The reasons and links are in docs/release/checklist.md.
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd)
app=${1:-}
[ -z "$app" ] || [ ! -d "$app" ] || app=$(cd "$app" && pwd)
cd "${2:-$here/..}" || exit 2

if [ -z "$app" ]; then
  work=$(mktemp -d)
  trap 'rm -rf "$work"' EXIT
  # Static analysis runs in the same build. Nothing is signed or uploaded.
  if ! xcodebuild -project StarterApp.xcodeproj -scheme StarterApp -configuration Release \
    -destination 'generic/platform=iOS' -derivedDataPath "$work/build" \
    -archivePath "$work/app.xcarchive" -quiet \
    CODE_SIGNING_ALLOWED=NO RUN_CLANG_STATIC_ANALYZER=YES archive; then
    echo 'check-release: the Release archive failed' >&2
    exit 1
  fi
  app="$work/app.xcarchive/Products/Applications/StarterApp.app"
fi
if [ ! -f "$app/Info.plist" ]; then
  echo "check-release: there is no app at $app" >&2
  exit 2
fi

failed=0
problem() {
  echo "check-release: $1" >&2
  failed=1
}
# Prints the value at a key path of a property list, or nothing
value() { plutil -extract "$2" raw -o - "$1" 2>/dev/null || true; }

info="$app/Info.plist"
[ -n "$(value "$info" CFBundleIcons.CFBundlePrimaryIcon.CFBundleIconName)" ] ||
  problem 'the app has no icon'
if grep -qs 'placeholder:' docs/release/icon/*.svg; then
  problem 'the icon is still the placeholder (docs/release/icon)'
fi
name=$(value "$info" CFBundleDisplayName)
[ -n "$name" ] && [ "$name" != 'Working Name' ] ||
  problem 'the name on the Home Screen is still the working name (scripts/rename.sh --name)'
case "$(value "$info" CFBundleIdentifier)" in
  '' | com.example.*)
    problem 'the bundle identifier is not decided, and it cannot change after an upload' ;;
esac
[ "$(value "$info" ITSAppUsesNonExemptEncryption)" = false ] ||
  problem 'ITSAppUsesNonExemptEncryption is not NO'

# Uploads need the iOS 26 SDK, and from April 2027 the iOS 27 SDK. Apple's page gives no day
needed=26
[ "${TODAY:-$(date +%Y%m%d)}" -lt 20270401 ] || needed=27
sdk=$(value "$info" DTSDKName | tr -cd '0-9.')
[ "${sdk%%.*}" -ge $needed ] 2>/dev/null ||
  problem "the app is not built with the iOS $needed SDK or later, which uploads need"

program="$app/$(value "$info" CFBundleExecutable)"
if [ ! -f "$program" ]; then
  problem 'the app has no program'
elif grep -qaF '.invalid/' "$program"; then
  problem 'the links in the app do not lead to the published pages (PublicPage.swift)'
fi

# Every permission the app asks for has its reason in every language
for key in $(plutil -convert json -o - "$info" | jq -r 'keys[] | select(test("^NS.*UsageDescription$"))'); do
  for language in $("$here/languages.sh" "$PWD"); do
    [ -n "$(value "$app/$language.lproj/InfoPlist.strings" "$key")" ] ||
      problem "$key is missing in $language (InfoPlist.xcstrings)"
  done
done

privacy="$app/PrivacyInfo.xcprivacy"
collects=$(sed -n 's/^COLLECTS_DATA=//p' Config/project.conf)
if [ ! -f "$privacy" ]; then
  problem 'the app has no privacy manifest'
else
  # Tracking needs a permission dialog and other answers: decide it in an ADR, then change this check
  [ "$(value "$privacy" NSPrivacyTracking)" = false ] ||
    problem 'the privacy manifest does not say that there is no tracking'
  types=$(value "$privacy" NSPrivacyCollectedDataTypes)
  case "$collects:${types:-none}" in
    no:0 | yes:[1-9]*) ;;
    no:*) problem 'the privacy manifest lists collected data, but Config/project.conf says there is none' ;;
    *) problem 'Config/project.conf says that data is collected, but the privacy manifest lists none' ;;
  esac
fi

[ $failed -eq 0 ] && echo "check-release: ok ($name, $(value "$info" CFBundleIdentifier), \
$(value "$info" CFBundleShortVersionString) ($(value "$info" CFBundleVersion)))"
exit $failed
