#!/bin/bash
# Takes pictures of the first screen in every language, light, dark and with very large text, in a
# simulator that it makes and deletes. Usage: scripts/look.sh [app arguments]...
#   DEVICE='iPhone 18 Pro Max' scripts/look.sh   another iPhone (a name from: xcrun simctl list devicetypes)
#   KEEP=yes scripts/look.sh                     leaves the simulator, to open the other screens
# The pictures go to build/looks/<iPhone>/. Look at every one: the script cannot judge them.
set -euo pipefail
cd "$(dirname "$0")/.."

type=${DEVICE:-iPhone 17}
# Not a simulator of the user, and not that of another worktree, which may run this at the same time
name="StarterApp $type $(printf %s "$PWD" | cksum | cut -d' ' -f1)"
bundle=$(sed -n 's/^PRODUCT_BUNDLE_IDENTIFIER = //p' Config/App.xcconfig)
pictures="build/looks/$type"

udid=$(xcrun simctl list devices available -j |
  jq -r --arg name "$name" '[.devices[][] | select(.name == $name)][0].udid // empty')
[ -n "$udid" ] || udid=$(xcrun simctl create "$name" "$type")
state=$(xcrun simctl list devices -j | jq -r --arg id "$udid" '.devices[][] | select(.udid == $id).state')
finish() {
  xcrun simctl ui "$udid" appearance light || true
  xcrun simctl ui "$udid" content_size large || true
  if [ "${KEEP:-no}" = yes ]; then
    echo "look: the simulator $udid is still on. When done: xcrun simctl delete $udid"
  else
    xcrun simctl shutdown "$udid" || true
    xcrun simctl delete "$udid"
  fi
}
[ "$state" = Booted ] || xcrun simctl boot "$udid"
trap finish EXIT
# The simulator starts while the app builds
xcrun simctl bootstatus "$udid" >/dev/null &
booting=$!
xcodebuild -project StarterApp.xcodeproj -scheme StarterApp \
  -destination 'generic/platform=iOS Simulator' -derivedDataPath build -quiet build
wait $booting
xcrun simctl install "$udid" build/Build/Products/Debug-iphonesimulator/StarterApp.app

rm -rf "$pictures"
mkdir -p "$pictures"
for language in $(scripts/languages.sh); do
  for look in light dark large-text; do
    case $look in
      light) appearance=light size=large ;;
      dark) appearance=dark size=large ;;
      large-text) appearance=light size=accessibility-extra-extra-extra-large ;;
    esac
    xcrun simctl ui "$udid" appearance $appearance
    xcrun simctl ui "$udid" content_size $size
    xcrun simctl launch --terminate-running-process "$udid" "$bundle" \
      -AppleLanguages "($language)" "$@" >/dev/null
    sleep 3
    xcrun simctl io "$udid" screenshot "$pictures/$language-$look.png" 2>/dev/null
  done
done
echo "look: $(ls "$pictures" | wc -l | tr -d ' ') pictures in $pictures"
