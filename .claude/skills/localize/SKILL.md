---
name: localize
description: Adds a screen language or fixes translations in the String Catalogs, including permission texts. Use when a text is added or changed, when check-strings reports a missing or unused entry, or when the user wants another language.
---

# Localize

## Start when

A text on the screen changed, or a language is added.

## Steps

**A new or changed text**

1. Write it in Japanese in the code, as a type that gets translated (`Text("...")`, `LocalizedStringKey`, `LocalizedStringResource`), not as a plain `String`. Where an API takes only a `String`, such as the title of a notification, use `String(localized: "...")`.
2. Add it to `Localizable.xcstrings` in every language, Japanese included. English is the fallback, so a missing Japanese entry shows English.
3. A permission text: `INFOPLIST_KEY_NS...UsageDescription` in `Config/App.xcconfig`, and every language in `InfoPlist.xcstrings`. Say what it is used for and what happens with the data.
4. Counts and dates use plural variations and `format:`, not joined pieces.

**A new language**

1. Add it to the project's Localizations (`knownRegions`). Everything else reads the list from there: `scripts/languages.sh`.
2. Translate both catalogs. Look at the first screens, because words get longer.
3. Add `docs/release/store/<locale>/`, and ask whether the public pages need the language too.

Then run `scripts/check.sh` and `check-screens`.

## Checkpoint

- `scripts/check-strings.sh` passes (part of `scripts/check.sh`).
- You looked at the changed texts on the screen in each language.
- The report says which translations no native speaker has read.

## Left to the user

Which languages to offer, and having someone read the ones the user cannot.
