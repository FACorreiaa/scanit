# Handoff

> One section per piece of work. Edit only yours, in the same push as the work, and remove it when it is merged and nothing is left. For work on a branch, that branch has the newer copy. This repo is public: nothing private goes in here.

The work list is `BACKLOG.md`, and its status snapshot says where the product is. This file says only where a piece of work stopped and what the next session needs to know.

## Android

*Written 2026-12-29 at `main` = `a775de0`.*

**Not started, on purpose.** Android is phase P8. It waits for GATE-002 (10 strangers have finished a real trip) and REL-004 (live on the App Store). Do not start it earlier unless the owner says so.

**Ready for when it starts:**

- [x] The port spec: `docs/android.md`
- [x] What the iPhone app does: `docs/parity-checklist.md`
- [x] Shared test cases for both platforms: `scanit-core/Fixtures/`

**To decide before it starts:**

- [ ] 28 of the 92 rows in the checklist have no AND- item in `BACKLOG.md` (shown as "—"), among them the shopping list, meals and week plan, budget and export. Add items, or decide to leave them out.
- [ ] `docs/android.md` is behind the iPhone code in several places, for example how shelf prices are read. The last section of the checklist lists what it misses.
- [ ] Four things there look like slips in the iPhone app. Decide them before copying them.

**First steps after the gate:**

- [ ] Compare `docs/parity-checklist.md` with what changed on iPhone since the commit in its header.
- [ ] AND-001: the project, and the shared logic running the same fixtures.
- [ ] AND-002: a whole trip on an Android phone, without an account.

**Set up a laptop:** clone this repo. The commands are in `AGENTS.md`.
