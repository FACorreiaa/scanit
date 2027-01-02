# ScanIt — Design

Status: first draft by an agent, 2026-10-09. **Every visual decision here is a proposal; the owner
keeps the verdict.** ScreensDesign research was not possible (the MCP needs a Pro subscription), so
the references below come from well-known patterns, not recorded screens. Re-check them when the
MCP is available (backlog item DES-002).

## Design rule

The user is standing in an aisle, often with one hand on a trolley. So:

1. **The total is the hero.** It is visible on every trip screen, big and in tabular digits.
2. **One-handed.** Primary actions sit in the bottom third. Nothing important is top-left.
3. **Two taps per item at most** when the price is remembered: scan, then confirm.
4. **The limit speaks in colour and haptics, not in modals.** Never block a scan to warn about the limit.
5. **Calm, not gamified.** No streaks, no confetti for spending less. Numbers, plainly.

## Wording

- **The action is a verb:** "Start shopping".
- **The thing is a trip:** "Trip finished", "Average trip", "4 trips this month".
- **Never "session"** in the UI. That is the code's name (`ShoppingSession`). Owner decision, 2026-10-09.

## Information architecture

Tab bar with 4 tabs (Plan joined with MEAL-002). Settings live behind the avatar in the History and Insights headers (not built yet).

Tab roots have **no large title** (owner, 2026-10-21): the tab bar already names the screen, so each
one opens on its content. Pushed screens and sheets keep an inline title when it carries
information (store name, "New trip"). Every empty state ends in the next action, full width, in the
bottom third.

| Tab | Purpose | Opens on |
| --- | --- | --- |
| **Trip** | Start shopping. The active trip becomes the whole tab. | Mascot, "Ready to shop?", last trip; **Start shopping** pinned bottom |
| **Plan** | The week's lunches and dinners, and what the week costs. **Meals** live here. | This week: its cost on top, then each day |
| **History** | Past trips, newest first, grouped by month with the month's total. | This month's spend and trip count |
| **Insights** | Numbers and charts (catalogue below). | Headline tiles; before 3 trips, progress ("1 of 3 trips done") and what unlocks |

## Flows

### 1. First launch (no account)

1. One welcome screen: "See what your trolley costs before the till". Single **Start** button.
2. **Camera primer** screen explaining why, shown before the system prompt (we get one chance at the system prompt). Its button names the next step without asking for permission, for example **Open the scanner** (draft wording, UIX-010; the code still says "Continue"), and never "Allow camera": App Review rejected that wording under guideline 5.1.1(iv) (2026-11-20). If the camera is denied, the scanner says so and links to Settings.
3. Land on the Trip tab, empty state with a large **Start shopping** button.

There is no sign-in on first launch. Sign-in is offered later, in Settings and once on the first trip summary ("Back up your trips").

### 2. Start shopping (sheet, medium detent)

| Field | Behaviour |
| --- | --- |
| Store | Recent stores as chips, plus "New store". The last one used is preselected. |
| Limit | Optional. Number pad, with quick chips from the user's own history (last limit, average trip). Can be left empty. |
| Currency | Taken from the store, and editable. |

The **Start** button sits at the bottom.

### 3. Active trip (Trip tab)

```
┌─────────────────────────────┐
│ Lidl · 14 items        ⋯    │
│                             │
│        €42.80               │  ← hero total, tabular digits
│  ▓▓▓▓▓▓▓▓▓▓▓▓▓░░░  of €60   │  ← limit bar, green → amber ≥80% → red >100%
│  €17.20 left                │
├─────────────────────────────┤
│ Cart (newest first)         │
│  Milk 1L        2 × €0.99   │  swipe: delete · tap: edit qty/price
│  Bread          €1.49   ⟳   │  ⟳ = remembered price
│  …                          │
├─────────────────────────────┤
│   [  ⌁  Scan  ]   Finish    │  ← big scan button bottom-centre
└─────────────────────────────┘
```

### 4. Scanner (full-screen cover)

- The camera fills the screen.
- **Top HUD** is a compact total and limit bar, so the number stays visible while scanning.
- A reticle shows the barcode lock. On lock: a light haptic, the reticle snaps, and the code shows under it.
- **Step 2, price:**
  - **Remembered price:** the item is added on the barcode lock, with no sheet (ADD-001, 2026-11-15). A banner says "Added · €1,99", with "Seen here 12 days ago" on the line under it, for 6 seconds, with **Undo** and **Edit**.
  - **Not remembered:** the shelf label is read without a tap, up to 3 stills, under "Reading the shelf price…", with **Type it** always visible. One clear price is added, with the same banner. Several item prices open the confirm sheet with chips. No price, as on a pack in the hand, opens the confirm sheet with the keypad ready (2026-12-12).
  - **Cheaper elsewhere:** the banner and the confirm sheet show "€1,79 at Aldi · 12 Oct" when another store's newest price for the product (last 90 days) is lower.
- **Confirm sheet** (small detent):
  - product name and photo from Open Food Facts once they arrive, otherwise "Product 5601234…"
  - price, editable
  - quantity stepper
  - big **Add** button at the bottom

  After **Add**, the scanner stays open for the next item, and the HUD total animates up.
- Nothing readable on the stills: the confirm sheet opens by itself with the keypad ready. Nothing stays up that blocks the next scan. To read a label again, cancel the sheet, then tap the highlighted barcode or look away for 2 s. A wrong prefill is corrected in the sheet.
- Several barcodes in view: the one nearest the middle is scanned. A product that was just scanned stays quiet until it has been out of view for 2 s or is tapped.
- Unsupported device (older than A12): barcode-only scanner plus keypad, with the same confirm sheet.

### 5. Limit states

| State | HUD | Haptic | Copy |
| --- | --- | --- | --- |
| No limit | neutral | — | "€42.80" |
| OK (< 80 %) | accent | — | "€17.20 left" |
| Near (≥ 80 %) | amber | `.warning` once on crossing | "€6.10 left · about 2 items" (items estimated from the user's average item price) |
| Over (> 100 %) | red | `.error` once on crossing | "€3.40 over" |

Removing an item that brings the total back under the limit is allowed and silent.

### 6. Finish trip

The **Finish** button shows a summary:

- total
- limit result
- number of items
- difference from the last trip at the same store
- the three biggest-ticket lines
- the saving vs other stores (INS-12) and the missed saving (INS-13), when any product has a price
  from another store (SAVE-002)

From there, **Done** or **Undo finish**.

Saving wording (the same in a past trip, shorter in History rows):

| Case | Finish sheet | History row |
| --- | --- | --- |
| Saved | "Saved €0,60 vs other stores" | "Saved €0,60" |
| Overspent | "€1,46 more than other stores" (never a minus under "Saved") | "€1,46 more than elsewhere" |
| Even | "Same as other stores" | "Same as elsewhere" |
| Missed > 0 | "Could have saved €1,46 at Lidl" (the store that missed most, with its own amount, not the trip's total across stores; "elsewhere" without a name) | — |
| Some products unpriced | footer "Compared on 3 of 4 products" | — |
| No product priced elsewhere | nothing | nothing |

The share card carries "Saved €… vs other stores" only for a real saving; an overspend is never
shared.

Optional field: "Actual till total". It lets the user record what they really paid (the gap is an insight: missed items, wrong prices).

### 7. History → Trip detail

A read-only list of a finished trip. Editing is allowed (people fix prices afterwards). It reuses the cart rows.

### 8. Account (Settings)

- Sign in with Apple and Sign in with Google buttons (both in their official styles). Apple goes first, following the platform norm.
- Sync status line: "Backed up 2 min ago", "3 changes waiting, will sync when you're online", or "Offline".
  It is never shown as an alert. Offline is normal in a supermarket.
- **ScanIt Unlimited** row: shows "Unlocked", or the price and a **Restore purchases** link.
- Export CSV.
- **Delete account**, as a destructive action with a confirmation. The copy says: "Your account and
  cloud backup are deleted. Your trips stay on this phone." The local data is kept.
- Privacy policy and terms links.

### 9. Unlock (paywall)

- **When it appears:** only when the user taps **Start trip** after using the month's free trips, or taps a hidden older trip in History. Never during an active trip, never on launch.
- **Layout:** one sheet. It shows:
  - what the user has done ("You've done 4 trips this month")
  - what unlocking gives: unlimited trips and the full history
  - the one-time price, with "No subscription"
  - a **Unlock** button
  - **Not now** and **Restore purchases** links

  It is dismissable with no penalty. The history list shows hidden trips as a single locked "12 older trips" row, not as missing data.

### 10. Plan (P10, proposal)

Meals → week → list → trip:

1. **Meals:** your own meals, each a name and a list of ingredients. Ingredients come from past purchases (linked to the barcode) or are typed. Built (MEAL-001): a **Meals** sheet, first on the Trip tab, on the Plan tab since MEAL-002. Each meal shows its cost a serving and in total, at the cheapest price seen in 90 days, in whole packs; a meal with unpriced ingredients says "at least". Cost sits above the ingredients because it is why the user plans.
2. **Week:** put meals into days, with servings. "Copy last week" is one tap. Built (MEAL-002): a **Plan** tab (owner, 2026-11-16) with lunch and dinner for each day, one meal per slot, the week starting on the phone's first weekday. The week's cost sits on top, each meal scaled to its servings; "At least" when an ingredient has no price.
3. **List:** "Add to list" merges the week into the shopping list. Pantry items are left out. Built (MEAL-003): **Add to shopping list** on the Plan tab opens a sheet with every line ticked, "2 × Pão de forma" and the meals that need it; untick what is at home, and it starts unticked next week. Packs are rounded up once per line, because the till sells whole packs.
4. **Cost:** the list shows an estimate per store, one row each, with the number of unpriced lines in the footer, from your own prices and Open Prices. Built (MEAL-004, owner verdict 2026-11-19), from your own prices only until OPX-002: a **Cost by store** section under the list's lines, one row per store ("Lidl · €11,26"), top 3, best first. A store's total is the plain sum of its latest price × packs over the last 90 days (the meal-cost rule), for the lines still to get. A store without a price for some lines says "2 items not priced here", and ranks after every store with more lines priced, so it is never offered for being cheaper by missing things. The footer says how many lines have no price anywhere (typed lines, in-store codes, products not seen lately). Per store, not per chain; totals per chain are CMP-002.
5. **Trip:** **Start trip** opens at the cheapest store with the estimate as a limit chip. The summary shows planned vs spent and the saving (INS-12). Built (MEAL-004): **Start trip at Lidl** under the costs, hidden during a trip. It closes the list and goes through the same paywall check as **Start shopping**. The start sheet opens with that store chosen, the estimate rounded up to a whole unit in the limit field, and a "List €12,00" chip first. Choosing another store swaps the limit to that store's estimate, or clears it, unless the user typed their own. Planned vs spent is step 6.

   Owner, 2026-11-19: the estimate fills the limit, even when some lines are unpriced; the list wording stays as built. Known limits:
   - With unpriced lines the estimate is a floor, so the filled-in limit can be too low and the trip can go over it.
   - The estimate is in the newest trip's currency. After a trip abroad the section shows nothing until the next trip at home.

6. **Planned vs spent.** Built (MEAL-005; wording owner 2026-11-25: "the most human possible"). A trip started with **Start trip at …** keeps its plan, frozen at the start: the list's lines and that store's plain estimate (not the rounded limit). The list is ticked and cleared while you shop; the plan is not. The finish sheet and the past trip show a **Your plan** section: "You planned €11,26", then "You spent €3,99 more than planned", "You spent €5,78 less than planned" or "Spot on: exactly what you planned". Then **Not on your list**: what was bought that no plan line answers, by the same rule as ticking (the same code, or a typed line whose words all start a word of the product's name); with more than one, the footer says "€2,88 on things that weren't on your list." Nothing extra shows "You stuck to your list". Known limits:
   - Buying more packs than planned shows only in the difference, not as an extra item.
   - A store with no estimate (a new store, or another currency) has no planned cost: "You hadn't seen prices at this store yet, so there's nothing to compare with." Only the extra items show.
   - Unpriced lines are left out of the planned cost, as in the list: "1 thing on your list had no price here yet, so it isn't counted."
   - The plan is on this phone only. It is not in the sync shape yet (P4).
   - A scanned product with no name (unknown to Open Food Facts, or a weighed in-store code) can never match a typed line, and a line ticked by hand never matches anything. Such items show under **Not on your list** even when they were on it. Hiding them instead risks a false "You stuck to your list". **Owner decision pending.**

No recipe catalogue, no AI. Savings are shown in each trip's currency and never converted. The owner gives the verdict on the screens.

## Insights catalogue

These definitions are the contract. iOS `InsightsCalculator` and the server's `/v1/stats` (P9)
must compute the same thing. "Trip" means a finished session. Amounts are summed per currency
and never converted.

| ID | Number | Definition |
| --- | --- | --- |
| INS-01 | Spent this week / month | Σ trip totals with `endedAt` in the period; delta vs previous period, in % and absolute |
| INS-02 | Average trip | mean trip total over last 90 days |
| INS-03 | Trips under limit | finished trips with a limit where total ≤ limit, ÷ finished trips with a limit, last 90 days |
| INS-04 | Spend by store | Σ trip totals per store, period selectable |
| INS-05 | Top products by spend | Σ (qty × unit price) per GTIN, top 10, period selectable |
| INS-06 | Price change | per GTIN per store: latest observation vs first in the last 180 days, in %. Shown on product rows ("+12 % since May") and as a "biggest risers" list |
| INS-07 | Cheapest store for your regulars | for GTINs bought ≥ 3 times, latest price per store; show where it is lowest and the saving |
| INS-08 | Category split | Σ spend by first Open Food Facts category; unknown is shown as "Other" |
| INS-09 | Till gap | mean (actual till total − scanned total) over trips where the till total was entered |
| INS-10 | Personal basket inflation | weighted price change of the user's regular basket (INS-07 GTINs) over 90 days. Norviq's `PersonalInflationCalculator` is the reference for method |
| INS-11 | Line saving | (reference price − price paid) × quantity. Reference = median of the latest price at each *other* store for the same GTIN, over the 90 days up to the trip's end (so a past trip's saving never moves); with an even count, the mean of the two middle prices rounded half up. Real GTINs only; in-store and opaque codes are skipped. No reference: 0, reported as "unpriced". May be negative |
| INS-12 | Trip saving | Σ INS-11 over the trip, per currency |
| INS-13 | Missed saving | per line, (price paid − cheapest latest price at another store, same window as INS-11) × quantity, only when above 0; also summed per store |
| INS-14 | Month saving | Σ INS-12 over trips with `endedAt` in the month, per currency. A month counts as *compared* only when at least one of its trips had a product priced at another store; a month with trips but nothing compared is not a saving of 0 |

**Savings on Insights (SAVE-003, owner verdict pending).** A full-width tile under the headline
tiles, in the Insights currency:

| Case | Title | Value | Detail |
| --- | --- | --- | --- |
| Saved | "Saved this month" | "€0,60" | "Vs other stores · 3 trips" |
| Even | "Saved this month" | "€0,00" | "Same as other stores · 2 trips" |
| Paid more | "Paid more this month" (never a minus under "Saved") | "€0,82" | "Than other stores · 4 trips" |
| Nothing compared | "Saved this month" | "—" | "Nothing compared yet this month", or "Needs prices from a second store" when no month in the trend was compared |

The trip count is compared trips only. Under it, a 6-month trend once 2 months are compared: one
thin bar per month from a shared baseline, up for a saving, down for paying more, no bar for a
month with nothing compared. This month is in the accent and earlier months in system grey (the
`dataviz` emphasis form). Validated against the tile surface: the accent (#23843B) passes every
check in light (#FFFFFF) and dark (#1C1C1E). The grey (#8E8E93) fails only the chroma floor, as a
de-emphasis grey is meant to; a grey is outside the validator's categorical scope, so it stays an
owner call. Accent vs grey CVD ΔE 12.4 and normal-vision ΔE 18.1, and both are at
least 3:1 against the surface in each mode. VoiceOver reads every month's value.

"Where you'd save most" lists INS-13 summed per store over the same month as the tile, the top 3
stores, each with its own amount ("Lidl · Cheaper for what you bought · €2,32"). It is hidden when
nothing was cheaper elsewhere.

A chart is shown only when its data is meaningful. The minimum is 3 finished trips. Below that, show progress toward 3 trips and what each unlocks, with **Start shopping**. Charts follow the `dataviz` skill.

## Brand (2026-11-05)

Product name **ScanItNow**, tagline **Scan smart. Spend with clarity.**, with a logo mark and a mascot supplied by the owner. Assets, colours and usage
rules are in `brand/README.md`. Short version:

- **App icon:** the logo mark on a dark tile, in both appearances.
- **Launch screen:** the mark on an adaptive background.
- **Mascot:** welcome moments only (empty Trip screen, paywall, web hero), with no disc behind it. ScanBot is 3D and turning slowly on the web hero and the empty Trip screen, and the still PNG everywhere else and whenever Reduce Motion is on.
- **Teal and lime:** the logo only. UI stays on the accessible accent `#23843B`.

## Visual direction (proposal)

- **Native first:** SwiftUI system components, SF Pro (one font design everywhere, including widgets), Dynamic Type everywhere. The hero total is SF Pro **light** at 48 pt scaled with Dynamic Type (`@ScaledMetric`), with `.monospacedDigit()`. Changed from SF Pro Rounded on 2026-10-09 so the app uses a single font design.
- **Colour:** one accent, green `#23843B` in light mode and for prominent buttons. White button text on it is 4.65:1 (WCAG AA). It was `#248A3D` until 2026-10-09; that measured 4.32:1, which fails, and the earlier claim that it passed was wrong. **Dark mode gets its own lighter green for text and tints** (owner, 2027-01-02: the UI rules ask for 4.5:1; the code follows in UIX-001). Today green text on dark ("New store", "Finish") measures 3.6:1. Prominent buttons keep a fill that gives white text 4.5:1. The web uses separate link shades (`#218039` light, `#3CC565` dark). Plus amber and red reserved strictly for the limit states. Neutral greys otherwise. Full dark mode.
- **Materials:** the scanner HUD uses `.ultraThinMaterial` over the camera, so the total stays legible on any background.
- **Motion:**
  - The total rolls up with `.contentTransition(.numericText())`.
  - The limit bar animates width and colour together.
  - Reduce Motion turns both into crossfades.
- **Accessibility:**
  - VoiceOver reads the total and remaining after every add.
  - Colour is never the only signal; there is always a text state.
  - Hit targets are at least 44 pt.

## References (steal tone, not layout)

Unverified via ScreensDesign. Check them in DES-002.

| Reference | What to take |
| --- | --- |
| Apple Wallet / Apple Card | calm money summary, category colours |
| Copilot Money | insights density without clutter |
| Yuka | scan-first product card from a barcode, fast confirmation |
| Bring! / AnyList | shopping-context ergonomics |

## Do not

- Do not force sign-in. Do not paywall the scanner, and never interrupt an active trip with the paywall.
- Do not show offline or sync errors during a trip.
- Do not show a modal while the camera is open, except the confirm sheet.
- Do not convert currencies or guess prices from the internet.
- Do not use red anywhere except "over limit" and destructive actions.
