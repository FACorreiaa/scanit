# Supermarket scanner with a spending limit and stats

Scan the barcode with VisionKit's DataScannerViewController, which reads EAN/UPC and QR. 
Read the price from the shelf label with the same scanner's text recognition, or let the user type it in. 
Save the barcode and price for each store in SwiftData, so the next scan fills the price in automatically.
Optionally, get the product name and photo from the free Open Food Facts API, which needs no key.

the website will most be to check stats

---

## Read first

- `ARCHITECTURE.md`: system, iOS modules, data model, sync, server, infra.
- `DESIGN.md`: flows, screens, limit states, and the **Insights catalogue** (INS-xx definitions, which are the contract for iOS and the server).
- `docs/api.md`: the `/v1` contract shared by iOS, Android and web.
- `docs/android.md`: the Android port spec (phase P8).
- `docs/release.md`: step-by-step runbook from TestFlight to App Store and the backend, split into owner and Claude steps.
- `BACKLOG.md`: ordered work with stable IDs. Start at the first open item whose `Needs` are done.

## Hard rules

- **The product is ScanIt (`scanit`).** `maat` is only this folder's name and the cluster's name. Never use it in bundle IDs, releases or secrets. The domain is still `{{domain}}` (FND-001).
- **Offline is the normal case** (bad supermarket Wi-Fi). A whole trip works with no network. Sync and Open Food Facts lookups queue up and flush when the network returns. Never block a scan on the network, and never show sync errors during a trip.
- **Monetisation:** free, plus a one-time "ScanIt Unlimited" unlock (unlimited trips and full history). The paywall appears only at Start trip, and never mid-trip.
- **Deleting the account keeps the trips on the phone.**
- **Money is integer minor units plus an ISO currency.** Never `Double`.
- **Strangers gate:** do not start backend, auth, web stats or Android (P4, P8, P9) before BACKLOG GATE-002 passes.
- **Infra changes go only in `~/Work/production/platform/infra`** (namespace `horus`). Never create a local `*-infra/` copy.
- **Tests never use real API keys or real ID tokens.** Use stub JWKS and stub HTTP servers.

<!-- ui-rules:shared -->

## UI/UX rules

These rules override default template patterns and win over this repo's `DESIGN.md`, except where a rule allows the repo's own choice. Prefer calm, restrained, utility-first interfaces over decorative chrome.

- **Tokens only:** Use semantic design tokens for color, spacing and type. NEVER hardcode hex values, arbitrary paddings or unapproved font weights in components.
- **No starter-kit look:** Do NOT default to purple-pink/blue gradients, Inter/Roboto/Manrope/DM Sans unless configured by this repo, or one corner radius on every element. Define distinct surface, border and interactive radii.
- **Stop boxing everything:** NEVER nest bordered boxes inside bordered cards. Use whitespace, typography and hairline dividers first. Keep thick single-sided colored borders for real alerts and callouts.
- **Cut badge and icon noise:** No decorative tinted pills, static "LIVE" dots, or "NEW"/"BETA"/"AI" chips on headings. No icons in translucent tinted squares on every row or card. No emojis in headings, nav labels or buttons.
- **Typography discipline:** Use sentence case for headings, buttons and tabs. NEVER add tiny all-caps eyebrow labels above headings, monospace fonts on non-developer labels, or bold sans headlines with one italic serif accent word.
- **Tight, specific copy:** Use concrete verbs on buttons ("Save invoice", "Delete account"), never "Submit" or "Continue". No subtitles under obvious nav items, no paragraphs explaining self-evident charts or tables, no strings of `·` separators.
- **No gratuitous gamification:** No confetti, streak shaming, points or celebratory banners unless explicitly requested.
- **Contrast:** At least 4.5:1 for normal text and 3:1 for large text, icons and control borders, in every theme the app has.

Before finishing UI work:

- Confirm no new hardcoded colors, arbitrary spacing or mixed-era APIs.
- Confirm empty, loading, error, offline (mobile) and long-text states exist.
- Confirm icon-only controls have accessibility labels and targets meet the platform minimum.
- Report which states and breakpoints you could not verify visually.

<!-- /ui-rules:shared -->

## Handoff

Any laptop or session must be able to continue from GitHub alone. Nothing may depend on resuming an old chat.

**When you start:** run `git fetch`, read `docs/HANDOFF.md`, then look for work that is not on `main` yet: `gh pr list` (drafts are included) and `git branch -r --sort=-committerdate | head`. For work on a branch, that branch's `docs/HANDOFF.md` is newer than the one on `main`.

**While you work:**

- Push your branch after each finished step, and update your section of `docs/HANDOFF.md` in the same push. Do not leave it for the end: a session can stop without warning.
- Open a draft pull request at the first push, so the next session finds the branch.
- You may push your own feature branch and open its draft pull request without asking (owner, 2026-12-29). That covers nothing else: never force-push, never push to `main`, and ask before you merge, release or deploy.
- Unfinished work is pushed too. Say in the handoff what is unfinished and which tests did not run.
- Edit only your own section. Remove it once the work is merged and nothing is left.
- This repo is public: no secrets, personal details or private infrastructure.

**Android parity:** `docs/parity-checklist.md` lists what the iPhone app does. Tick a row only when a named test or flow asserts it, or a recorded side-by-side check with the iPhone passed. A change to the iPhone app that someone would notice adds a row or opens one again. There is no Android app yet, and the strangers gate above still holds.

## Layout and commands

```
scanit/          iOS app (scanit.xcodeproj, scheme `scanit`; folders are synchronised groups)
scanit-core/     shared Swift package ScanItCore (iOS now, server in P4)
scanit-core/Fixtures/   JSON test vectors, also for the Android port
scanit-web/      landing + legal pages (SvelteKit on Cloudflare, prerendered)
docs/            api.md, android.md
```

- Core tests: `cd scanit-core && swift test`
- Web: `cd scanit-web && npm ci && npm run lint && npm run check && npm run build` (deploy: `npm run deploy`, needs Cloudflare login)
- App unit tests: `xcodebuild test -project scanit/scanit.xcodeproj -scheme scanit -destination 'platform=iOS Simulator,name=iPhone 17' -only-testing:scanitTests`
- Shelf-price accuracy: `cd tools/label-bench && swift run -c release label-bench labels` (README)
- TestFlight: `.github/workflows/ios-beta.yml` runs `fastlane beta` (in `scanit/fastlane`) after green CI on `main`, using shared match signing with Norviq. Setup steps: `docs/release.md` Stage 1.
- CI: `.github/workflows/ci.yml` (core on Linux, iOS on macOS). Repo: `FACorreiaa/scanit`.
