---
name: publish-pages
description: Fills in the public privacy policy and support pages, prepares them for GitHub Pages and links them from the app. Use before the first upload, when the app's handling of data changes, or when check-release says the links do not lead to published pages.
---

# Publish the pages

## Start when

`review-privacy-security` is done for this version. The app and App Store Connect both need the two addresses (1.5, 5.1.1(i)).

## Steps

1. Ask the user for the name shown as the operator and a contact address. Suggest an address made for this purpose. Both become public.
2. Fill in `docs/release/site/privacy/` and `support/` from `docs/SECURITY.md`. Write only what the code does, and add a line to `docs/release/claims.md` for each claim. Mention what the page host records about visitors.
3. Run `scripts/check-store-text.sh --final`.
4. Show the user the full text and get a yes.
5. Choose the place. The default is GitHub Pages in a **separate public repository that holds only the pages**, because Pages on a free plan needs a public repository and the app's code should not become public with it. The address looks like `https://<account>.github.io/<app>/privacy/`. It shows the GitHub account next to the app: tell the user before they choose. An organization or a domain of their own avoids it. Choose names that can stay: the addresses are inside published versions.
6. After the user's yes, the user publishes, or tells you to do it.
7. Open both addresses in a browser. Try the contact link.
8. Put the addresses in `PublicPage.swift` and the texts of `docs/release/`. Open both links from the app.

## Checkpoint

- Both pages open without signing in, and show a contact that works.
- `scripts/check-release.sh` does not complain about the links.
- `docs/STATUS.md`, stage 7: 済, with both addresses.

## Left to the user

The operator's name and contact, approving the text, creating the public repository, and legal advice if they want it.
