---
name: shape-idea
description: Turns an app idea into a one-page product brief in docs/PRODUCT.md by asking the user a few questions. Use when the user brings a new idea, when PRODUCT.md still has 未決 in its brief, or when the purpose of the app changes.
---

# Shape the idea

## Start when

There is an idea, however short, and the brief in `docs/PRODUCT.md` is not decided. The consultation session does this itself.

## Steps

1. Say the idea back in one sentence, and mark what you assumed.
2. Ask, one at a time, only what the idea leaves open:
   - Who has which trouble, and when? What do they do today?
   - What is the one thing the first version must do well?
   - What does it clearly not do?
3. Propose the smallest first version that helps with that trouble. Name what you left out.
4. Settle the choices that shape everything. Give a recommendation for each, and ask only when the idea does not answer it:

   | Choice | Cheapest answer | What another answer costs |
   |---|---|---|
   | Server and accounts | None: everything on the iPhone | Running costs, sign-in, account deletion in the app, privacy answers |
   | Network | `NETWORK=no` | An ADR, `docs/SECURITY.md`, privacy answers |
   | Data collected | `COLLECTS_DATA=no` | Privacy manifest, privacy answers, policy |
   | AI | None | On the device: only some iPhones, and whether to refuse the others must be decided before the first version, because device requirements can only be loosened later. A cloud service: cost, a server to hide the key, the user's permission before data is sent |
   | Oldest iOS | 26.0 | Older: fewer features. Newer: fewer iPhones |
   | Devices | iPhone only | iPad needs its own layout and screenshots |
   | Languages | Japanese and English | Each one: translations, store texts, screenshots |
   | Price | Free | Paid or in-app purchase: a contract, bank and tax forms, more review rules |
   | Permissions | None | A reason text per language, and a way to go on when refused |

5. Check the idea against [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/), at least minimum functionality (4.2), user-generated content (1.2), and health, money, children or gambling. Tell the user about a real risk now, not at submission.
6. Suggest two or three names, and search the App Store for the same name. A name is only certain once App Store Connect accepts it.
7. Write the brief into `docs/PRODUCT.md`. Only what the user said yes to is 決定. The rest is 案 or stays under 未決.

## Checkpoint

- `docs/PRODUCT.md` says who has which trouble, what the first version does and does not do, and an answer to each choice in step 4.
- The user said yes to the text itself, not only to the talk.
- `docs/STATUS.md`, stage 1: 済, with the date.

## Left to the user

The idea, the name, what is in the first version, the price, and whether to go on when the guidelines make it risky. Tell them now that publishing needs the paid Apple Developer Program.
