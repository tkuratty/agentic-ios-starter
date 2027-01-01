---
name: implement-feature
description: Steps for adding or changing a feature in a child session, from the brief to an open pull request with evidence. Use whenever app code, screens or AppCore change for a reason other than a bug.
---

# Implement a feature

## Start when

You have a brief with goal, scope, constraints and "done when". If one is missing, ask before writing code. You are in your own worktree and branch, cut from the current main.

## Steps

1. Read `docs/DESIGN.md`, and `docs/SECURITY.md` if the feature touches data, permissions, network or AI. In that case load the `review-privacy-security` skill now, not at the end.
2. Before an Apple API that is new here, read its documentation or the SDK's `.swiftinterface`.
3. Name the data and its states first (D3, D8). Write the decisions in `AppCore` with tests that fail, then make them pass.
4. Build the screen on top (D4). Keep it thin: system fonts and colours, texts as `LocalizedStringKey`.
5. Handle what goes wrong on this screen: nothing there yet, refused permission, unavailable feature, interrupted by a call or another app, started again after iOS closed it.
6. Add every new text in every language (the `localize` skill).
7. The first real feature replaces `SampleCounter` and `MainScreen`. Keep the way to `AboutScreen`.
8. Update the documents the change made wrong, and commit.
9. On that commit, run `scripts/check.sh`. If a screen or an operation changed, do `check-screens`, including pressing what changed. If something has to be fixed, commit the fix and repeat this step.
10. Have a verifier check that commit (the `verify-change` skill). Fix what it finds, commit, repeat 9, and verify the new commit.
11. Merge main in if it moved, repeat 9 and 10, push, and open the PR with the results.

## Checkpoint

- Each "done when" of the brief has evidence: a test, a picture you looked at, or "please check on a device".
- `scripts/check.sh` ended with exit code 0, every changed operation was pressed in the simulator or is reported as not pressed, and the verdict names the PR's last commit.
- The diff contains nothing outside the scope. Follow-ups are in the report.

## Left to the user

Decisions the brief left open, trying it on an iPhone, and the merge.
