# RW2HA — UX Plan & Technical Architecture

> **Skills applied:** `/agency-ux-architect`, `/agency-ux-researcher`, `/agency-persona-walkthrough-specialist`, `/ui-ux-pro-max`, `/design-system`, `/agency-behavioral-nudge-engine`
> **Note:** Persona walkthroughs are qualitative UX simulations used to surface friction early and guide design decisions.

---

## 1. Architecture & Design System Foundation

### 1.1 Three-Layer Token Architecture
- **Primitive tokens (`AppPrimitives`):** Raw hex values, 8pt spacing scale (`4, 6, 8, 12, 16, 20, 24, 32`), radius scale (`8, 12, 16, 24`), type sizes (`28, 20, 16, 14, 12`), animation durations (`100, 200, 300, 600, 800 ms`).
- **Semantic tokens (`AppColors`, `AppSpacing`, `AppRadius`, `AppTypography`):**
  - Brand: `primary (#B3122D)`, `primaryDark (#8A0E22)`, `primaryTint (#FCE8EB)`
  - Neutrals: `ink (#111111)`, `text (#1B1B1F)`, `textMuted (#6B6F76)`, `background (#F6F5F3)`, `surface (#FFFFFF)`, `border (#E7E5E1)`
  - Status (semantic, never accent): `success (#1F9D55)`, `warning (#D98A00)`, `danger (#D92D20)`, `dangerTint (#FDECEA)`
  - Spacing decreases inward: `outerPadding (20) > sectionGap (24) > headingToContent (12) > cardPadding (16) > elementGap (8) > tinyGap (6)`.
- **Component tokens:** `AppTopBar` (56 px + status bar, 4 variants), `AppCard` (16 px radius, 1 px `#E7E5E1` border, optional soft shadow blur 16 @ 6% opacity), `StatusChip` (tinted background + icon + text), `AppButton` (48 px min height, crimson primary / outlined secondary).

### 1.2 Information Architecture & Navigation
- **5 Root Tabs:** Home (`الرئيسية`), Garage (`جراجي`), Shop (`المتجر`), Rewards (`المكافآت`), Profile (`حسابي`).
- **Bottom Nav Hidden On:** Product detail, Cart, Checkout, Add/Edit Car, Add/Edit Document, Add Past Service, Book Service flow.
- **RTL & Localization:** Arabic (`ar`, RTL) default with instant toggle to English (`en`, LTR) in Profile. All layout uses `EdgeInsetsDirectional` and `AlignmentDirectional`. Latin digits (`0-9`) in both languages with tabular figures (`FontFeature.tabularFigures()`) for prices, km, and points.

### 1.3 Behavioral Nudge Strategy
- **Cognitive Load Reduction:** Home capped at 5 blocks; max 4 quick actions; overdue/expiring alerts surfaced as single actionable rows rather than notification dumps.
- **Goal-Gradient & Momentum:** Maintenance progress bars, free-shipping progress bar (1,500 EGP threshold), oil-change punch card (5th free), and 3-step checkout/booking progress bar.
- **Peak-End Celebrations:** Self-drawing checkmark + points count-up on order confirmation; smooth bar reset + green checkmark on "Mark as done"; punch card pop + gentle FREE pulse.

---

## 2. User Personas

### Persona 1 — Karim (28, Cairo)
- **Vehicle:** Kia Sportage 2023 (white, Cairo plates)
- **Language & Device:** Arabic-first (RTL), fast thumb navigation on mobile (390x844), normal text scale (1.0)
- **Psychology:** Impatient, avoidant of fluff, quick decider. Hates sign-up walls and hunting through menus.
- **Primary Goals:** Check next service status in < 5s, update odometer after highway trips, buy compatible oil/filters fast, redeem points effortlessly.
- **Primary Fears:** Buying the wrong part for his car, missing an oil change and voiding warranty, wasting time in a slow checkout.
- **Trust Triggers:** "Fits my car" compatibility badge, exact total price upfront (VAT included), instant visual updates.

### Persona 2 — Mona (42, Giza / New Cairo)
- **Vehicle:** Hyundai Elantra 2021 (silver, Giza plates)
- **Language & Device:** Bilingual Arabic/English; switches language mid-session when reading technical part names or invoices.
- **Psychology:** Organized, slightly anxious about compliance and paperwork (traffic fines for expired car license or insurance). Values clarity and clean records.
- **Primary Goals:** Track license/insurance expiry with 30-day reminders, locate past invoices quickly, share receipts with her husband/accountant, switch language without losing form/checkout state.
- **Primary Fears:** Driving with an expired license, hidden fees on invoices, losing her checkout progress when switching language.
- **Trust Triggers:** Clear status chips (Valid / Expiring soon / Expired), itemized VAT invoices, predictable reminders on Home.

### Persona 3 — Hassan (55, Alexandria / Cairo)
- **Vehicle:** Kia Sportage 2023 / family car
- **Language & Device:** Arabic-first, **system text scale 1.6x**, low tech comfort, prefers 360x800 compact viewports with large readable typography.
- **Psychology:** Cautious, easily overwhelmed by dense screens or small tap targets. Needs clear step indicators and zero price surprises.
- **Primary Goals:** Book a service appointment with zero clipped text, complete a cash-on-delivery checkout with exact final total on the Pay button.
- **Primary Fears:** Accidentally tapping the wrong button, unreadable truncated Arabic text, surprise delivery fees at the door.
- **Trust Triggers:** Large 48 px+ buttons, "Step X of 3" progress header, exact total shown on CTA ("Pay 1,250 EGP"), easy undo/cancel.

---

## 3. Scenario Walkthroughs (S1–S10)

| ID | Persona | Scenario | Taps | Persona Inner Monologue & Analyst Assessment (LIFT / Fogg) | Friction Identified | Fix Applied |
|----|---------|----------|------|----------------------------------------------------------|---------------------|-------------|
| **S1** | Karim | Open app & see next service status in < 5s | **0 taps** | *"Nice, no login screen. I immediately see my Sportage and that Brake Pads are overdue."* — LIFT: Clarity ↑, Distraction ↓. Fogg: Signal visible immediately. | Splash delay > 1s would stall Karim. | Seeded in-memory state on launch; short 400 ms brand splash or direct Home entry with immediate active-car status card. |
| **S2** | Karim | Update odometer after trip; oil bar shifts amber -> red | **3 taps** (Update odometer -> enter km -> Save) | *"I drove to Sokhna, let me put 46,500. Boom, Engine Oil just went red — 500 km over."* — LIFT: Relevance ↑. Fogg: High Ability. | Entering Arabic digits `٤٦٥٠٠` could fail numeric parsing; accidental lower km entry could corrupt history. | Postel's Law digit normalizer (`٠-٩` -> `0-9`); block lower values with clear error + explicit "Correct a mistake" confirm toggle. |
| **S3** | Karim | Buy cabin filter for his car, apply coupon, use points, pay COD in < 2 min | **9 taps** (Shop -> Filters -> Product -> Variant -> Add -> Checkout -> Apply coupon + Points -> Next -> Next -> Pay) | *"Says 'Fits my car', variant is a button not a tiny dropdown, and the sheet stays open so I can go straight to Checkout."* — Cialdini: Authority + Clarity. | Auto-jumping to cart feels jarring; hidden shipping fee causes drop-off. | Persistent Add-to-Cart bottom sheet; free-shipping bar (1,500 EGP) + exact VAT-inclusive total on Pay CTA. |
| **S4** | Mona | Add car license with expiry date, 30-day reminder, see alert on Home | **6 taps** (Home Quick Action Documents -> Add -> fill fields -> toggle 30d -> Save -> Home) | *"Easy. Now it shows 'Expiring soon' and when I go back Home, the alert strip reminds me right at the top."* — LIFT: Anxiety ↓. | Selecting date & car needs minimal fields; reminder alert must sync immediately. | Shared `AppState` notifies Home alerts strip and Notifications list immediately when a document is saved inside its reminder window. |
| **S5** | Mona | Find last month's invoice and share it | **3 taps** (Home Quick Action Invoices -> tap invoice -> Share) | *"I can filter by Paid or search the invoice number, see the VAT breakdown clearly, and tap Share."* — LIFT: Clarity ↑. | Long invoice lists hard to scan without status chips or search. | Status filter chips (All/Paid/Unpaid/Refunded) + search by invoice number + itemized VAT line + mock Share/PDF snackbars. |
| **S6** | Mona | Switch to English mid-checkout without losing state | **3 taps** (or Profile -> Language -> back to Checkout) | *"I switched to English to double-check the payment labels, and my cart, address, coupon, and step are all still there!"* — LIFT: Anxiety ↓. | Keeping checkout state inside widget-local `State` would wipe it on locale/route rebuild. | Store checkout draft (step, contact, delivery, payment, coupon, points toggle) inside persistent `ShopProvider` above `MaterialApp`. |
| **S7** | Hassan | At text scale 1.6x, book a service with no clipped text, then complete checkout | **5 taps** (Booking) + **6 taps** (Checkout) | *"The letters are big and nothing is cut off. Every step tells me where I am and the button shows the exact price."* — Fogg: Ability ↑. | Fixed-height cards, unexpanded `Row`s, and bottom nav labels clip at 1.6x scale. | Cap bottom nav label scale at 1.3x; use `Flexible`/`Expanded`, `Wrap`, scrollable containers, and `minHeight: 48` (never fixed height) on buttons/cards. |
| **S8** | Any | Sold-out product: tap "Notify me" or "Order anyway", see similar products | **2 taps** (Product -> Notify me / Order anyway) | *"Out of stock, but I can still reserve it or pick a similar filter right below — no dead end."* — LIFT: Urgency ↑, Anxiety ↓. | Hiding sold-out products or disabling all CTAs creates a dead end. | Keep sold-out items visible with crossed-out variant chips, "Notify me" toggle, "Order anyway, ships later" option, and "Similar products" row. |
| **S9** | Any | Wrong coupon -> expired coupon -> valid coupon | **3 tries** in Cart/Rewards | *"First one says code not found, second says expired, third applies 10% off immediately."* — LIFT: Clarity ↑. | Generic "Invalid coupon" message frustrates users. | Distinct validation states: `notFound`, `expired`, `alreadyUsed`, `belowMinimum` (shows exact EGP needed), `valid`; 250 ms horizontal shake on error. |
| **S10** | Any | Add second car & switch between cars; maintenance & shop compatibility follow | **4 taps** (Garage -> + Add -> fill -> Save -> switch tab) | *"Switched to Elantra and all maintenance bars and the 'Fits my car' badges in the Shop updated automatically."* — Tesler's Law. | Disconnected car state between Garage and Shop breaks mental model. | Single `activeCarId` in `GarageProvider` consumed by Home, Garage, Book Service, and Shop compatibility badge. |

---

## 4. User Flows (Mermaid)

### F1. First Launch
```mermaid
flowchart TD
    A["App Launch"] --> B["Seed Local Mock Repositories"]
    B --> C{"Active Car Exists?"}
    C -- "Yes (Seeded)" --> D["Home Screen (Active Car + Alerts + Next Service)"]
    C -- "No (All Cars Deleted)" --> E["Home Empty Car Banner -> Add Car CTA"]
```

### F2. Add Car
```mermaid
flowchart TD
    A["Garage Screen"] --> B{"Car Count < 5?"}
    B -- "No" --> C["Show Max 5 Cars Snackbar"]
    B -- "Yes" --> D["Tap + Add Car"]
    D --> E["Add Car Flow (Brand, Model, Year, Plate, Color, Odometer)"]
    E --> F{"Fields Valid?"}
    F -- "No" --> G["Shake Field + Inline Error"]
    G --> E
    F -- "Yes" --> H["Save Car + Seed 4 Default Maintenance Items"]
    H --> I["Set Active Car + Return to Garage"]
```

### F3. Update Odometer
```mermaid
flowchart TD
    A["Garage / Home Next Service Card"] --> B["Open Update Odometer Sheet"]
    B --> C["Enter Reading (Arabic or Latin Digits)"]
    C --> D["Normalize Digits"]
    D --> E{"Value >= Current Odometer?"}
    E -- "Yes" --> F["Save Reading -> Recalculate All Bars & Status Chips"]
    F --> G["Update Home Alerts & Notifications"]
    E -- "No" --> H["Show Lower-Reading Error + Offer Correct a Mistake"]
    H --> I{"User Confirms Correction?"}
    I -- "No" --> C
    I -- "Yes" --> F
```

### F4. Buy a Part
```mermaid
flowchart TD
    A["Shop Screen"] --> B["Search or Filter Category"]
    B --> C{"Matches Found?"}
    C -- "No" --> D["Empty Search State -> Clear Filters CTA"]
    C -- "Yes" --> E["Product Detail (Fits My Car Badge)"]
    E --> F{"In Stock?"}
    F -- "No" --> G["Notify Me / Order Anyway / Similar Products"]
    F -- "Yes" --> H["Pick Variant Button -> Tap Add to Cart"]
    H --> I["Persistent Add-to-Cart Sheet (Keep Shopping / Checkout)"]
    I -- "Keep Shopping" --> E
    I -- "Checkout" --> J["Cart (Free-Shipping Bar, Coupon, Points Toggle)"]
    J --> K{"Cart Empty?"}
    K -- "Yes" --> L["Empty Cart State -> Browse Shop CTA"]
    K -- "No" --> M["Checkout Step 1: Contact -> Step 2: Delivery -> Step 3: Payment"]
    M --> N["Order Confirmation (Self-Drawing Check + Points Count-Up)"]
    N --> O["Auto-Create Invoice + Add Earned Points"]
```

### F5. Coupon Validation
```mermaid
flowchart TD
    A["Cart / Rewards Coupon Input"] --> B["Enter Code & Tap Apply"]
    B --> C{"Code Exists?"}
    C -- "No" --> D["Error: Invalid Code + Shake"]
    C -- "Yes" --> E{"Already Used?"}
    E -- "Yes" --> F["Error: Coupon Already Used + Shake"]
    E -- "No" --> G{"Expired?"}
    G -- "Yes" --> H["Error: Coupon Expired + Shake"]
    G -- "No" --> I{"Subtotal >= Min Order?"}
    I -- "No" --> J["Error: Add X EGP More to Use Code + Shake"]
    I -- "Yes" --> K["Apply Discount (Capped at Max) -> Recalculate Points & Total"]
```

### F6. Document & Expiry Reminder
```mermaid
flowchart TD
    A["Documents Screen"] --> B{"List Empty?"}
    B -- "Yes" --> C["Empty State -> Add Document CTA"]
    B -- "No" --> D["Sorted List by Nearest Expiry"]
    D --> E["Tap Add Document"]
    E --> F["Select Type, Number, Issue/Expiry Dates, Car, Reminder Windows"]
    F --> G{"Expiry > Issue & Required Filled?"}
    G -- "No" --> H["Shake + Inline Validation Error"]
    G -- "Yes" --> I["Save Document -> Compute Status Chip"]
    I --> J{"Inside Reminder Window or Expired?"}
    J -- "Yes" --> K["Surface Alert on Home & Notifications"]
    J -- "No" --> L["Show Valid Chip in Documents List"]
```

### F7. Maintenance Done
```mermaid
flowchart TD
    A["Garage Maintenance List"] --> B["Tap Maintenance Item"]
    B --> C["Item Detail Sheet (Last Service, Interval, Progress)"]
    C --> D["Tap Mark as Done"]
    D --> E["Reset Progress Bar to 0% + Chip Turns Green with Check"]
    E --> F{"Is Item Engine Oil?"}
    F -- "Yes" --> G["Advance Oil Punch Card (Pop Animation / FREE Unlock)"]
    F -- "No" --> H["Update Home Alerts"]
    G --> H
```

### F8. Language Switch
```mermaid
flowchart TD
    A["Any Screen (Including Mid-Checkout)"] --> B["Navigate to Profile -> Language"]
    B --> C["Select Arabic (RTL) or English (LTR)"]
    C --> D["LocaleProvider Updates MaterialApp Locale"]
    D --> E["Layout Mirrors Instantly (Directional Insets & Icons)"]
    E --> F["All Provider State Preserved (Cart, Checkout Draft, Active Car)"]
```

### F9. Book Service
```mermaid
flowchart TD
    A["Garage -> Book Service"] --> B["Step 1: Multi-Select Service Types (Active Car Pre-Selected)"]
    B --> C{"At Least 1 Selected?"}
    C -- "No" --> D["Show Select Service Prompt"]
    C -- "Yes" --> E["Step 2: Pick Date & Time Slot"]
    E --> F["Step 3: Pick Branch"]
    F --> G["Confirmation Summary + Add to Reminders"]
    G --> H["Add Reminder Notification + Return to Garage/Home"]
```

---

## 5. Friction Points & Mitigations

1. **Arabic numeral input in odometer/phone/quantity fields:** Normalize Eastern Arabic digits (`٠١٢٣٤٥٦٧٨٩`) to Western Latin digits (`0123456789`) on every numeric input (Postel's Law).
2. **Text scale 1.6x overflow (Hassan):** Avoid fixed heights on cards/buttons; use `Flexible`/`Expanded`, `Wrap` for chips/metadata, and cap bottom nav label scale at `1.3`.
3. **State loss on language switch (Mona):** Keep locale in a top-level `LocaleProvider` and all feature state (including checkout steps & form controllers/drafts) in top-level `ChangeNotifier` providers so switching `ar` <-> `en` never resets progress.
4. **Sold-out dead ends:** Display sold-out items with crossed-out variant buttons, "Notify me", "Order anyway, ships later", and a horizontal "Similar products" strip.
5. **Color-only status ambiguity:** Every status badge (OK, Due soon, Overdue, Valid, Expiring soon, Expired) combines tinted surface + Material Symbol icon + explicit text (e.g., `"200 km over"`). Maintain >= 24 px separation between red status bars and crimson CTAs.
6. **Accidental deletion:** Every deletable list (cars, documents, cart items, saved coupons) offers a 5-second Undo snackbar and cleanly transitions to an actionable empty state when the last item is removed.
