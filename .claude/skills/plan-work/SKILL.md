---
name: plan-work
description: Splits a version of the app into small tasks that child sessions can do one by one, in the right order. Use after the brief is decided, before a new version, or when a wish is too large for one pull request.
---

# Plan the work

## Start when

The brief in `docs/PRODUCT.md` is decided and the project has its name.

## Steps

1. Read `docs/PRODUCT.md`, `docs/DESIGN.md` and the code the plan touches.
2. List what a person can do in this version, as short sentences starting with a verb. Each one is a task or part of one.
3. Order the tasks so that each ends in something that can be tried:
   1. the riskiest unknown first (an API, a permission, speed, quality of AI text): try it in a throwaway branch before planning on it
   2. the data and its states in `AppCore`, with tests
   3. the main screen, end to end, even if plain
   4. the rest
4. For each task write the goal, scope, constraints, states and what is likely to change next (D9). Tasks that touch the same files go one after the other.
5. Mark the decisions the user must make, next to the task that needs them.
6. Put the table in `docs/STATUS.md` under 作業の一覧, and show the user the list in plain words.

## Checkpoint

- Every sentence of step 2 belongs to a task, and every task to a sentence. Anything else is out (P2).
- Each task fits in one PR that a person can read in one sitting.
- The user agreed to the list. `docs/STATUS.md`, stage 3: 済.

## Left to the user

What is in and out of the version, and the order when it is a question of taste.
