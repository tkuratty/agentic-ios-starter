---
name: set-up-project
description: First setup of a repository created from the template. Runs scripts/rename.sh, proves the build and records the choices. Use when the app folder still has the template's name, when check-release says the name or bundle ID is not decided, or when the name, bundle ID or minimum iOS changes later.
---

# Set up the project

## Start when

`docs/PRODUCT.md` has a decided brief (stage 1). The display name and the bundle ID may still be provisional.

## Steps

1. Check the Mac: `xcodebuild -version` (Xcode 26 or later, from April 2027 the iOS 27 SDK), `xcrun simctl list runtimes` (an iOS runtime), `jq --version`, `gh auth status`. If something is missing, tell the user what to install.
2. Check `git config user.email` and `user.name`. The address must be the anonymous `noreply` one from GitHub's email settings. If no name is set, Git writes the full name of the Mac account into every commit: ask which name to use. Ask before changing either.
3. Choose with the user:
   - `--project`: internal name in English letters. Users never see it, and it cannot change later with the script.
   - `--name`: the name under the icon, up to 30 characters. It can change until submission.
   - `--bundle-id`: such as `com.yourname.app`. **It cannot change after the first upload.** Use a name that will still be right for the next app too.
     **Before the user decides, say that it is public:** anyone can look up the bundle ID of an app in the store. If your suggestion contains the GitHub account name, say so, and that it ties the app to that account and its public repositories. Offer one without it next to it, such as a domain or a trade name the user has.
4. On a branch:

   ```bash
   scripts/rename.sh --project Kakeibo --name 'My Kakeibo' --bundle-id com.yourname.kakeibo --min-ios 26.0
   ```

5. Set `Config/project.conf` to the decided choices. Fill in the first lines of `README.md`.
6. Run `scripts/check.sh` and `scripts/look.sh`. Look at the pictures.
7. Commit, get it verified (the `verify-change` skill), and open the PR.

To change the name or bundle ID later, run `scripts/rename.sh --name ...` alone. It lists the files that still have the old name.

After the merge, folders with the template's name can stay in a checkout where Xcode or a build has run. They hold only files Git ignores, and the checks skip them.

## Checkpoint

- `scripts/check.sh` ends with exit code 0 on the commit.
- The app folder, the Xcode project, the scheme and `README.md` have the project's own names.
- The user knew, before choosing, that the bundle ID is public and whether it contains their GitHub account name.
- `docs/STATUS.md`, stage 2: 済, with the PR.

## Left to the user

Installing Xcode, choosing the names, and the merge. `LICENSE` moves to `docs/LICENSE-template`, because it covers the template and not the app: whether the app gets a licence is the user's choice.
