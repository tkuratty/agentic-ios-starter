---
name: enter-app-store-connect
description: Prepares every value for App Store Connect and guides the user through registering the app, then filling in the version, privacy, age rating, availability and compliance. Use when the app must be registered, or when App Store Connect shows missing information.
---

# Enter App Store Connect

## Start when

- **Register** (stage 9): the user is in the Apple Developer Program and has accepted the agreements. Do it before the first upload.
- **Fill in** (stage 11): texts, screenshots and pages are ready.

## Steps

Give the user one screen at a time, with the exact text to paste. Work from `docs/release/answers.md` and `docs/release/store/`.

**Register**

1. In the developer account, register the bundle ID from `Config/App.xcconfig`.
2. Apps → + → New App: platform iOS, name, primary language, bundle ID, SKU. The primary language is what countries without a translation see. **The SKU and, after an upload, the bundle ID cannot change.**
3. If the name is taken, go back to the user. Then `scripts/rename.sh --name`.

**Fill in**

4. App information: subtitle, category, content rights, age rating questions. "Made for Kids" cannot be taken back after approval.
5. Privacy: the policy's address, the answers, and then **Publish**. Saving alone does not publish them.
6. Price and countries. Mac and Apple Vision Pro are on unless you turn them off: untested means off.
7. Compliance:
   - **EU trader:** the declaration is needed even when the app is not offered in the EU. A trader's address, phone and email are shown there. The user decides, and we give no legal advice.
   - **China mainland:** needs an answer about AI-made content and, if it applies, filing numbers. Without them, leave the country out.
   - **Korea:** extra details only for developers based in Korea.
   - Paid apps or purchases: the paid agreement, bank and tax forms.
8. Version page, per language: texts, addresses, screenshots in every required size. Then copyright, review contact, review notes, sign-in needed or not, and the build.
9. Release after approval: by hand is the calmer default. Automatic publishes at once.
10. Reload the pages and compare each saved field with the files.

If the user asks you to type in the browser, still stop before: agreements, declarations, Publish, and submission.

## Checkpoint

- `docs/release/answers.md` has the date and who decided, for each answer.
- After reloading, the fields match the files in the repository.
- `docs/STATUS.md`, stages 9 and 11: 済.

## Left to the user

Enrolment and payment, signing in, agreements, every declaration and answer, personal contact details, pressing Publish.
