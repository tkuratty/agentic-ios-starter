#!/bin/bash
# The project's own rules, as text searches. Usage: scripts/rules.sh [root]
# Tests: scripts/test-rules.sh. The IDs are in docs/DESIGN.md and docs/SECURITY.md.
set -uo pipefail
scripts=$(cd "$(dirname "$0")" >/dev/null && pwd)
cd "${1:-$(dirname "$0")/..}" || exit 2
failed=0
problem() {
  printf '%s\n\n' "$1" >&2
  failed=1
}

# Lines that are only a comment may name what the code may not do
comment='^[^:]+:[0-9]+:[[:space:]]*//'
# forbid <message> <extended regex> <path>...
forbid() {
  local message=$1 pattern=$2 hits status
  shift 2
  hits=$(grep -rnE --include='*.swift' "$pattern" "$@")
  status=$?
  if [ $status -eq 0 ]; then
    hits=$(grep -vE "$comment" <<<"$hits")
    [ -n "$hits" ] || return 0
  fi
  if [ $status -gt 1 ]; then
    problem "rules: could not search $*"
  elif [ $status -eq 0 ]; then
    problem "$message
$hits"
  fi
}

app=$("$scripts/project-name.sh" "$PWD") || exit 2
core=AppCore/Sources
shipped=("$app" "$core")
# grep on macOS does not report a missing folder, so a renamed one would pass unchecked
for folder in "${shipped[@]}" Config; do
  if [ ! -d "$folder" ]; then
    echo "rules: $folder is missing" >&2
    exit 2
  fi
done
choice() { sed -n "s/^$1=//p" Config/project.conf; }
for name in NETWORK COLLECTS_DATA PACKAGES; do
  case "$(choice $name)" in yes | no) ;; *) problem "Config/project.conf: $name must be yes or no." ;; esac
done

imports=$(grep -rnE --include='*.swift' '^[^"/]*\bimport ' "$core" | grep -vE 'import (Foundation|CoreGraphics)$')
[ -z "$imports" ] || problem "D1: AppCore is pure. Import only Foundation and CoreGraphics.
$imports"
forbid 'D2: take the date and random values as arguments in AppCore.' \
  '\bDate(\.init)?\(\)|\bDate\.now|timeIntervalSinceNow|= *\.now\b|\bUUID(\.init)?\(\)|RandomNumberGenerator|\.random\(|\.shuffled\(|\.randomElement\(' "$core"
forbid 'T4: the app writes nothing to the log.' \
  '\b(print|debugPrint|dump|NSLog|os_log)\(|\bLogger(\.init)?\(' "${shipped[@]}"
comment='^$' forbid 'T2: a key or token does not belong in the app. Everyone who installs it can read it.' \
  'BEGIN [A-Z ]*PRIVATE KEY|\b(sk|pk|rk)[-_](live|ant|proj)|\bAKIA[0-9A-Z]{16}|\bAIza[0-9A-Za-z_-]{30}|\bgh[pousr]_[0-9A-Za-z]{30}' \
  "${shipped[@]}"
forbid 'T3: use https. An http address can be read and changed on the way.' \
  '"http://' "${shipped[@]}"

if [ "$(choice NETWORK)" = no ]; then
  forbid 'T3: Config/project.conf says that the app does not use the network.' \
    'URLSession|URLRequest|NSURLConnection|NWConnection|import (Network|WebKit|CloudKit|SafariServices)|WKWebView|NSUbiquitousKeyValueStore|SFSafariViewController|AsyncImage|PrivateCloudCompute' \
    "${shipped[@]}"
  addresses=$(grep -rniE --include='*.swift' 'https?:' "${shipped[@]}" |
    grep -vE "$comment|^$app/PublicPage\.swift:")
  [ -z "$addresses" ] || problem "T3: the only addresses in the app are the two in $app/PublicPage.swift.
$addresses"
fi
# The two public pages carry nothing about the user, whatever NETWORK says
line='^[^:]+:[0-9]+: *case \.(privacyPolicy|support): URL\(string: "https://[A-Za-z0-9./_-]+"\)!$'
addresses=$(grep -nE 'URL\(|https?:' "$app/PublicPage.swift" /dev/null 2>/dev/null |
  grep -vE "$comment|$line")
[ -z "$addresses" ] || problem "T3: PublicPage.swift holds two fixed addresses and nothing else.
$addresses"

# declared <category> <extended regex>: Apple refuses an upload that uses one of these APIs without a
# reason in the privacy manifest. The lists are in Apple's page for NSPrivacyAccessedAPIType.
declared() {
  grep -qs "NSPrivacyAccessedAPICategory$1<" "$app/PrivacyInfo.xcprivacy" ||
    forbid "T5: add $1 with its reason to $app/PrivacyInfo.xcprivacy." "$2" "${shipped[@]}"
}
declared UserDefaults '\bUserDefaults\b|@AppStorage'
declared FileTimestamp \
  '[cC]reationDateKey\b|[mM]odificationDateKey\b|\b(contentM|fileM)odificationDate\b|\[ *(FileAttributeKey)?\.(creation|modification)Date\b|\bf?getattrlist|\b[fl]?stat(at)?\('
declared SystemBootTime '\bsystemUptime\b|\bmach_absolute_time\b'
declared DiskSpace \
  '\bvolume(Available|Total)Capacity|\[ *(FileAttributeKey)?\.system(Free)?Size\b|\bf?statv?fs\('
declared ActiveKeyboards '\bactiveInputModes\b'

if [ "$(choice PACKAGES)" = no ]; then
  packages=$(grep -nE '\b(url|id): *"|XCRemoteSwiftPackageReference' \
    AppCore/Package.swift "$app.xcodeproj/project.pbxproj")
  [ -z "$packages" ] || problem "T10: Config/project.conf says that the app has no external package.
$packages"
fi

# Config/App.xcconfig is the only place for these. Xcode writes its own copy when someone edits them
# in Build Settings, and that copy wins
copies=$(grep -nE '(INFOPLIST_KEY_CFBundleDisplayName|PRODUCT_BUNDLE_IDENTIFIER|IPHONEOS_DEPLOYMENT_TARGET|MARKETING_VERSION|CURRENT_PROJECT_VERSION|DEVELOPMENT_TEAM)"? = ' \
  "$app.xcodeproj/project.pbxproj")
[ -z "$copies" ] || problem "D6: set these in Config/App.xcconfig, not in the Xcode project (the team: nowhere).
$copies"
minimum=$(sed -n 's/^IPHONEOS_DEPLOYMENT_TARGET = //p' Config/App.xcconfig)
grep -qF ".iOS(\"$minimum\")" AppCore/Package.swift ||
  problem "D6: AppCore/Package.swift and Config/App.xcconfig name different oldest versions of iOS."

exit $failed
