# Changelog

All notable changes to SceneSplit are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.15.0] - 2026-12-29

### Added

- Single expense share & settlement telemetry: Expense Detail screen now features an AppBar Share icon to export an individual expense as either a branded PNG receipt card (`SingleExpenseShareCard`) or clean structured text, with dedicated `expense_shared` Mixpanel telemetry (capturing expense ID, scene, format, split type, payer count, and debt count), plus `expense_detail` source tracking when settling debts directly from the expense.
- Per-expense settlement breakdown: Expense Detail screen now includes a dedicated "Who owes whom (for this expense)" section using simplified min-transfer debts, with tap-to-settle support that opens the settlement sheet prefilled with the debt.
- Expense list telemetry: New `expense_list_expanded` and `expense_list_view_all` Mixpanel events capture scene name, total expense count, member count, and visible item count when users expand the in-place expense list or open the full expense list.
- Screen view & form intent telemetry: New `group_detail_opened`, `group_form_opened`, `expense_detail_opened`, `expense_form_opened`, `settlement_form_opened`, `member_breakdown_opened`, `settlement_list_expanded`, and `settlement_list_view_all` events track which surfaces users reach and which forms they open, closing the funnel between intent and the existing create/save events.

### Changed

- Migrated UI imports from the deprecated `package:flutter/material.dart` to `material_ui` / `cupertino_ui`; bumped `google_fonts` to ^9.0.0.
- Expense detail split breakdown clarity: Replaced the ambiguous `also paid` subtitle on split shares with exact per-person net impact indicators (`gets back X` in positive green, `owes X` in negative red, or `settled`).
- Expense list pagination clarity: Group detail now shows a "Showing X of Y" caption above the list so the visible and total counts are explicit, and the expand button is labelled plainly "Show more" instead of a decrementing remaining count. The same fix applies to the settlements list and the scene report lists.

### Fixed

- Home "You will get" / "You will give" totals no longer add amounts from different currencies into one figure; each currency is now shown on its own line.

## [1.14.0] - 2026-09-29

### Added

- Comprehensive product telemetry suite: Integrated Mixpanel tracking across full app lifecycle, including Scene Reports (`report_opened`, `report_shared`, `report_filter_applied`, `report_sort_changed`), in-app calculator usage (`calculator_used`), complete CRUD lifecycle events for Groups (`group_created`, `group_edited`, `group_deleted`), Expenses (`expense_created`, `expense_edited`, `expense_deleted`), People (`person_created`, `person_edited`, `person_deleted`), Settlements (`settlement_created`, `settlement_edited`, `settlement_deleted`), and Profile/About interactions (`currency_changed`, `profile_name_updated`, `feedback_initiated`, `privacy_policy_opened`, `terms_of_service_opened`, `rate_app_clicked`, `share_app_clicked`, `more_apps_clicked`).
- Standardized currency telemetry: Expense events now reliably transmit explicit `currency_code` alongside integer cents (`amount_cents`) with zero async context dependencies.
- Analytics documentation & architecture: Added dedicated `lib/services/analytics/` module with canonical `AnalyticsEvents` constants, typed tracking methods, and full event catalog in `README.md`.

### Changed

- Expense and report share images now show the `logo_mark` before the SceneSplit brand name in the footer, matching the balance share card.

## [1.13.0] - 2026-09-28

### Added

- Scene reports dashboard & export: Comprehensive in-app analytics screen featuring interactive date presets and custom ranges, member filtering, real-time search, date sorting, and progressive pagination. Includes 1-tap branded image sharing (`GroupReportShareCard`) and full formatted plain-text export.
- Editable settlement dates: Settlements now support custom and past dates with a date picker in `RecordSettlementSheet` and persisted SQLite storage.
- Selected members counter: Real-time counter (e.g. `3 selected`) displayed on scene creation and edit headers.
- Enhanced test coverage & organization: Feature-aligned test suite structure with edge-case tests covering cyclic debt cancellation, uneven split remainders, and report search filtering.

### Changed

- Scene report summary & debt overview: Redesigned hybrid KPI hero card dynamically adapting between total group spending and individual net balance, paired with clean who-owes-whom settlement cards and `$0  Settled` status.
- Streamlined expense & settlement tile layouts: Aligned title and amount on a single row, formatted dates with abbreviated weekdays, added dedicated note badges, and matched layout consistency across group detail and report screens.
- Alphabetical member sorting: Members across scene creation, editing, and group detail screens are now sorted alphabetically (A to Z) with "You" pinned at top.
- Modular report architecture: Decomposed report features into a dedicated, maintainable subfolder structure (`lib/features/groups/reports/`).

## [1.12.0] - 2026-09-16

### Added

- In-app calculator: added a calculator button in the expense amount input field that opens a quick keypad for summing and evaluating bill amounts directly.
- Activity timestamp on Home screen group cards with day, date, and localized time (e.g. `Today, 2:30 PM`, `Yesterday, 4:15 PM`, `Mon, 2:30 PM`, `Thu, Nov 20, 2025`).

### Changed

- Home screen group cards are now sorted automatically by most recent activity (expenses, settlements, or group creation).
- Simplified Home group card to a 2-row layout: Group title and balance amount on top, activity date/time and direction label below.
- Settled group cards on the Home screen now display only the currency symbol and zero amount on the primary row without the "Settled up" text label.
- Group detail balance card: updated settled state to display the zero amount (`$0` / `Rs 0`) on the right with a streamlined checkmark icon and improved horizontal spacing for mobile screens.
- Developer tools: resetting data in debug mode immediately resets bottom navigation index back to Home.

## [1.11.1] - 2026-09-15

### Fixed

- Respect group `showDecimals` setting in the shared balance image card ("WHO OWES WHOM" and "EXPENSE SHARES").

## [1.11.0] - 2026-09-11

### Added

- "More apps" tile in About screen linking to developer apps page.
- Theme-adaptive app logos: added `logo_light.png` (brand dark navy "Scene") and `logo_dark.png` (white "Scene") across loading, onboarding, and about screens.
- Added `logo_mark` to Home AppBar header and balance share card image footer.
- Debug developer tools: moved developer section below the app section in Profile and added a "Clear & reset all data" option with confirmation dialog to wipe database and restart fresh from onboarding (visible only in debug mode).

### Changed

- Updated app icons across Android, iOS, macOS, Web, and Play Store assets using the new branded teal-to-navy gradient and centered logo mark.
- Removed redundant duplicate `logo.png` asset in favor of `logo_light.png`, reducing app package size.
- Renamed review launcher to `rateApp` which directly opens the store listing.

### Fixed

- "Rate SceneSplit" in About screen now opens the store listing URL directly instead of relying on the in-app review dialog.
- Removed unused `in_app_review` package dependency.

## [1.10.0] - 2026-09-01

### Added

- Flexible in-app updates: Google Play In-App Updates on Android, and a dismissible App Store prompt on iOS when a newer version is available.
- Categorized emoji picker bottom sheet for scene custom emoji selection (food, travel, activities, home, finance, smileys) with direct type/paste input fallback.
- Per-scene decimal formatting setting: scenes can toggle whether to display decimals/cents, with smart defaults based on the chosen currency (e.g. whole numbers for PKR, INR, JPY and decimals for USD, EUR, GBP).

### Changed

- Scene creation and edit: the entire member list tile is now tappable to toggle selection.

## [1.9.0] - 2026-08-18

### Added

- Scene expenses: share a date-range list as an image or as text from scene detail or the expenses screen (who paid, people included, amounts). Text includes a “By person” running total of each member’s shares.

### Changed

- Scene net card is a white single-row card; amount stays green or red; labels are “You get” / “You give”.

## [1.8.0] - 2026-08-17

### Added

- Mixpanel events for settlements, bottom-nav tabs, Balances pair/filter usage, person detail opens, app share, review prompts, and backup export/import.

### Changed

- Who-owes-whom (scene detail, Balances, person detail, share card) lists the fewest transfers that settle each scene, instead of bill-linked pairwise debts.

## [1.7.0] - 2026-08-11

### Added

- Bottom navigation: Scenes, Balances, and Profile tabs.
- Balances tab: cross-scene who-owes-whom with Whom defaulting to You, optional Who filter, Clear, and pair drill-down with per-currency / per-scene totals and settle.
- Balances hero: Whom/Who POV with per-currency owed / owe totals, counterparty breakdown on tap, and Net footer when both people are selected and both directions are open.
- Startup bootstrap screen shows the SceneSplit logo above the spinner (readable in light and dark mode).

### Fixed

- Pair balance “View shares” row: Material wrapper so ink/splash works under AppCard (removes Flutter assertion).
- AppCard always wraps content in Material so ListTile/ExpansionTile ink isn’t hidden under the card fill (fixes person detail scene cards).

### Changed

- Pair balance screen is a relationship view: both open directions between the people, scenes for either direction, and a Net footer only when both sides are open in the same currency.
- Balances filter: compact Who → Whom chip and sheet (Anyone empty state, “{name} (you)” for you, Clear + Show results).
- Balances list: one card per person-pair with You’re owed / You owe badges, dashed scene divider, and multi-currency totals.
- Home: New scene moved from FAB to AppBar +; Scenes tab uses a home icon.
- Scene detail: recent settlements and expenses with See all; settlement rows use the same card layout as expenses; settled hero uses a normal surface card.
- Expense/settlement list titles use “{scene} · Expenses/Settlements”.
- Person detail: “total debt” / “total credit” instead of “will give” / “gets”.

## [1.6.0] - 2026-08-07

### Added

- Scene detail: share Who Owes Whom as an image (with expense share totals) via the system share sheet for WhatsApp and similar apps.
- People → person detail: balances across scenes with per-scene currency, who-owes-whom, expense shares, and settle.
- Person detail header: per-currency will-give / gets totals (no cross-currency merge).

### Changed

- Privacy Policy and Terms: disclose optional balance image share, correct Mixpanel name/scene fields, and use “scenes” wording.
- Member share breakdown sheet: person header with avatar, top-only total summary, expense count/percent meta, and share-of-expense rows.
- People list: swipe left for edit/delete with a swipe hint; person detail app bar uses an overflow menu for edit/delete; clearer person header.
- Scene detail: swipe-to-delete hint under settlements and expenses.
- Who-owes-whom suggestions follow shared expenses (pay the people on your bills), with only A↔B offsets — not fewest-transfer matching across the group.
- Renamed user-facing “groups” to “scenes” (home, create/edit, empty states) so containers read as trips, dinners, and shared activities.

## [1.5.0] - 2026-08-05

### Added

- Tap a member in group expense breakdown to see which expenses make up their share.

### Changed

- Group expense breakdown pie: tapping a slice highlights that member (and legend row) with name and percent in the center.

## [1.4.0] - 2026-08-03

### Added

- Debug-only demo data seeder (`lib/dev/demo_seed.dart`) with Profile “Load demo data” and optional `--dart-define=SEED_DEMO=true` for empty databases.
- Play Store marketing assets under `store/play/` (feature graphic, light/dark screenshots, AI phone mockups).
- Mixpanel product analytics with typed `AnalyticsService` events (`app_opened`, `sign_up_completed`, `group_created`, `expense_created`, `language_changed`) and local-user identify (id + name); `locale_code` on People / super properties.

### Changed

- Privacy Policy updated to disclose Mixpanel product analytics.
- Letter-based currency symbols (e.g. Rs, CHF) format with a space before the amount; glyph symbols ($ €) stay tight.

### Fixed

- Home “You will get / You will give” summary halves stay equal height when one amount is much longer.

## [1.3.0] - 2026-07-31

### Added

- App localization (Flutter gen-l10n) for English, Spanish, French, German, Portuguese (Brazil), Hindi, Arabic, and Japanese, with a Profile language override (or follow the device).
- Share app action (Profile and About) via `share_plus` with localized pitch plus Play Store / web links.
- Multi-payer expenses: a bill can be paid by more than one person (equal or exact amounts), with balances credited from each payer.
- Shared member select tiles on Add expense for Paid by and Split.
- Case-insensitive duplicate name prevention when adding or renaming people.
- Responsive desktop layout for onboarding on web.
- App download links and refreshed README screenshots; project LICENSE.
- Manual `workflow_dispatch` triggers on release workflows; iOS release job restored for manual runs.
- Deploy tagged web releases to GitHub Pages.

### Changed

- Expense schema migrates from single `paidById` to an `ExpensePayers` table (schema v3).
- App settings schema v4 adds persisted `localeCode`.
- Money formatting/parsing is locale-aware via `intl`.
- Section headers use title case with a short accent and optional subtitles.
- Standardized GitHub Release asset names and refreshed web favicons / PWA icons.
- Moved CI and release contributor notes into `CONTRIBUTING.md`.

## [1.2.0] - 2026-07-15

### Added

- Appearance setting for system, light, or dark theme (persisted and applied before first frame).
- Expense total on group detail, editable settlements, and category breakdown pie chart.
- Web builds with Drift WASM assets; backup UI gated appropriately on web.

### Changed

- Profile screen split into dedicated section widgets.
- macOS uses Swift Package Manager only (CocoaPods removed).
- GitHub Releases and annotated tags now publish notes from `CHANGELOG.md`.

### Fixed

- Cold-start loader no longer flashes the light theme when dark mode is selected.

## [1.1.0] - 2026-07-10

### Added

- Database backup export and import.
- In-app legal screens for privacy policy and terms of service.
- Live validation for exact and percentage expense splits.
- Profile settings hub with dedicated People, Data & backup, and About screens.

### Changed

- Polished currency picker and settled balance card.
- Reorganized profile into hub-and-spoke navigation with app version footer.

### Fixed

- Long expense notes no longer overlap on the expense detail screen.
- Paid-by tiles on add expense now use theme-aware colors in dark mode.

## [1.0.0] - 2026-07-08

### Added

- Initial release: group expense splitting, balances, settlements, and offline storage.
