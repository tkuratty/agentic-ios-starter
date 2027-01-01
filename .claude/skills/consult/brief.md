# Brief for a child session

Fill in every line. The child knows nothing about your conversation. Write "none" rather than leaving a line out.

```text
You are a child session. Do this one task and report back.

Goal: <what changes for the person who uses the app, in one sentence>
Why: <the problem in docs/PRODUCT.md it helps with>
Skill: <the skill to load, for example implement-feature>

In scope: <what to do>
Out of scope: <what not to touch>
Constraints: <principle IDs, behaviour or data that must stay the same>
States: <new or changed states and transitions, or none>
Known next: <what will change soon, or none>
Files: <where to look first>

Done when:
- <something that can be observed>
- scripts/check.sh ends with exit code 0 on the final commit (not judged by its last line)
- every operation the change added or changed was pressed in the simulator, or the report says which was not, and why
- a verifier who did not write the change says PASS or PASS+NOTES for that commit
- the PR is open

Ask the consultation session, with one short question, when a decision is missing. Do not guess it.
If the user, a permission prompt or a tool refuses an action, stop that action and report what was refused and what is not done because of it. Do not do it in another way, not even with an allowed tool, unless the user says yes to that way.
Report with .claude/skills/consult/report.md, in the user's language.
```
