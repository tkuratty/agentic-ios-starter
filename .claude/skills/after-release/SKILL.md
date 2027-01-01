---
name: after-release
description: What to do when a version is approved or live, including release, checking the store page, reading reviews and crashes, and planning, versioning and rolling out the next version. Use after approval, when users report problems, or when the user wants an update.
---

# After the release

## Start when

A version is approved or on the store, or the user wants the next one.

## Steps

**Release**

1. If release is by hand, the user presses it. The store can take up to a day to show it.
2. Look at the real store page in two countries: name, price, texts, pictures, seller, privacy answers. Install it from the store on the iPhone, and open it once.
3. Tag the commit `v1.0`, and write the date and address in `docs/STATUS.md` and `README.md`.

**Listen**

4. With the user, look now and then at reviews, support mail, and crashes in Xcode's Organizer. Crash data comes only from people who share it. Each finding is a `fix-bug` task, or a wish for `docs/PRODUCT.md`.

**The next version**

5. Fixes only: 1.0.1. New features: 1.1. Change `MARKETING_VERSION` right after the release, so that no build uses the old number.
6. Go on with `plan-work`. Old data must survive the update: test it by installing the store version first, then the new one.
7. In `docs/STATUS.md`, note the released version, set stages 3 to 8 and 10 to 13 back to 未, and go through them again. Stage 9 stays 済. New for an update:
   - `whats_new.txt` in every language
   - screenshots and texts only where they became wrong
   - device requirements may only be loosened
   - **phased release**: seven days, 1, 2, 5, 10, 20, 50 and 100 percent of automatic updates. It can be paused for up to 30 days in all. Anyone can still update by hand, and a version cannot be taken back: a fix is a new, higher version.
8. Read `docs/release/checklist.md` again with today's Apple pages. Rules change between versions.

## Checkpoint

- The store shows the version, and `docs/STATUS.md` has the date and what was looked at.
- The next version has its number, a plan the user agreed to, and an update test from the old version.

## Left to the user

Pressing release, answering reviews and mail, pausing a rollout, and what the next version is.
