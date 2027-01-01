#!/bin/bash
# The internal name of the project: its Xcode project, app folder and scheme have it.
# Usage: scripts/project-name.sh [root]
# After a rename, Git leaves the folders of the old name where they hold files it ignores, such as
# the window positions of Xcode. Only a folder with a project file in it counts.
set -euo pipefail
cd "${1:-$(dirname "$0")/..}" >/dev/null
names=()
for file in ./*.xcodeproj/project.pbxproj; do
  [ -f "$file" ] && names+=("$(basename "$(dirname "$file")" .xcodeproj)")
done
if [ ${#names[@]} -ne 1 ]; then
  echo "project-name: expected one Xcode project, found ${#names[@]}: ${names[*]:-none}" >&2
  exit 1
fi
echo "${names[0]}"
