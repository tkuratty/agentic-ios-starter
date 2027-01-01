---
name: submit-for-review
description: The last check before a version goes to App Review, with evidence for each requirement, and the handover to the user for pressing submit. Use when the user wants to submit, asks whether the app is ready, or resubmits after a change.
---

# Submit for review

## Start when

`docs/STATUS.md` shows 済 for every stage up to 11.

## Steps

1. Read again every page linked in `docs/release/checklist.md`. Write the date into its table. If a requirement changed, update the checklist and say what it means for this version.
2. Go through the checklist row by row. Each row gets 済 with evidence, 対象外 with a reason, or 残る.
3. Run `scripts/check.sh`, `scripts/check-release.sh` on the uploaded archive, and `scripts/check-store-text.sh --final`.
4. Open both public pages, and the links in the app on the iPhone.
5. Compare the chosen build, the version and the texts in App Store Connect with the repository.
6. If there is a sign-in or a server: the test account works, and the server is on.
7. Tell the user what remains open and what could be refused. They decide whether to submit.
8. Hand over: "Add for Review", then "Submit for Review".

## Checkpoint

- No row in the checklist is 残る, unless the user accepted it. The row says so.
- The version, build, commit and submission date are in `docs/STATUS.md`, stage 12.

## Left to the user

Pressing submit, and the decision to submit with something open. Never promise that it will pass, or when.
