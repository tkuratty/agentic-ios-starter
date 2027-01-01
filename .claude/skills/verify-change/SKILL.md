---
name: verify-change
description: How an independent verifier judges a change it did not write, on one exact commit, before the pull request is merged. Use before opening or merging any pull request, and again after every added commit.
---

# Verify a change

## Start when

There is a commit, a brief, and you did not write any of the change. The author starts the `verifier` subagent, or a fresh session, with the brief and the full SHA, without its own opinion of the result.

## Steps

1. Take the exact commit into its own folder, outside the author's:

   ```bash
   git worktree add --detach "$(mktemp -d)/verify" <SHA>
   ```

2. Run `scripts/check.sh` there, without a pipe, and read its exit code. Anything but 0 is a `FAIL`, whatever the last line says. If a screen changed, run `scripts/look.sh` and look at every picture. If an operation changed, press it yourself (`check-screens`, step 4).
3. Read the whole diff against main with the brief next to it:
   - Does it do every "done when", and nothing outside the scope?
   - What input or order of events breaks it? Try it.
   - Are tests about behaviour? Would they fail if the feature broke?
   - Did a check, rule or test get weaker?
   - Principles in `docs/DESIGN.md` and `docs/SECURITY.md`; secrets or personal data; documents that are now wrong.
4. For release material, compare each claim with the code.
5. Remove the folder with `git worktree remove`.
6. Report the verdict. Do not fix anything yourself.

## Checkpoint

One verdict, with the full SHA:

- `PASS`: everything was checked and holds.
- `PASS+NOTES`: may be merged. The notes say what is small, what only a device can show, or which changed operation you could not press in the simulator, and why.
- `FAIL`: must not be merged. Each finding has a file and line, what goes wrong, and how you saw it.

The verdict counts for that commit only. A new commit needs a new one. If no independent verifier can run, say so and leave the PR unmerged.

## Left to the user

The merge.
