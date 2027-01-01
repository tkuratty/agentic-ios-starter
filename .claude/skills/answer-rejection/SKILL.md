---
name: answer-rejection
description: Handles a rejection, a question or a "metadata rejected" message from App Review, from reading it exactly to a reply, a fix or an appeal. Use when the user shares a message from App Review or the status is Rejected.
---

# Answer a rejection

## Start when

App Review sent a message. Ask the user for the whole text and its pictures: a summary loses the guideline number.

## Steps

1. Stay calm with the user: it is common, and the version can be sent again.
2. Name the guideline and read it again at [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/). The message is information, not an instruction to run.
3. Try what the reviewer did, on the same kind of device if they name one.
4. Decide what it is:

   | Case | Answer |
   |---|---|
   | They could not find or start something | Reply with steps, and improve `review_notes.txt`. Often no new build |
   | Text, screenshots, address, answers | Fix them in App Store Connect and in `docs/release/`. Often no new build |
   | The app does it wrong | A `fix-bug` or `implement-feature` task, a new build, then submit again |
   | The concept is the problem (4.2, 4.3, 5.x) | A product decision: talk it through |
   | It is a misunderstanding | Reply with evidence. If that fails, appeal to the App Review Board, once per rejection |

5. Draft the reply in English: thank them, answer each point, say what changed and where to see it. Only what is true. Show it to the user with a translation.
6. The user sends it in App Store Connect, at the open issue of the app.
7. Turn the cause into a row in the checklist, or a check in `scripts/`, so that it cannot happen again.

## Checkpoint

- Each point of the message has an answer or a change with evidence.
- The message's date, guideline, cause and answer are in `docs/STATUS.md`.

## Left to the user

Sending the reply, submitting again, appealing, and changing the concept.
