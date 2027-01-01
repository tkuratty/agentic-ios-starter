---
name: test-on-device
description: Prepares and records the test on a real iPhone, with short steps the user can follow on the phone. Use before the first upload, before every submission, and when a feature uses the camera, sound, sensors, notifications, on-device AI or background work.
---

# Test on a device

## Start when

`scripts/check.sh` passes on main, and the version is close to what will be uploaded.

## Steps

1. Update `docs/release/device-test-plan.md`: remove rows that do not apply, and add one row per feature with what to do and what must happen.
2. Help the user get the app onto the iPhone. They do it themselves:
   1. Xcode → Settings → Accounts: sign in.
   2. Open the project, click its name at the top left, then the target → Signing & Capabilities, and choose the Team. This works with a free account too.
   3. You then move what Xcode wrote: take the `DEVELOPMENT_TEAM` value out of `project.pbxproj`, and put `DEVELOPMENT_TEAM = <value>` into `Config/Local.xcconfig`, which Git ignores. Otherwise the ID ends up in the repository, and `scripts/rules.sh` refuses it.
   4. Connect the iPhone, trust the Mac, and turn on Developer Mode on the iPhone.
   5. Choose the iPhone in Xcode and run. For speed, memory and heat use the Release configuration (Product → Scheme → Edit Scheme → Run).

   A free Apple Account is enough for this, but the app stops opening after seven days.
3. Give the user a few rows at a time. Ask for what they saw, not whether it was fine.
4. Write each result into the plan with the iPhone, iOS version, build and date. A problem becomes a `fix-bug` task.

## Checkpoint

- Every row has a result, or a reason why it was left out that the user accepted.
- The tested commit is the one to upload, or the differences do not touch what was tested.
- `docs/STATUS.md`, stage 8: 済, with the iPhone and commit.

## Left to the user

All of the testing, signing in, and accepting an untested row.
