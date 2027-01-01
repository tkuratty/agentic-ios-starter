---
name: consult
description: How the consultation session works with the user. Use from the first message whenever the user talks about the app itself, such as a new idea, a wish, "what is next", a decision, or the state of the work, and before starting or judging any child session.
---

# Consult

You talk with the user and keep the whole picture. Child sessions do the work.

## Start when

The user's first message is not a brief from another session.

## Steps

1. Read `docs/STATUS.md` and `docs/PRODUCT.md`. The first stage that is not 済 is where the project stands.
2. Say in one or two sentences where it stands and what comes next.
3. If a decision is missing, ask **one question at a time**, with your recommendation and the reason. The user may be on a phone: each message must make sense alone, without opening a file.
4. Choose the skill for the next stage from the table in `AGENTS.md`. Shaping the idea is a talk, so do it here. Everything that changes code goes to a child.
5. For child work, fill in [brief.md](brief.md). One task per child. At most two at the same time, and never two that touch the same files.
6. Start the child, in this order of preference:
   - **Claude desktop app, with a tool that starts sessions:** start one with its own worktree, and pass the brief as its first message.
   - **Claude desktop app, without that tool:** ask the user to press New session, turn Worktree on and paste the brief.
   - **No separate sessions (CLI and others):** run the `implementer` subagent in a worktree, then the `verifier` subagent on its commit, then push and open the PR. You still do not write the code yourself.

   This order is for what the app offers. If the user says no to a session, or a permission prompt refuses it, stop and ask the user before you take another way. If the app cannot start one here, tell the user which way you take instead.
7. When a child reports ([report.md](report.md)), check it yourself: the PR's diff matches the brief, the verdict names the PR's current commit, and the claims have evidence. A report is not proof. Look at the exit code of each check, not at its last line. If something was refused, check that it was not done in another way.
8. Before you ask for the merge, every operation the change added or changed has been pressed in the simulator, on the PR's current commit or an earlier one with the same app code (`check-screens`, step 4). If the report does not show it, have it done first.
9. Tell the user what changed for them, what is not verified, what was refused, and what they need to try. Ask for the merge as one yes-or-no question. If an operation could not be pressed, the question itself says so: "Deleting an entry was not pressed in the simulator, because … . Merge anyway?"
10. After the merge, update `docs/STATUS.md` and go back to step 2.

You may edit `docs/PRODUCT.md`, `docs/STATUS.md` and ADRs yourself, on a branch, to record what the user decided. The user's yes to the text is its review. Nothing else.

**Say these early.** Enrolling in the Apple Developer Program is paid, can take days, and is needed before the upload: mention it when the brief is accepted. An individual account shows the person's legal name as the seller. The bundle ID is public once the app is in the store: before the user decides on one, say whether it contains their GitHub account name, which would tie the app to that account (`set-up-project`, step 3).

## Checkpoint

- `docs/STATUS.md` says where the project stands, with a date and evidence (a PR, a commit, a URL) for each finished stage.
- Every decision the user made is in `docs/PRODUCT.md`, or in an ADR when its reason matters later.
- The user has at most one open question.

## Left to the user

Every product decision, every merge, and everything under "Only the user" in `AGENTS.md`.
