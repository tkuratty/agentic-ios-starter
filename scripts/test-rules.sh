#!/bin/bash
# Checks that scripts/rules.sh reports each kind of violation and accepts clean code.
set -euo pipefail
rules="$(cd "$(dirname "$0")" && pwd)/rules.sh"
root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT
core="$root/AppCore/Sources/AppCore"
app="$root/Test"
conf="$root/Config/project.conf"
mkdir -p "$core" "$app" "$root/Config" "$root/Test.xcodeproj"
printf 'NETWORK=no\nCOLLECTS_DATA=no\nPACKAGES=no\n' >"$conf"
echo 'IPHONEOS_DEPLOYMENT_TARGET = 26.0' >"$root/Config/App.xcconfig"
echo 'platforms: [.iOS("26.0")]' >"$root/AppCore/Package.swift"
echo 'SWIFT_VERSION = 6.0;' >"$root/Test.xcodeproj/project.pbxproj"
pages='    case .support: URL(string: "https://example.invalid/support/")!'
echo "$pages" >"$app/PublicPage.swift"

expect() { # <pass|fail> <file> <content>. The file gets its old content back
  local result=pass
  [ ! -e "$2" ] || cp "$2" "$root/saved"
  printf '%s\n' "$3" >"$2"
  "$rules" "$root" >/dev/null 2>&1 || result=fail
  rm "$2"
  [ ! -e "$root/saved" ] || mv "$root/saved" "$2"
  if [ "$result" != "$1" ]; then
    echo "test-rules: expected $1 for: $3" >&2
    exit 1
  fi
}

expect pass "$core/A.swift" 'import Foundation'
# What Git leaves of the old name after a rename is not the project. Everything else still counts
mkdir -p "$root/Old" "$root/Old.xcodeproj/xcuserdata"
expect pass "$app/A.swift" 'import SwiftUI'
expect fail "$app/A.swift" 'print(text)'
expect fail "$root/Old.xcodeproj/project.pbxproj" 'SWIFT_VERSION = 6.0;'
for needed in "$app" "$root/Test.xcodeproj/project.pbxproj"; do
  mv "$needed" "$root/away"
  expect fail "$core/A.swift" 'import Foundation'
  mv "$root/away" "$needed"
done
rm -r "$root/Old" "$root/Old.xcodeproj"
expect fail "$core/A.swift" 'import SwiftUI'
expect fail "$core/A.swift" 'public import UIKit'
expect fail "$core/A.swift" 'let now = Date()'
expect fail "$core/A.swift" 'let now = Date.now'
expect fail "$core/A.swift" 'let x = Int.random(in: 0...1)'
expect fail "$core/A.swift" 'let later = Date(timeIntervalSinceNow: 60)'
expect fail "$core/A.swift" 'let now: Date = .now'
expect fail "$core/A.swift" 'let id = UUID()'
expect pass "$core/A.swift" '  // Date() is not used here. See https://developer.apple.com/documentation/'
expect pass "$app/A.swift" 'import SwiftUI'
expect pass "$app/A.swift" 'let now = Date()'
expect pass "$app/A.swift" 'let fingerprint = 1'
expect fail "$app/A.swift" 'print(text)'
expect fail "$app/A.swift" 'Logger.init(subsystem: name, category: name)'
expect fail "$app/A.swift" 'let key = "sk-ant-abc"'
expect fail "$app/A.swift" '// the key is sk-ant-abc'
expect fail "$app/A.swift" '-----BEGIN PRIVATE KEY-----'
expect pass "$app/A.swift" 'let task_live = risk_level'

expect fail "$app/A.swift" 'URLSession.shared'
expect fail "$app/A.swift" 'let page = "https://example.com"'
expect fail "$app/A.swift" 'import WebKit'
expect fail "$app/A.swift" 'NSUbiquitousKeyValueStore.default'
printf 'NETWORK=yes\nCOLLECTS_DATA=no\nPACKAGES=no\n' >"$conf"
expect pass "$app/A.swift" 'URLSession.shared'
expect pass "$app/A.swift" 'let page = "https://example.com"'
expect fail "$app/A.swift" 'let page = "http://example.com"'
expect fail "$app/PublicPage.swift" '    case .support: URL(string: "https://example.com/?id=\(user)")!'
printf 'NETWORK=no\nCOLLECTS_DATA=no\nPACKAGES=no\n' >"$conf"
expect fail "$conf" 'NETWORK=no'
expect fail "$conf" "$(printf 'NETWORK=maybe\nCOLLECTS_DATA=no\nPACKAGES=no')"
expect fail "$app/PublicPage.swift" '    case .support: URL(string: "https://example.com/?text=\(text)")!'
expect fail "$app/PublicPage.swift" '    case .other: URL(string: "https://example.com/")!'
expect fail "$app/PublicPage.swift" 'let page = "https://example.com"'

expect fail "$app/A.swift" 'UserDefaults.standard.string(forKey: key)'
expect fail "$app/A.swift" '@AppStorage(key) private var speed = 1'
expect fail "$app/A.swift" 'let date = values.contentModificationDate'
expect fail "$app/A.swift" 'let keys: Set<URLResourceKey> = [.creationDateKey]'
expect fail "$app/A.swift" 'attributes[.modificationDate]'
expect fail "$app/A.swift" 'attributes[FileAttributeKey.creationDate]'
expect fail "$app/A.swift" 'attributes[FileAttributeKey.systemFreeSize]'
expect pass "$core/A.swift" 'struct Plant { let creationDate: Date; let modificationDate: Date }'
expect fail "$app/A.swift" 'ProcessInfo.processInfo.systemUptime'
expect fail "$app/A.swift" 'values.volumeAvailableCapacityForImportantUsage'
expect fail "$app/A.swift" 'UITextInputMode.activeInputModes'
echo '<string>NSPrivacyAccessedAPICategoryUserDefaults</string>' >"$app/PrivacyInfo.xcprivacy"
expect pass "$app/A.swift" 'UserDefaults.standard.string(forKey: key)'

expect fail "$root/Test.xcodeproj/project.pbxproj" 'MARKETING_VERSION = 1.0;'
expect fail "$root/Test.xcodeproj/project.pbxproj" 'DEVELOPMENT_TEAM = ABCDE12345;'
expect fail "$root/AppCore/Package.swift" 'platforms: [.iOS("18.0")]'
package='platforms: [.iOS("26.0")], dependencies: [.package(url: "https://example.com/x", from: "1.0.0")]'
expect fail "$root/AppCore/Package.swift" "$package"
expect pass "$root/AppCore/Package.swift" 'platforms: [.iOS("26.0")], dependencies: [.package(path: "../Other")]'
printf 'NETWORK=no\nCOLLECTS_DATA=no\nPACKAGES=yes\n' >"$conf"
expect pass "$root/AppCore/Package.swift" "$package"

mv "$app" "$root/Renamed"
if "$rules" "$root" >/dev/null 2>&1; then
  echo 'test-rules: a missing source folder must fail' >&2
  exit 1
fi
echo 'test-rules: ok'
