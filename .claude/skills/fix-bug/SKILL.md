---
name: fix-bug
description: Steps for finding the cause of wrong behaviour, a crash or a failing check, and fixing it with a test that proves it. Use when the user says something does not work, a crash report arrives, or a test fails for an unknown reason.
---

# Fix a bug

## Start when

Something behaves differently from `docs/PRODUCT.md` or from what the user expected. If nobody decided what is right, it is a decision for the user, not a bug.

## Steps

1. Write down what was done, what happened, what was expected, the iPhone, iOS and the build number (the About screen shows it).
2. Make it happen again, in a test if the cause can be in `AppCore`, otherwise in a simulator of your own. If you cannot, say so and ask for what is missing. Do not fix a guess.
3. Follow it back to the first place where the state is wrong. State the cause in one sentence, with the line.
4. Look for the same mistake elsewhere.
5. Write the test that fails because of it. Then fix the cause, not the place where it shows.
6. If the same kind of mistake happened before, add a rule (D7).
7. Go on as in `implement-feature`, from step 8.

If two fixes based on the same idea fail, the idea is wrong. Test the idea before a third.

## Checkpoint

- The test failed before the fix and passes after it. If no test can show it, the steps of 1 were repeated on the fixed build, under conditions in which the old build fails.
- The PR names the cause, since when it is there, and who could have been affected (lost data, a published version).

## Left to the user

Trying it on the iPhone where it happened, and whether it is worth a new version now.
