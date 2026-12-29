# Parity checklist: iPhone to Android

One row is one thing the ScanIt iPhone app does today that a person can notice, or that protects their data. Rows come from the Swift code at `4ac9112 2026-12-13` (`git log -1 --format='%h %cs' -- scanit scanit-core`), not from the plans. If that command prints something newer, read the diff and update the rows first. When a row and the code disagree, the code decides.

**No Android code exists.** The start is blocked by **GATE-002** (10 strangers have finished a trip; the hard rule in `AGENTS.md`) and **REL-004** (the iPhone app is live on the App Store; the `Needs` of AND-001). Check both in `BACKLOG.md` before writing any Android code.

**Ticking:** tick a row only when a named test or flow asserts it, or when a recorded side-by-side check with the iPhone passed. Write the name of the test, flow or recording in the pull request. Code that looks finished is not a reason to tick.

- **AND-**: the `BACKLOG.md` item whose text covers the row. `—` means no AND- item covers it yet: add one, or decide to leave it out, before the port is called complete.
- **How**: `U` unit or integration test, `M` device flow, `S` side by side with the iPhone. A fixture name means the shared vectors in `scanit-core/Fixtures/`. "No fixture" means the cases are only in the Swift tests.
- **iPhone source**: a type or file name in `scanit/` or `scanit-core/`.
- Stack, auth and release are in `docs/android.md`. INS-xx definitions, wording and limit states are in `DESIGN.md`. They are not repeated here. `DESIGN.md` also has things the app does not do: a welcome screen, "about 2 items" left, a Settings screen, and a top 10 of products (the app shows 5). They have no row.

## Shared maths

| ☐ | Behaviour | iPhone source | AND- | How |
|---|---|---|---|---|
| ☐ | EAN-13, EAN-8, UPC-A, UPC-E, Code 128 and GS1 QR codes for one product give the same 14-digit key; a bad check digit or any other QR stays as raw text | `BarcodeNormalizer` | AND-001 | U `barcodes.json` |
| ☐ | In-store codes (starting 2 or 02, or EAN-8 starting 0 or 2) are recognised, and never looked up online or compared between stores | `ScannedCode.isInStore` | AND-001 | U `barcodes.json` for recognising them; the rest has no fixture |
| ☐ | Money is whole minor units with 0, 2 or 3 decimals by currency; two currencies are never added or converted | `Money` | AND-001 | U, no fixture |
| ☐ | Label text gives a price in comma, dot and symbol forms, with small raised cents; per-kg prices and bare numbers are not prices | `PriceParser` | AND-001 | U `prices.json` |
| ☐ | The biggest print wins, then the label under the barcode; an unclear label or a multi-buy ("3 for 5.00") never fills in a price | `PriceParser` | AND-001 | U `prices.json` |
| ☐ | Limit: near from 80 %, over only above 100 %, a limit of 0 means none | `LimitStatus` | AND-001 | U, no fixture |
| ☐ | INS-01 to INS-10 give the same numbers | `InsightsCalculator` | AND-001 | U `insights.json` |
| ☐ | INS-11 to INS-14 give the same numbers, and "nothing compared" is not a saving of 0 | `Savings.swift` | AND-001 | U `savings.json` |
| ☐ | Meal cost, in total and per serving; the week is the sum of the rounded meal costs | `MealCost`, `PlanCost` | AND-001 | U `meal-cost.json`, `plan-cost.json` |
| ☐ | A week becomes merged list lines in whole packs, rounded up once | `PlanList` | AND-001 | U `plan-list.json` |
| ☐ | List cost per store: most lines priced first, then cheapest, so a store never wins by missing prices | `ListCost` | AND-001 | U `list-cost.json` |
| ☐ | A typed store name finds its chain by whole words; the longest match wins | `ChainCatalog`, `chains.json` | AND-001 | U, no fixture |
| ☐ | Sync rows read and write the same JSON (the iPhone has the types only, no sync yet) | `SyncWire.swift` | AND-003 | U `sync-push.json` |

## Data on the phone

| ☐ | Behaviour | iPhone source | AND- | How |
|---|---|---|---|---|
| ☐ | A trip in progress is still there, with its total and limit, after the app is killed | `SessionStore` | AND-002 | U, M |
| ☐ | There is never more than one trip in progress | `SessionStore.startTrip` | AND-002 | U |
| ☐ | Deleting hides a row but keeps it, and every change marks the row as not synced | `SyncedRecord` | AND-002 | U |
| ☐ | A whole trip works in airplane mode, with no offline message | `ScannerScreen`, `ProductEnricher` | AND-002 | M |
| ☐ | "60", "60,50" and "60.50" work in every region; letters, minus signs and two separators are refused | `MoneyInput` | AND-002 | U |

## Start a trip

| ☐ | Behaviour | iPhone source | AND- | How |
|---|---|---|---|---|
| ☐ | Four tabs: Trip, Plan, History, Insights; the empty Trip tab shows the mascot, the last trip and Start shopping at the bottom | `RootView`, `TripView` | AND-002 | S |
| ☐ | Up to 8 recent stores as chips, last used preselected; with no store yet, the name field is ready | `TripStartOptions`, `StartTripSheet` | AND-002 | U, M |
| ☐ | The limit is optional; Start stays off without a store or with a bad limit | `StartTripSheet` | AND-002 | M |
| ☐ | Limit chips "Last" and "Usual" (90-day average, rounded up to a whole unit) in the chosen currency only | `TripStartOptions` | AND-002 | U |
| ☐ | A new store offers the country's chains: one tap names and tags it, a second tap clears the tag | `StartTripSheet` | AND-002 | M |

## Trip in progress

| ☐ | Behaviour | iPhone source | AND- | How |
|---|---|---|---|---|
| ☐ | Big total, limit bar and "€17,20 left" or "€3,40 over"; green, amber, red, and always words too | `TripTotalHeader` | AND-002 | S |
| ☐ | One warning haptic on reaching 80 % and one error haptic on going over; going back down is silent; also in the scanner | `SessionStore.feedback` | AND-002 | U, M |
| ☐ | Cart newest first; tap edits price and quantity (1 to 99); swipe deletes; the total follows | `ActiveTripView`, `EditItemSheet` | AND-002 | M |
| ☐ | A row shows photo or placeholder, name, printed code, "2 × €0,99" and a clock for a remembered price | `CartItemRow` | AND-002 | S |
| ☐ | "↑ 12% since May" on a row: this store only, 180 days, hidden when it rounds to 0 % | `PriceTrend` | — | U |
| ☐ | Cancel asks first; a cancelled trip is not in History and does not use a free trip | `ActiveTripView`, `SessionStore.cancelTrip` | AND-002 | U, M |
| ☐ | At the largest text size the total shrinks and is never cut; rows and buttons stack | `TripTotalHeader`, `ActiveTripView` | AND-002 | S |
| ☐ | The screen reader speaks the new total after every change, once | `TripTotalHeader` | AND-002 | S |

## Scanner

| ☐ | Behaviour | iPhone source | AND- | How |
|---|---|---|---|---|
| ☐ | A screen explains the camera before the system prompt; its button says "Continue", never "Allow" | `CameraPrimer` | AND-002 | M |
| ☐ | With the camera refused, the scanner says so and opens Settings | `ScannerScreen` | AND-002 | M |
| ☐ | The total and limit stay on top of the camera, and the scanner stays open between items | `ScannerScreen` | AND-002 | S |
| ☐ | With several codes in view, the one nearest the middle scans; right after a scan a neighbour must be clearly aimed at | `BarcodeGate` | AND-002 | U |
| ☐ | A scanned code stays quiet until it was out of view for 2 s, or is tapped | `BarcodeGate`, `DataScannerView` | AND-002 | U, M |
| ☐ | A code seen while a sheet was open is scanned when it closes | `BarcodeGate` | AND-002 | U |
| ☐ | A price remembered at this store is added on the scan, with no tap | `ScannerScreen` | AND-002 | M |
| ☐ | Otherwise the shelf label is read with no tap, up to 3 times, with "Type it" and Cancel on screen | `ScannerScreen` | AND-002 | M |
| ☐ | One clear label price is added; several open the sheet with price chips | `ScannerScreen`, `LabelPriceOffer` | AND-002 | U, M |
| ☐ | No price found opens the sheet with the keypad ready; cancelling a read does not hold up the next product | `ScannerScreen` | AND-002 | M |
| ☐ | An item added with no sheet shows a banner for 6 s: price, where it came from, Undo, Edit | `AddedItemBanner` | AND-002 | M |
| ☐ | Undo removes the item and forgets its price, so a misread is not added again | `SessionStore.undoAdd` | AND-002 | U |
| ☐ | Sheet: name, photo, code, price, quantity 1 to 99, "Add · total"; Add stays off without a price | `ConfirmItemSheet` | AND-002 | M |
| ☐ | "€1,79 at Aldi · 12 Oct" when another store's newest price (90 days, same currency) is lower | `PriceMemory.cheapestElsewhere` | AND-002 | U |
| ☐ | A light haptic on the scan and a success haptic on an add with no sheet | `ScannerScreen` | AND-002 | S |
| ☐ | The label photo is read on the phone and never saved or sent | `ShelfPriceReader` | AND-002 | M |

## Price memory

| ☐ | Behaviour | iPhone source | AND- | How |
|---|---|---|---|---|
| ☐ | The newest price seen at this store is used; another store's price never is | `PriceMemory.lookup` | AND-002 | U |
| ☐ | Every added or corrected price is kept as a new sighting; none is overwritten | `SessionStore` | AND-002 | U |
| ☐ | Each item records where its price came from: label, label then changed, label corrected later, typed or remembered | `PriceSourceResolver`, `SessionStore.update` | AND-002 | U |

## Finish and history

| ☐ | Behaviour | iPhone source | AND- | How |
|---|---|---|---|---|
| ☐ | Finish is off while the cart is empty; the summary shows total, items, change since the last trip at this store and the 3 biggest lines | `TripSummary`, `TripSummarySheet` | AND-002 | U, S |
| ☐ | The till total is optional and is kept however the summary closes, except by Undo finish | `TripSummarySheet` | AND-002 | M |
| ☐ | Undo finish makes the trip the active one again | `SessionStore.undoFinish` | AND-002 | U, M |
| ☐ | History groups trips by month, newest first, with one total per currency; this month is on top | `MonthGroup`, `HistoryView` | AND-002 | U, S |
| ☐ | A past trip can be corrected: its total, the month's total and the remembered price follow | `TripDetailView` | AND-002 | U, M |
| ☐ | The saving shows on the summary, the past trip and its History row; paying more is said in words, never as a minus; nothing shows when nothing was compared | `TripSavingSummary` | — | U |
| ☐ | "Could have saved" names one store with its own amount | `TripSavingSummary` | — | U |

## Share and export

| ☐ | Behaviour | iPhone source | AND- | How |
|---|---|---|---|---|
| ☐ | The shared picture has store, date, total, limit result and item count, and never what was bought; a saving only when there is one | `TripShareContent` | — | U |
| ☐ | The picture is 1080 × 1350 and looks the same in dark mode and at any text size | `TripShareCard` | — | S |
| ☐ | CSV: finished trips only, one row per item, decimal point in every region; a name that looks like a formula is made plain text | `TripExport` | — | U |

## Shopping list

| ☐ | Behaviour | iPhone source | AND- | How |
|---|---|---|---|---|
| ☐ | Blank and repeated lines are ignored; from 2 letters, up to 5 past purchases are offered | `ShoppingList` | — | U |
| ☐ | A scan ticks one line: the same barcode, else a typed line whose words match the name, also when the name arrives later | `ShoppingList.tick`, `ProductEnricher` | — | U |
| ☐ | The trip screen lists what is still to get; ticked lines leave the list on Finish | `ActiveTripView`, `ShoppingList.clearDone` | — | U, M |
| ☐ | Cost by store: the best 3, how many items each has no price for, and how many have none anywhere | `ShoppingListSheet`, `ListEstimate` | — | S |
| ☐ | "Start trip at Lidl" opens the start sheet at that store with the estimate, rounded up, as the limit; another store swaps it unless it was typed; hidden during a trip | `TripPrefill`, `StartTripSheet` | — | M |
| ☐ | The list is frozen as the plan at the start; the summary says planned, spent and what was not on it, or that there was no price to compare with | `ShoppingSession.keep`, `TripPlanSummary` | — | U |

## Meals and week plan

| ☐ | Behaviour | iPhone source | AND- | How |
|---|---|---|---|---|
| ☐ | A meal has 1 to 12 servings and ingredients of 1 to 20 packs; the same ingredient again adds a pack; an empty meal is thrown away on close | `MealBook`, `MealEditor` | — | U |
| ☐ | Cost says "at least" when an ingredient has no price, and "No prices yet" when none has | `MealRow`, `PlanView` | — | S |
| ☐ | The week starts on the phone's first weekday, and a planned day does not move with the time zone | `PlanWeek` | — | U |
| ☐ | One meal per lunch or dinner: a new one replaces it; deleting a meal takes it off the plan | `MealPlan`, `MealBook.delete` | — | U |
| ☐ | Copying last week fills only the empty slots, with the same servings | `MealPlan.copy` | — | U |
| ☐ | Add to list: what is marked at home stays off and is remembered; adding the week twice does not double it | `MealPlan.addToList`, `ShoppingList.merge` | — | U |

## Insights and budget

| ☐ | Behaviour | iPhone source | AND- | How |
|---|---|---|---|---|
| ☐ | Before 3 finished trips there is only progress ("1 of 3 trips done") and Start shopping | `InsightsProgress` | AND-004 | M |
| ☐ | Tiles for this month, this week, average trip and under limit; week or month switches store, category and top 5 products | `InsightsView`, `HeadlineTiles` | AND-004 | M, S |
| ☐ | Price rises, cheapest stores (5 each), basket change and till gap show only when there is data | `InsightsView` | AND-004 | S |
| ☐ | Apart from the budget rows, everything is in the newest finished trip's currency | `InsightsSource` | AND-004 | U |
| ☐ | Savings tile, with a 6-month trend once 2 months were compared (no bar for a month with nothing compared), and the 3 stores where you'd save most | `SavingsTile`, `MonthSavingSummary`, `SaveMostRows` | — | U, S |
| ☐ | One monthly budget per currency, with the trip's limit colours; finished trips count; kept after a restart | `BudgetStore`, `MonthlyBudgetRow` | — | U, M |

## Locked phone

| ☐ | Behaviour | iPhone source | AND- | How |
|---|---|---|---|---|
| ☐ | Store, items, total, limit bar and what is left show on the locked phone and change with every edit | `TripLiveActivity`, `TripActivityController` | AND-004 | M |
| ☐ | It goes on Finish or Cancel, is not doubled after a restart, and the trip works the same when it is turned off | `TripActivityController` | AND-004 | M |

## Product names and photos

| ☐ | Behaviour | iPhone source | AND- | How |
|---|---|---|---|---|
| ☐ | Name and photo arrive after the add and never delay it; a known product is named at once, also offline | `ProductEnricher` | — | U |
| ☐ | Offline lookups wait, and run after the next add, on opening the app and when the network returns | `ProductEnricher`, `ConnectivityMonitor` | — | U, M |
| ☐ | An unknown product is asked for again after 7 days; a name already on an item is never overwritten | `ProductEnricher` | — | U |
| ☐ | The sheet credits Open Food Facts when it shows its name or photo (their licence asks for it) | `ConfirmItemSheet` | — | S |

## Unlock

| ☐ | Behaviour | iPhone source | AND- | How |
|---|---|---|---|---|
| ☐ | The paywall is off today: no limits, and the store is not contacted | `PaywallPolicy.launch`, `ScanItApp` | AND-006 | U |
| ☐ | Switched on: 4 trips a calendar month, checked only when starting one; a trip in progress always finishes | `PaywallPolicy`, `TripView` | AND-006 | U, M |
| ☐ | Switched on: the newest 10 trips show and the rest are one locked row; nothing is deleted | `PaywallPolicy`, `HistoryView` | AND-006 | U, M |
| ☐ | Buying or restoring unlocks at once and works offline; a refund locks again; waiting and failed purchases say so | `PurchaseStore`, `PaywallSheet` | AND-006 | U, M |

## The rest

| ☐ | Behaviour | iPhone source | AND- | How |
|---|---|---|---|---|
| ☐ | A system shortcut opens the scanner during a trip, else the start sheet, and the free-trip check still applies | `StartShoppingIntent` | — | M |
| ☐ | The rating ask comes after a kept trip: the first one, then after 3 different days, at most once in 120 days | `ReviewPrompter` | — | U |
| ☐ | About shows the version, the community link and the stores, where a chain can be set, or taken from a suggestion | `AboutSheet`, `StoresView` | — | M |
| ☐ | Event names match, and no event carries an amount or a product name | `AnalyticsEvent` | — | U |

## Meant to differ on Android

Do not open a bug for these.

| iPhone | Android | Source |
|---|---|---|
| Live Activity and Dynamic Island | Ongoing notification, with a progress chip on newer versions | `docs/android.md`, Differences |
| `.warning` and `.error` haptics | Android's own constants, with a vibration fallback | `docs/android.md`, Differences |
| The camera view highlights codes itself | Our own overlay from the ML Kit boxes | `docs/android.md`, Differences |
| Apple sign-in is native (planned, no code yet) | Web flow through the API | `docs/android.md`, Auth |
| Apple's scanner and text reader | CameraX and ML Kit, so label reads will not be identical; the parser must be | `docs/android.md`, Stack |
| System colours and controls | Material 3 with dynamic colour off | `docs/android.md`, Stack |
| Unlock bought on the App Store | Its own Play purchase; not shared between phones | `ARCHITECTURE.md`, Purchases |

## In the iPhone code, not in docs/android.md

Decide each one before or during AND-002. No decision is recorded today.

- **Whole features:** the Plan tab and meal screens (only their maths is named), monthly budget, shopping list screen, planned against spent, share picture, CSV export, system shortcut, rating ask, the stores screen, and the community link.
- **`ListCost` and `list-cost.json`** are missing from its shared-logic list; `barcodes.json`, `insights.json`, `sync-push.json` and `labels.json` are not named either.
- **No shared vectors** exist for `LimitStatus`, `Money` or `ChainCatalog.match`. Move the Swift cases to JSON before porting them.
- **`labels.json` is empty with a floor of 0**, so passing it proves nothing yet. Its reads will come from Apple's text reader; ML Kit needs a recording of its own.
- **Adding with no tap**, and the scan rules in `BarcodeGate`. A straight port of the camera callbacks could add items twice.
- **Light and success haptics** in the scanner.
- **Product lookups** send the barcode to Open Food Facts and load its photo. The Data safety form has to take that into account, and the client name sent with the lookup says "iOS".
- **Phones that cannot read labels** go straight to the keypad on the iPhone. Android needs its own rule for weak cameras.
- **The turning 3D mascot**, still when motion is reduced. Its model file is Apple's format.
- **Portrait only, phone only.** English only, with amounts and dates in the phone's format.
- **Names on screen:** the app says "ScanItNow" and "ScanItNow Unlimited"; `docs/android.md` says "ScanIt Unlimited".

Android only, and also undecided: newer versions ask for permission before an app may show notifications, which the locked-phone total needs.

These look like slips in the iPhone app. Ask before copying them:

- With 3 finished trips in different currencies, Insights says "3 of 3 trips done" but stays locked: progress counts all trips, the lock only one currency.
- History puts a trip in the month it started, Insights in the month it ended.
- Undo finish does not bring back the ticked list lines that Finish cleared.
- Undo on the scanner banner leaves the list line ticked.
