---
name: write-store-material
description: Makes the icon, the App Store texts (name, subtitle, description, keywords, What's New, review notes) and the screenshots, within Apple's limits and true to the app. Use when preparing a store page or when a change makes a text or screenshot wrong.
---

# Write the store material

## Start when

The features of the version are merged and their screens no longer change. The icon can come earlier.

## Steps

**Icon**

1. Show the user two or three ideas as pictures. Avoid words, Apple's symbols and other companies' marks.
2. Draw the chosen one in `docs/release/icon/`: `light.svg`, `dark.svg`, `tinted.svg` (grey). Remove the `placeholder` line. Run `swift scripts/render-icon.swift`, and look at it on the Home Screen.

**Texts**, one file per field in `docs/release/store/<locale>/`

3. Say first what the person can do. Write only what this version does (2.3). Add a line to `docs/release/claims.md` for each claim, with the code that makes it true.
4. Keywords: 100 **bytes** (a Japanese character takes three), each word at least three characters, separated by commas without spaces. No app name, no other company's name.
5. Do not suggest Apple recommends the app, and do not aim at children unless it is in the Kids category (2.3.8).
6. From the second version on, `whats_new.txt` is needed.
7. `review_notes.txt` in English: what the app does, how to try each part, what it needs, a test account if there is a sign-in, and why each permission is there.
8. Run `scripts/check-store-text.sh`.

**Screenshots**

9. Read [the sizes](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/) again: they change. On 2027-01-01 the medium iPhone with Dynamic Island was required, 1206 × 2622 or 1179 × 2556, and iPhone Duo pictures were announced for April 2027.
10. `KEEP=yes scripts/look.sh`, then `xcrun simctl status_bar <UDID> override --time 9:41 --batteryState discharging --batteryLevel 100 --wifiBars 3 --cellularBars 4`. Take 1 to 10 per language with `xcrun simctl io <UDID> screenshot`. Use the app's real screens (2.3.3), and content that is the user's own: no faces, logos or other people's work.
11. PNG or JPEG without transparency: `sips -g pixelWidth -g pixelHeight -g hasAlpha <file>`. Simulator pictures can have an alpha channel; `sips -s format jpeg <file> --out <file>.jpg` removes it.
12. Keep the pictures outside the repository, in a folder the user chose.

## Checkpoint

- `scripts/check-store-text.sh --final` passes, once the public pages are filled in too.
- Every claim has a line in `docs/release/claims.md`, and the verifier compared them with the code.
- The user saw the icon, the texts and every picture. `docs/STATUS.md`, stage 6: 済.

## Left to the user

Choosing the icon, approving the texts, pictures they own, and native readers for languages they cannot read.
