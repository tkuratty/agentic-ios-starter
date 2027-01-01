---
name: build-release
description: Makes a signed Release archive from main, checks it and guides the user through uploading it with Xcode. Use when a version is ready to upload, when an upload is refused, or when a build must be replaced.
---

# Build a release

## Start when

Stages 1 to 9 in `docs/STATUS.md` are 済: the app is registered in App Store Connect, the pages are public, and the device test is done. Steps 1 to 3 may change files: they go through a PR of their own. From step 4 on, you are on the newest main with no changes, and stay on that commit.

## Steps

1. Read again Apple's pages in `docs/release/checklist.md` that concern the build, and write today's date there.
2. Confirm the bundle ID with the user one last time. **It cannot change after this upload**, and it is public once the app is in the store: say so again if it contains the GitHub account name. Also confirm device requirements (`UIRequiredDeviceCapabilities`): later versions may only loosen them.
3. `MARKETING_VERSION` in `Config/App.xcconfig` equals the version in App Store Connect.
4. Run `scripts/check.sh`, `scripts/check-release.sh` and `scripts/check-store-text.sh --final`. All must pass.
5. The build number is the number of commits, so it always grows. The same number cannot be uploaded twice.

   ```bash
   xcodebuild -project StarterApp.xcodeproj -scheme StarterApp -configuration Release -destination 'generic/platform=iOS' -archivePath "$HOME/Library/Developer/Xcode/Archives/$(date +%F)/StarterApp $(git rev-list --count HEAD).xcarchive" CURRENT_PROJECT_VERSION=$(git rev-list --count HEAD) archive
   ```

   It needs `Config/Local.xcconfig` with the team, and may ask the user to unlock the keychain. If it stops with "No profiles", the user runs the app once on their iPhone from Xcode, which makes the profile. The other way is `-allowProvisioningUpdates`: it creates certificates and profiles in the user's account, so ask first.
6. Check the archive itself: `scripts/check-release.sh <archive>/Products/Applications/StarterApp.app`.
7. Tag the commit: `git tag build-<number>`. Push the tag after the user's yes.
8. Guide the user in Xcode, one step per message:
   1. Window → Organizer → Archives → choose it → **Validate App**
   2. **Distribute App → App Store Connect.** Not "TestFlight Internal Only": such a build can never go to the store.
9. When App Store Connect has processed it, the user chooses it under Build on the version page.

To replace a build that is in review, the user first removes the version from review. The wait starts again.

## Checkpoint

- `scripts/check-release.sh` ended with exit code 0 and printed the right name, bundle ID, version and build for the archive that was uploaded, with its commit.
- App Store Connect shows that build number. `docs/STATUS.md`, stage 10: 済.

## Left to the user

Signing in, the certificate, validating and uploading. An upload is not a submission: say so.
