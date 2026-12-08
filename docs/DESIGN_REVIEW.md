# RW2HA — Design Review & Reality Check

> **Skills applied:** `/impeccable`, `/high-end-visual-design`, `/design-taste-frontend`, `/apple-design`, `/emil-design-eng`, `/find-animation-opportunities`, `/agency-evidence-collector`, `/agency-accessibility-auditor`, `/review-animations`, `/agency-ui-finish-gate-reviewer`, `/agency-reality-checker`
> **Verification environment:** Live Flutter Web (`http://127.0.0.1:8085`, CanvasKit) in Chrome at `390×844` and `360×800`, Arabic (RTL) and English (LTR), plus `flutter analyze` static verification.

---

## 1. Visual & Layout Checklist

| Check | Status | Notes / Evidence |
| --- | --- | --- |
| **390×844 Arabic (RTL) — Root Tabs (Home, Garage, Shop, Rewards, Profile)** | **PASS** | Inspected live in Chrome. Zero yellow/black overflow stripes, zero console errors, proper RTL mirroring, clean spacing and card alignment. |
| **360×800 English (LTR) — Home, Garage, Shop** | **PASS** | Inspected live in Chrome (`final_step_43.png`). 2-column Shop grid, wrapped headline, car switcher, maintenance cards, and bottom nav fit cleanly with zero clipping. |
| **Selected `ChoiceChip` checkmark contrast (Shop, Rewards, Invoices, News)** | **FIXED** | Live screenshot showed a dark default checkmark icon inside `#111111` selected chips (poor contrast). Added `showCheckmark: false` to dark selected `ChoiceChip`s in `shop_screen.dart`, `rewards_screen.dart`, `invoices_screen.dart`, and `news_screen.dart`. |
| **Text scale 1.0 (Arabic & English)** | **PASS** | Inspected live in Chrome at both `390×844` and `360×800`. |
| **Text scale 1.6 (live Chrome rendering)** | **NOT CHECKED** | Flutter Web CanvasKit ignores browser CSS zoom for `MediaQuery.textScalerOf`; requires an Android/iOS emulator or explicit `MediaQuery` override to visually inspect live. Code-level guards are implemented: bottom nav clamped at `1.3x`, Shop grid falls back to 1 column on narrow screens at `>= 1.5x`, no fixed-height cards/buttons, `Flexible`/`Expanded`/`Wrap` used throughout. |
| **Top bar consistency (4 variants, fixed 56 px + safe area)** | **PASS** | Single `AppTopBar` widget used on every screen (`root`, `detail`, `productDetail`, `flow`), identical height, 48 px tap targets aligned to 20 px glyph inset. |
| **Bottom nav hidden on detail/flow screens** | **PASS** | Verified in `app_router.dart`: Product Detail, Cart, Checkout, Car Form, Past Service, Document Form, and Book Service use `_rootNavigatorKey` outside `StatefulShellRoute`. |
| **One crimson CTA per screen & >= 24 px status-to-CTA gap** | **PASS** | Verified on Home (`Update odometer`), Garage (`Update odometer` crimson, `Book service` outlined), and `MaintenanceDetailSheet` (`AppSpacing.statusToCtaGap = 24`). |
| **Status never conveyed by color alone** | **PASS** | `StatusChip` always combines tinted surface + Material Rounded icon + explicit text (e.g., `200 km over` / `متأخرة 200 كم`). |
| **Tap targets >= 48 px** | **PASS** | `AppPrimaryButton`, `AppSecondaryButton`, `AppTopBar` icons, car tabs, variant buttons, and profile rows enforce `minHeight: 48` / `48×48`. |
| **Empty states reachable via delete + 5s Undo** | **PASS** | Code-verified across Garage (`deleteCar`), Cart (`removeCartItem`), Documents (`deleteDocument`), Notifications (`deleteNotification`), and Coupons (`deleteCoupon`). |
| **Animation timing & reduced motion** | **PASS** | Verified in `app_tokens.dart`, `motion_widgets.dart`, `animated_progress_bar.dart`, `app_router.dart`: press 100 ms, small 200 ms, sheet/page 300 ms, progress/check 600 ms, count-up 800 ms; all respect `MediaQuery.disableAnimationsOf(context)`. |
| **Language switch preserves state** | **PASS** | Inspected live in Chrome: switching `العربية` -> `English` in Profile mirrored the entire UI immediately; `AppState` (active car, cart, checkout draft) lives above `MaterialApp.router`. |
| **Screen reader (VoiceOver / TalkBack) live test** | **NOT CHECKED** | Requires physical iOS/Android device or OS screen reader harness. Semantic labels are attached to `AppTopBar` actions, `AppPrimaryButton`, `AppSecondaryButton`, `CopyActionButton`, `StatusChip`, `Rw2haLogo`, and bottom nav items. |

---

## 2. Design Engineering Review (Before / After)

| Before | After | Why |
| --- | --- | --- |
| Selected `#111111` `ChoiceChip` rendered default dark checkmark on dark fill | `showCheckmark: false` on dark `ChoiceChip`s | Eliminates WCAG 1.4.3 contrast failure observed in live Chrome screenshot (`final_step_43.png`). |
| 140 redundant `const` keywords & 2 unused `lang` variables in initial build | Cleaned via `dart fix --apply` & targeted edits | `flutter analyze` now passes with 0 errors, 0 warnings, 0 infos. |
| Default `lib/core/l10n/generated/` lint infos | Excluded generated l10n directory in `analysis_options.yaml` | Keeps static analysis focused on authored source files. |

---

## 3. Scenario & Flow Audit (S1–S10 vs F1–F9)

| Scenario | Flow | Live / Code Status | Observed Taps / Result |
| --- | --- | --- | --- |
| **S1** Karim sees next service in < 5s | F1 | **PASS (Live)** | 0 taps on Home; `Kia Sportage 2023 • 45,600 كم` and `Brake Pads • 200 km over` immediately visible. |
| **S2** Karim updates odometer; bar recalculates live | F3 | **PASS (Live)** | 3 taps on Garage (`Update odometer` -> `45850` -> `Save`); Brake Pads shifted `200 km over` -> `450 km over` and Engine Oil shifted `400 km left` -> `150 km left` live. |
| **S3** Karim buys cabin filter with coupon + points + COD | F4 | **PASS (Code)** | Full flow implemented: persistent Add-to-Cart sheet, Cart free-shipping bar + coupon + 50%-capped points, 3-step Checkout, Confirmation with auto-Invoice & earned points. |
| **S4** Mona adds car license with 30-day reminder -> Home alert | F6 | **PASS (Code)** | `AppState.saveDocument` immediately surfaces documents inside their reminder window in Home alerts strip & Notifications. |
| **S5** Mona finds invoice and shares it | — | **PASS (Code)** | Invoices screen has search by number, status chips, detail VAT breakdown, and Share/PDF mock snackbars. |
| **S6** Mona switches to English mid-checkout without losing state | F8 | **PASS (Live + Code)** | Live language switch verified; checkout draft (`checkoutStep`, contact, delivery, payment) persists in `AppState`. |
| **S7** Hassan books service & completes checkout at 1.6x text scale | F9 / F4 | **NOT CHECKED (1.6x Live) / PASS (Flow)** | 3-step Book Service flow + 3-step Checkout implemented with responsive non-clipping layouts; 1.6x visual check requires native device/emulator. |
| **S8** Sold-out product -> Notify me / Order anyway + Similar products | F4 | **PASS (Code)** | 2 seeded sold-out products (`p_8`, `p_16`) stay visible with crossed-out variants, `Notify me`, `Order anyway, ships later`, and `Similar products`. |
| **S9** Wrong coupon -> expired coupon -> valid coupon | F5 | **PASS (Code)** | Distinct error messages + 250 ms horizontal shake for `notFound`, `expired`, `alreadyUsed`, `belowMinimum` (`BIG20`), and `valid` (`WELCOME10`). |
| **S10** Add second car & switch cars -> maintenance & shop follow | F2 | **PASS (Code)** | Single `activeCarId` drives Home, Garage, Book Service pre-selection, and Shop `"Fits my car"` badges. |

---

## 4. Final Static Verification

- `flutter analyze`: **0 issues found** (clean exit code `0`).
- Zero test files in repository (`test/` removed per hard constraints).
- Zero network images or external image assets; all visuals drawn in code.
