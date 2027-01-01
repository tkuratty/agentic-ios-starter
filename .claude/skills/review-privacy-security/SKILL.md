---
name: review-privacy-security
description: Reviews what the app stores, sends and asks permission for, and keeps the threat model, privacy manifest, App Store privacy answers and privacy policy in agreement. Use when a feature touches user data, permissions, network, accounts, AI or an SDK, and before every submission.
---

# Review privacy and security

## Start when

A feature touches data, a permission, the network, an account, AI or a package, or a version is about to be submitted.

## Steps

1. From the code, list every piece of user data: where it comes from, where it is kept, how long, who can see it, and whether it leaves the iPhone. Include crash reporting, AI services and links.
2. Compare the list with `docs/SECURITY.md`. Update the assets, boundaries, threats and what remains.
3. Make these four say the same, because App Review and users can compare them:
   - `Config/project.conf` (`NETWORK`, `COLLECTS_DATA`)
   - `PrivacyInfo.xcprivacy`: collected data, and the reasons for the APIs that need one
   - `docs/release/answers.md`: privacy answers and age rating
   - `docs/release/site/privacy/`: the policy
4. For each case that applies:

   | The app | It needs |
   |---|---|
   | asks a permission | the smallest one, asked when needed, a clear reason per language, and a way on when refused |
   | has accounts | deletion of the account inside the app (5.1.1(v)), and another sign-in choice beside a social one (4.8) |
   | sends personal data to others, AI services included | a clear notice and permission before it (5.1.2(i)) |
   | uses a key for a service | a server that holds it. A key inside the app can be read by anyone |
   | lets people publish | filtering, reporting, blocking and a contact (1.2) |
   | shows AI text | a note that it can be wrong, and a way to report it |
   | tracks across apps | Apple's permission dialog, and other answers |
   | stores private content | file protection, and a decision about backups |

5. Treat input as hostile at the door: files, pictures, links, server and AI answers. Check it once, then use a type.
6. Changing a choice in `Config/project.conf` needs an ADR.

## Checkpoint

- The list from step 1 is in `docs/SECURITY.md`, and each row names the code it comes from.
- The four places in step 3 agree, and `scripts/check-release.sh` reports nothing about privacy.
- `docs/STATUS.md`, stage 5: 済, with the commit.

## Left to the user

Whether to collect anything at all, the final privacy answers, and legal advice. Nobody here is a lawyer: say so.
