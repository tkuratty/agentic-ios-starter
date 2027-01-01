# Lists what a String Catalog lacks. $languages: the languages of the screens. A text with plurals or
# other variations keeps several units per language, and all of them must be translated.
.strings | to_entries[] | .key as $key | .value as $entry
| (select($entry.extractionState == "stale") | "not used any more: \($key)"),
  ($languages[] as $language
    | [$entry.localizations[$language] | .. | objects | .stringUnit? | objects | .state] as $states
    | select(($states | length) == 0 or any($states[]; . != "translated"))
    | "no \($language) translation: \($key)")
