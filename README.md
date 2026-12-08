# RW2HA — Car Service Center Prototype (Flutter)

A front-end-only Material 3 Flutter prototype for **RW2HA**, a car service center app for car owners in Egypt supporting **Arabic (RTL)** and **English (LTR)** with seeded in-memory mock data, zero network dependencies, and code-drawn visuals.

## Quick Start

```bash
flutter pub get
flutter run
```

To preview at mobile dimensions in Chrome:

```bash
flutter run -d chrome
```

To verify static analysis:

```bash
flutter analyze
```

## Features & Screens

1. **Home (`/home`)** — Greeting & active car chip, live alerts strip (overdue maintenance & expiring/expired documents), Next Service Due card with Update Odometer CTA, 4 Quick Actions, and horizontal Offers & News panel.
2. **Notifications (`/notifications`)** — Live alert feed for overdue maintenance, expiring documents, bookings, and order confirmations; tap navigates directly to the related screen; swipe-to-dismiss with 5-second Undo.
3. **Garage (`/garage`)** — Multi-car switcher (up to 5 cars), car overview card with edit/delete + Undo, live odometer update bottom sheet (Arabic/Latin digit normalization + lower-reading guard + "Correct a mistake"), Book Service button, urgency-sorted maintenance schedule with detail sheet & "Mark as done", Add Past Service, Add Custom Item, and Service Center contact card.
4. **Add / Edit Car (`/garage/car/new`, `/garage/car/:id`)** — Flow-bar form with brand, model, year, plate, color, and odometer; auto-seeds 4 default maintenance items.
5. **Add Past Service (`/garage/past-service/:carId`)** — Manual service log that resets the corresponding maintenance bar and creates a service invoice when cost is entered.
6. **Book Service Flow (`/book-service`)** — 3-step Flow Bar (Service types multi-select, Date & time slot, Branch) with active car pre-selected, confirmation checkmark, "Add to reminders", and cancel option.
7. **Shop (`/shop`)** — Single search bar, value headline, category chips, skeleton cross-fade, product grid with "Fits my car" and "Sold out" badges, and "Load more" pagination.
8. **Product Detail (`/shop/product/:id`)** — Transparent top bar (cart hides on scroll down), swipeable pinch-to-zoom gallery with counter & thumbnails, button variants (crossed-out sold-out states), 4 key spec icon tiles, collapsible full specs, persistent Add-to-Cart bottom sheet, sold-out Notify Me / Order Anyway + Similar Products.
9. **Cart (`/shop/cart`)** — Free-shipping progress bar (1,500 EGP threshold) with 1 suggested add-on, quantity limits (max 10 or stock), Undo delete, full coupon validation (valid, invalid, expired, used, below minimum), points redemption toggle (up to 50% after coupon), and 14% VAT-included breakdown.
10. **Checkout (`/shop/checkout`)** — 3-step guest flow (Contact, Delivery, Payment) with tappable completed steps, billing = shipping default, persistent state across language switches, exact total on Pay button, and self-drawing checkmark confirmation with auto-created invoice and earned points.
11. **Rewards (`/rewards`)** — Dark premium points card (100 pts = 10 EGP), animated 5-slot oil-change punch card (with pulsing FREE slot), and 3-tab segmented view: Coupons (Available/Used/Expired + input + Copy/Apply/Undo delete), Refer (`RW2HA-KARIM26` + Copy/Share + 3 steps), and month-grouped History.
12. **Invoices (`/invoices`, `/invoices/:id`)** — Search by number, status filter chips (Paid/Unpaid/Refunded), service & shop types, itemized detail with 14% VAT line, and mock PDF/Share actions.
13. **Documents (`/documents`, `/documents/new`, `/documents/:id`)** — Expiry-sorted document tracker (National ID, Driving License, Car License, Insurance, Other), status chips (Valid/Expiring soon/Expired), 30/14/7-day reminder toggles, optional placeholder photo, Undo delete, and on-device demo privacy note.
14. **News (`/news`, `/news/:id`)** — Featured offer card, category filter chips (Offers, Tips, Service center), article detail, and bookmark toggle.
15. **Profile (`/profile`)** — User details, instant Arabic (RTL) / English (LTR) switcher preserving full app state, notification preferences, quick links (Invoices, Documents, News), and About RW2HA.

## UX Laws Applied Per Screen

| Screen | UX Laws Applied | How It Drives the Design |
| --- | --- | --- |
| **Home** | Pareto, Hick, Von Restorff, Zeigarnik | Next service visible in 0 taps (< 5s); max 4 quick actions; single crimson CTA ("Update odometer"); unfinished checkout resume banner. |
| **Notifications** | Serial Position, Jakob, Doherty | Most recent/critical alerts at top; familiar swipe-to-dismiss with 5s Undo; instant tap-through routing. |
| **Garage** | Serial Position, Von Restorff, Postel, Peak-End | Most urgent maintenance item first; overdue item is the sole red card; Arabic/Latin digit odometer normalization; smooth bar reset + punch card celebration on "Mark as done". |
| **Add/Edit Car & Past Service** | Postel, Fitts, Goal-Gradient | Flexible Egyptian plate & digit parsing; 48+ px thumb-zone Save CTA; flow progress bar. |
| **Book Service Flow** | Goal-Gradient, Tesler, Peak-End | "Step X of 3" progress header; active car pre-selected; self-drawing checkmark confirmation + one-tap reminder. |
| **Shop** | Hick, Tesler, Doherty, Aesthetic-Usability | Single search bar below top bar; automatic "Fits my car" compatibility badge; 600 ms shimmer skeletons; clean 2-column code-drawn cards with "Load more". |
| **Product Detail** | Miller, Fitts, Jakob, Von Restorff | 4 key spec icon tiles before collapsed full specs; button variants (no dropdowns); sticky bottom crimson CTA; persistent Add-to-Cart sheet; zero dead ends on sold-out items. |
| **Cart** | Goal-Gradient, Tesler, Doherty, Jakob | Free-shipping progress bar with 1 quick add-on; auto-capped points redemption; optimistic quantity updates & 5s Undo delete. |
| **Checkout** | Goal-Gradient, Tesler, Postel, Peak-End | 3 named tappable steps; billing = shipping default; Egyptian phone normalization; self-drawing checkmark + points count-up confirmation. |
| **Rewards** | Goal-Gradient, Miller, Peak-End, Similarity | Dark points card + 5-circle oil punch card; 3-view segmented control & month-grouped history; pop animation & FREE pulse; consistent status chips. |
| **Invoices** | Miller, Similarity, Pareto | Status filter chips + search by number; uniform status chips; 1-tap Share & PDF export. |
| **Documents** | Serial Position, Zeigarnik, Similarity | Sorted by nearest expiry; missing-photo reminder nudge; semantic Valid/Expiring soon/Expired chips (icon + tint + text). |
| **News** | Miller, Proximity & Common Region | Category filter chips; featured card + clean list cards; instant bookmark feedback. |
| **Profile** | Jakob, Proximity, Doherty | Standard grouped settings cards; instant RTL/LTR toggle preserving checkout, cart, and active car state. |

## Documentation

- [docs/UX_PLAN.md](docs/UX_PLAN.md) — Personas, scenarios S1–S10, Mermaid flows F1–F9, and friction mitigations.
- [docs/DESIGN_REVIEW.md](docs/DESIGN_REVIEW.md) — Visual, RTL, text-scale, animation, and scenario audit results.
