# Shivkrupa Emporium — Flutter App Build Specification (MVP)

> **Purpose of this document:** this is the single source of truth for building the Flutter customer app. It was written from a frame-by-frame review of three screen recordings of the existing website (shivkrupaemporium.in) plus explicit decisions made by the project owner. Follow it in order. Section 1 is mandatory and comes before any UI or feature code is written.

---

## 1. MANDATORY FIRST STEP — Read the Backend Before Writing Any Code

The backend already exists in this same project directory. **Do not scaffold, guess, or hardcode any feature, model, or endpoint before doing this.**

Before writing a single Flutter screen, provider, or model class:

1. **Locate and open the backend folder.** Identify the framework/language, the entry point, and how routes/controllers are organized.
2. **Enumerate every existing API endpoint.** For each one, note: method, path, request payload, response shape, and auth requirement. Build this into a working notes file (e.g. `docs/backend_api_map.md`) inside the project — this becomes the contract the Flutter data layer is built against.
3. **Enumerate every database model/schema.** Products, categories, subcategories, users, addresses, cart, orders, wishlist, reviews, notifications, banners, coupons — whatever actually exists. Do not assume a model exists because it's common in e-commerce; only build UI for what's real.
4. **Identify what auth already provides.** The owner has confirmed the backend already implements: phone/email + password login, OTP-based login, and Google Sign-In. Confirm the exact request/response contracts for each (OTP send, OTP verify, resend, token refresh, Google token exchange, etc.) and match the Flutter auth flow to them exactly — do not invent a different contract.
5. **Identify what is genuinely missing.** In particular: there is currently **no payment/order-processing API** in the backend. Confirm this directly (check for any `/orders`, `/checkout`, `/payment` routes) rather than assuming — if something partial exists, note it, since it changes what "static" means for that screen (see §9).
6. **Produce a feature matrix** (one row per feature area, columns: "Exists in backend" / "Partial" / "Missing") before writing UI. This matrix determines what is real (wired to live data) vs. static/mock for this MVP. Use §6 of this document as the checklist to run the audit against, and update the tags in §6 based on what you actually find — the tags below are the owner's best guess going in, not a guarantee.

Only after this audit is complete should scaffolding begin.

---

## 2. Project Snapshot

| | |
|---|---|
| **App name** | Shivkrupa Emporium |
| **Brand line** | "Your Neighbourhood Everything Store" / "Jalna's Favourite Store" |
| **Category** | General-store e-commerce (stationery, homecare, earrings/jewellery, gifts, seasonal items, hardware accessories, etc.) — a multi-category local store, not a single-vertical shop |
| **Platforms** | Android + iOS (single Flutter codebase) |
| **State management** | Provider (`ChangeNotifier` + `MultiProvider`/`ChangeNotifierProvider`) |
| **Architecture** | Clean Architecture (presentation / domain / data), feature-first folder structure |
| **Backend** | Existing custom backend, located in the same project directory — see §1 |
| **Auth provider** | Already implemented in the existing backend (OTP, password, Google Sign-In) — no Firebase Auth / Supabase Auth needed |
| **Notifications** | Firebase Cloud Messaging (already the plan — keep it) |
| **Payment (MVP)** | Static/mock UI only — see §9 |
| **Payment (Post-MVP)** | Full backend + frontend integration, both COD and Online payment |

---

## 3. Scope: MVP vs. Phase 2

This MVP is defined as: **every feature the backend already supports, built end-to-end and wired to real data — plus the specific static exceptions below.**

**In MVP:**
- Full auth: password login, OTP login (as a fallback option on the same screen), signup, Google Sign-In
- Full product catalog browsing: home, categories, subcategories, search, filters, sort, pagination
- Product detail, cart, wishlist (if backend has it — confirm in audit)
- Address management (as far as backend supports)
- Push notifications via FCM
- Profile/account management
- Payment screens — **static UI only** (§9)
- Order placement — **static UI only**, unless the backend audit turns up an existing order-creation endpoint independent of payment (see §9 note)

**Explicitly Phase 2 (do not build now, but structure the code so it drops in cleanly later):**
- Real payment gateway integration (Razorpay/Stripe or equivalent) — backend + frontend, both COD and Online
- Real-time delivery-partner location tracking (near-certainly needs new backend work — sockets/location endpoint)
- Order status backend wiring, if it turns out the backend doesn't have it yet
- Ratings & reviews, if backend doesn't have it yet
- Dark mode toggle exposed in UI (theme system should still support both — see §5 — but the toggle itself is not a blocking MVP requirement)
- Multi-language / locale switching (seen as a globe icon on the web header)
- Coupon/promo codes, if backend doesn't have it yet
- Admin-facing features of any kind — the web has a separate admin login; that stays out of this app entirely

---

## 4. Architecture & Project Structure

Clean Architecture, feature-first. Each feature owns its own `data` / `domain` / `presentation` layers; nothing reaches across features directly — shared code lives in `core`.

```
lib/
├── main.dart
├── app/
│   ├── app.dart                     # MaterialApp, MultiProvider root, theme wiring
│   └── router.dart                  # centralized route table / go_router config
├── core/
│   ├── constants/                   # api endpoints, spacing/radius tokens, asset paths
│   ├── theme/                       # ThemeData (light + dark), text styles, colors
│   ├── network/
│   │   ├── api_client.dart          # dio instance, interceptors, base config
│   │   ├── auth_interceptor.dart    # attaches token, handles refresh/401
│   │   └── network_exceptions.dart
│   ├── storage/                     # flutter_secure_storage wrapper (token, user cache)
│   ├── error/                       # Failure classes, error mapping
│   ├── utils/                       # formatters (currency, dates), validators
│   └── widgets/                     # shared widgets: buttons, cards, badges, chips,
│                                     #   loading skeletons, empty states, toasts
├── features/
│   ├── splash/
│   ├── auth/
│   │   ├── data/         (models, remote data source, repository impl)
│   │   ├── domain/       (entities, repository interface, use cases)
│   │   └── presentation/ (screens, AuthProvider, widgets)
│   ├── onboarding/
│   ├── home/
│   ├── catalog/                     # categories, subcategories, listing, filters, search
│   ├── product/                     # product detail, related products
│   ├── cart/
│   ├── checkout/                    # address selection, order review
│   ├── payment/                     # STATIC for MVP — see §9, isolated so it's a clean swap-in later
│   ├── orders/                      # order history, order detail, tracking
│   ├── wishlist/
│   ├── notifications/
│   ├── profile/                     # profile, addresses, settings, support, legal
│   └── shared_widgets_demo/         # (optional) component gallery for dev reference
└── generated/                       # localization / asset generation output, if used
```

**Provider conventions**
- One `ChangeNotifier` per feature (e.g. `AuthProvider`, `CartProvider`, `CatalogProvider`, `ProductDetailProvider`, `WishlistProvider`, `OrderProvider`, `AddressProvider`, `NotificationProvider`, `ThemeProvider`).
- Providers depend on **use cases** (domain layer), never directly on Dio/HTTP — this keeps them testable and keeps the data layer swappable (important for §9, where the payment data source will change from mock to real later without touching presentation code).
- Global/app-wide providers (`AuthProvider`, `CartProvider`, `ThemeProvider`) are registered once at the root `MultiProvider` in `app.dart`. Feature-local providers (e.g. `ProductDetailProvider`) are scoped with `ChangeNotifierProvider` at the point the screen is pushed.

**Networking**
- Single `ApiClient` (Dio) with base URL pulled from a config/env file — confirm the actual base URL and any staging/production split from the backend during the audit.
- Auth interceptor attaches the bearer token from secure storage to every request and handles 401 → token refresh → retry (only if the backend supports refresh tokens — confirm in audit; otherwise 401 → force logout).
- Standard response wrapper (`ApiResult<T>` = success/failure) so providers handle errors uniformly.

**Routing**
- Use `go_router` for named, deep-link-friendly routes (this also sets up product-detail deep linking cleanly for Phase 2 sharing). Guard authenticated routes with a redirect based on `AuthProvider` state.

---

## 5. Design System

Extracted directly from the screen recordings (colors were sampled from actual pixels, not estimated) plus reasonable additions to fill in what a Flutter design system needs but a website doesn't show (elevation, dark theme, etc.).

### 5.1 Color palette

| Token | Hex | Used for |
|---|---|---|
| `primary` | `#DA4C0D` | Primary buttons, links, price highlights, active tab, brand accent |
| `primaryLight` (gradient end) | `#EA6A19` | Gradient start on CTA buttons (`Start Shopping`, `Sign In`, `Create Account`) — gradient runs `#EA6A19 → #DA4C0D` |
| `success` | `#1DCD7F` | "NEW" badge, "In Stock" badge, positive states |
| `info` | `#2A5FE2` | Discount ("% OFF") badge |
| `background` | `#FDF6E9` | App/page background (warm cream) |
| `surface` | `#FFFFFF` | Cards, sheets, inputs |
| `heroGradientStart` | `#FBF4C9` | Hero/banner background gradient start |
| `heroGradientEnd` | `#F9D7AC` | Hero/banner background gradient end |
| `textPrimary` | `#381F0E` | Headings, primary body text (warm near-black, not pure black) |
| `textSecondary` | `#553321` | Descriptions, muted labels, strikethrough MRP |
| `border` | `#F0E4D3` | Card/input borders (light warm-tinted, derive at ~10% opacity of textSecondary if unsure) |
| `error` | `#DC2626` | Form validation, destructive actions (standard red — not directly observed, but needed) |

**Dark theme:** not visible in the recordings beyond a moon-icon toggle existing in the header, so build the `ThemeData.dark()` counterpart using standard dark-mode conversion rules (background → deep warm charcoal e.g. `#1C140D`, surface → `#2A2019`, keep `primary`/`primaryLight`/`success`/`info` accent colors as-is since they read fine on dark backgrounds, flip text colors to light warm tones). The toggle itself is Phase 2 (§3), but wiring `ThemeProvider` + both `ThemeData` objects now costs little and avoids a rework later.

### 5.2 Typography

Closest Google Fonts match to what's on screen: **Poppins** (SemiBold/Bold) for headings and UI emphasis, **Inter** for body copy. Use the `google_fonts` package. If the real brand font is available from the client later, swap it in one place (`core/theme/`).

| Style | Size (sp) | Weight | Notes |
|---|---|---|---|
| `displayHero` | 28–30 | Bold (700) | Hero headline ("Everything You Need, One Place.") — mobile-scaled down from the desktop ~40px |
| `h1` | 22 | Bold (700) | Section titles ("Shop by category", "Explore Categories") |
| `h2` | 18 | SemiBold (600) | Screen/card group titles |
| `h3` | 16 | SemiBold (600) | Product name, list item titles |
| `bodyLarge` | 15 | Regular (400) | Primary body copy |
| `bodyMedium` | 14 | Regular (400) | Descriptions, secondary copy |
| `caption` | 12 | Medium (500), uppercase, +0.5 letter-spacing | Field labels ("FULL NAME", "PHONE NUMBER"), category eyebrow text, breadcrumbs |
| `priceLarge` | 20 | Bold (700) | Current price on product detail |
| `priceStrike` | 13 | Regular (400), line-through, `textSecondary` | MRP/original price |
| `button` | 15–16 | SemiBold (600) | All button labels |

### 5.3 Spacing, radius, elevation

- **Spacing scale (4px base grid):** 4 / 8 / 12 / 16 / 20 / 24 / 32 / 40
- **Radius scale:** `sm` 8, `md` 12, `lg` 16, `xl` 20, `pill` 999 (chips, tab switchers, and search bars are consistently pill-shaped in the recordings)
- **Elevation:** soft, warm-tinted shadows rather than neutral gray — approximate with `primary` at ~6–8% opacity, low blur/spread, y-offset 2–4px. Cards read as flat-with-soft-lift, not heavily shadowed.

### 5.4 Component patterns observed (replicate these exactly)

- **Buttons:** primary CTA = filled gradient (`primaryLight → primary`), full rounded corners (`lg`/`xl`), bold white label, often with a trailing arrow icon (→).
- **Category chips:** pill-shaped, icon + label, active state = filled `primary`-tinted background with white/dark text, inactive = outlined/light.
- **Product card:** image with two possible top-left stacked badges (discount % in `info` blue, "NEW" in `success` green), category eyebrow label in `caption` style + `primary` color, bold product name (2-line clamp), 1-line muted description, price row (`priceLarge` + `priceStrike`), and a bottom-right "ADD" pill button.
- **Stock/status badges:** pill-shaped, `success` background at low opacity with `success` text/icon, e.g. "✓ In Stock".
- **Quantity stepper:** pill-shaped, `primary` filled background, white `−` / count / `+`.
- **Toasts/snackbars:** dark rounded pill, centered icon + short message (e.g. "✅ Added to cart!", "❌ Please fill all required address fields!") — implement as a reusable `AppToast` widget, not default `SnackBar` styling.
- **Progress bar (free delivery):** thin rounded bar, `primary`-filled proportional to progress, paired with a small delivery-truck icon and copy like "Add ₹__ more to unlock Free Delivery" — compute dynamically from cart subtotal and the free-delivery threshold (confirm the ₹99 threshold is not hardcoded — pull from backend config if it exists, else define as a constant).

### 5.5 Iconography & assets

- Use the `product-self-knowledge`-style approach only for actual product imagery: **product images come from the backend/DB** exactly as the site does — do not fabricate placeholder product photos.
- For everything that is **not** in the DB (app logo, wordmark, splash graphic, empty-state illustrations, generic UI icons not tied to a product): use **default Flutter/Material icons** or simple placeholder shapes for now. Do not attempt to recreate the brand logo mark from the video — the real logo asset will be supplied separately. Leave a clearly named placeholder (`assets/images/logo_placeholder.png` or an `Icon(Icons.storefront)` fallback) so swapping in the real asset later is a one-file change.
- Category/nav icons (Homecare, Stationery, Earrings, Gift, etc.) — use Material icons that reasonably match (`Icons.cleaning_services`, `Icons.edit_note`, `Icons.diamond`, `Icons.card_giftcard`, `Icons.umbrella`, `Icons.hardware`, etc.) until real category icon assets are provided.

---

## 6. Full Screen & Feature Inventory

Tags: **[MVP-Live]** = build now, wired to real backend data. **[MVP-Static]** = build now, UI only, no live API (per §9). **[Verify]** = build if the backend audit (§1) confirms support; otherwise treat as Phase 2. **[Phase 2]** = explicitly deferred, do not build now (but don't architect against it either).

### Splash & Onboarding
- App splash screen with logo + brand colors, decides route (session check → Home or Auth) **[MVP-Live]**
- Onboarding carousel (2–3 skippable slides) **[MVP — optional, low priority, skip if time-constrained]**

### Authentication
- Login screen: phone/email + password, **with an "use OTP instead" toggle/link** on the same screen (per owner decision — OTP is a fallback alongside password, not a replacement) **[MVP-Live]**
- OTP request screen (enter phone/email → send code) **[MVP-Live]**
- OTP verify screen (code entry, resend timer) **[MVP-Live]**
- Signup screen: Full Name, Phone Number, Email (optional), Password, expandable "+ Add Address Details (optional)" — mirrors the web form exactly **[MVP-Live]**
- Google Sign-In button/flow on both login and signup **[MVP-Live]**
- Forgot/reset password flow **[Verify]**
- Account deletion request — **required by both Apple App Store and Google Play if account creation is offered.** Even a simple "request deletion" screen (form or support contact) must exist before store submission. **[MVP-Live — compliance requirement, not optional]**

### Home
- Hero/promo banner (carousel if backend supports multiple banners, else single static banner) **[Verify]**
- Free-delivery progress bar, computed from live cart state **[MVP-Live]**
- "Shop by category" horizontal scroll, each card showing category + 2 subcategory thumbnails **[MVP-Live]**
- "Explore Categories" — category chip row with subcategory dropdown, search bar, sort dropdown, price-range filter, brand filter **[MVP-Live]**
- "Fresh for you" / all-items product grid with total count badge **[MVP-Live]**
- Pull-to-refresh **[MVP-Live]**

### Search & Filters
- Search screen/bar (submit-based; live-as-you-type is a nice-to-have) **[MVP-Live]**
- Filter/sort bottom sheet: sort (price ↑/↓, newest), price range, brand, category/subcategory **[MVP-Live]**
- Empty results state **[MVP-Live]**

### Product Listing
- Product grid, matches the card pattern in §5.4 **[MVP-Live]**
- Infinite-scroll pagination (the web uses numbered pages showing "437 products" at 12/page — replace with infinite scroll for mobile UX, same page size) **[MVP-Live]**
- Loading skeletons while fetching **[MVP-Live]**

### Product Detail
- Image viewer with pinch-zoom (web has zoom/rotate/magnify controls) **[MVP-Live]**
- Discount + "NEW" badges, breadcrumb (category > subcategory · unit) **[MVP-Live]**
- Title, brand tag, price/MRP/discount%, stock status, unit type **[MVP-Live]**
- Quantity stepper, Add to Cart **[MVP-Live]**
- Wishlist heart toggle **[Verify]**
- "Share this product" (native share sheet) **[MVP-Live]**
- Expandable description/specifications **[MVP-Live]**
- "People also buy" related-products carousel **[MVP-Live]**
- Ratings & reviews section **[Verify]**
- "Added to cart!" toast confirmation, matching §5.4 style **[MVP-Live]**

### Cart
- Full cart screen (web uses a slide-over panel; use a dedicated screen or bottom-sheet-style full page on mobile) **[MVP-Live]**
- Item rows: image, name, category, price, quantity stepper, swipe/remove **[MVP-Live]**
- Free-delivery progress bar **[MVP-Live]**
- Coupon/promo code field **[Verify]**
- Order summary: subtotal, delivery fee, grand total **[MVP-Live]**
- "Proceed to Checkout" CTA **[MVP-Live]**
- Empty cart state **[MVP-Live]**

### Checkout
- Delivery address form/selection (Street Address*, Area/Landmark optional, City*, State* — matches web exactly; add Pincode if backend requires it) **[MVP-Live]**
- Saved address book (list/add/edit/delete/set default) **[Verify — depends on whether backend supports multiple addresses per user]**
- Order review screen (items + address + totals) **[MVP-Live if an order-creation endpoint exists independent of payment — confirm in audit; otherwise MVP-Static]**

### Payment — see §9 for full detail
- Payment method selection screen (Cash on Delivery / Online Payment) **[MVP-Static]**
- Order confirmation/success screen **[MVP-Static]**
- Order failure/retry screen **[MVP-Static]**

### Orders
- Order history list **[Verify]**
- Order detail screen **[Verify]**
- Order status timeline (Placed → Confirmed → Packed → Out for Delivery → Delivered) **[Verify — almost certainly Phase 2 unless backend already tracks status]**
- Live delivery-partner map tracking **[Phase 2 — needs new backend work (real-time location), scaffold the screen with a static map placeholder so it's ready to wire up later]**

### Wishlist
- Wishlist grid screen, add/remove from anywhere in the app **[Verify]**

### Notifications
- FCM push notification handling (foreground/background/terminated states) **[MVP-Live]**
- Notification permission request (iOS prompt, Android 13+ runtime permission) **[MVP-Live]**
- In-app notification list/center **[Verify — if backend stores notification history; otherwise just handle live pushes without a persisted list]**

### Profile / Account
- View/edit profile (name, phone, email, photo) **[MVP-Live]**
- Manage addresses **[Verify]**
- Order history shortcut **[Verify]**
- Wishlist shortcut **[Verify]**
- Settings: notification preferences toggle **[MVP-Live]**; theme toggle **[Phase 2]**; language switcher **[Phase 2]**
- Logout **[MVP-Live]**
- Account deletion request **[MVP-Live — see compliance note under Authentication]**
- Help/Support/Contact (phone/WhatsApp, matches the "📞 9975636622" style contact shown on web) **[MVP-Live]**
- Terms of Service / Privacy Policy static pages **[MVP-Live — required for app store submission]**

### Cross-cutting / Common
- Bottom navigation: Home, Categories, Cart (with live badge count), Orders, Profile **[MVP-Live]**
- Global loading skeletons (shimmer) **[MVP-Live]**
- Empty states (cart, wishlist, search, orders, notifications) **[MVP-Live]**
- No-internet / connectivity banner + retry **[MVP-Live]**
- Reusable toast/snackbar system (§5.4) **[MVP-Live]**
- Deep linking for shared product links **[Phase 2]**

---

## 7. State Management Map (Provider)

| Provider | Scope | Responsibility |
|---|---|---|
| `AuthProvider` | Global | Session state, login/signup/OTP/Google flows, token lifecycle |
| `ThemeProvider` | Global | Light/dark `ThemeData` selection (toggle itself is Phase 2, provider exists now) |
| `CartProvider` | Global | Cart items, quantities, subtotal, free-delivery progress, badge count for bottom nav |
| `CatalogProvider` | Feature (home/listing) | Categories, subcategories, product list, filters, sort, pagination state |
| `ProductDetailProvider` | Screen-scoped | Single product fetch, related products, wishlist toggle for that product |
| `SearchProvider` | Feature | Query state, filter/sort state, results, pagination |
| `WishlistProvider` | Global | Saved product IDs, wishlist list |
| `AddressProvider` | Feature (checkout/profile) | Address CRUD, default address selection |
| `OrderProvider` | Feature | Order history, order detail, (later) status/tracking |
| `PaymentProvider` | Feature | Selected payment method (static state only for MVP — see §9) |
| `NotificationProvider` | Global | FCM token registration, permission state, in-app list if applicable |
| `ProfileProvider` | Feature | Profile view/edit state |

---

## 8. API & Data Integration Notes

- **Token storage:** `flutter_secure_storage`, never `shared_preferences`, for auth tokens.
- **Base config:** environment-based base URL (dev/staging/prod) — confirm actual values from the backend during the audit rather than guessing a localhost URL.
- **Pagination:** match the backend's actual page size (the web showed 12/page) unless the backend audit reveals a different default.
- **Error handling:** every repository method returns a typed result (success/failure), never lets a raw exception reach the UI layer. Map backend error codes/messages to user-facing copy in one place (`core/error/`).
- **Firebase setup:** `firebase_core` + `firebase_messaging` + `flutter_local_notifications` (for foreground display). Add the project's own `google-services.json` / `GoogleService-Info.plist` — do not fabricate these, they must come from the actual Firebase project already in use for the backend's notification setup.
- **Image loading:** `cached_network_image` for all product images coming from the backend, with a shimmer placeholder and a graceful broken-image fallback icon.

---

## 9. Payment Module — Explicit Instructions (Important)

Per the project owner's decision, **payment is not wired to any backend for this MVP.** The backend does not currently have payment APIs. Build this module as follows:

1. Build the **Payment Method Selection screen** showing both "Cash on Delivery" and "Online Payment" as options, matching the visual pattern already used on the web (COD selectable, Online can be shown with a "Coming Soon" style treatment or simply as a second static option — either is acceptable since neither is wired up yet).
2. Build a static **Order Confirmation/Success** screen and a static **Order Failure/Retry** screen, using placeholder/mock order data (no real order is created against a backend yet, unless the audit in §1 turns up an existing order-creation endpoint that is independent of payment — if so, wire that part up live and keep only the *payment processing* portion static).
3. **Isolate this entirely inside `features/payment/`** with its own repository interface and a `MockPaymentRepository` implementation. This is the important architectural point: when real payment integration is built later, only the data-layer implementation should need to change (swap `MockPaymentRepository` for a real one calling Razorpay/Stripe + the new backend endpoints) — the domain layer, providers, and UI should not need to be rewritten.
4. Do not hardcode "static" assumptions into the UI layer itself (e.g. don't disable buttons in a way that would need a UI rewrite later) — keep the static/mock nature confined to the data source.

**Phase 2 (explicitly noted for later work, backend + frontend, both methods):**
- Real order-creation API
- Real COD order flow wired to that API
- Real Online Payment integration (gateway SDK + backend verification/webhook handling)

---

## 10. Recommended Packages

| Purpose | Package |
|---|---|
| State management | `provider` |
| Routing | `go_router` |
| Networking | `dio` |
| Secure storage | `flutter_secure_storage` |
| Image caching | `cached_network_image` |
| Loading skeletons | `shimmer` |
| Fonts | `google_fonts` |
| Push notifications | `firebase_core`, `firebase_messaging`, `flutter_local_notifications` |
| Connectivity | `connectivity_plus` |
| Local formatting | `intl` |
| Google Sign-In | `google_sign_in` |
| Native share | `share_plus` |
| App icons/splash | `flutter_launcher_icons`, `flutter_native_splash` |
| Forms/validation | `form_field_validator` or hand-rolled validators in `core/utils` |

---

## 11. Build Roadmap

1. **Phase 0:** Backend audit (§1) → produce `docs/backend_api_map.md` and the feature matrix. Confirm/adjust every tag in §6.
2. **Phase 1:** Project scaffold — folder structure, theme (light + dark), core network/storage layers, reusable widget kit (buttons, cards, badges, chips, toasts, skeletons).
3. **Phase 2:** Auth module end-to-end (login/password, OTP, signup, Google Sign-In, account deletion request).
4. **Phase 3:** Home + Catalog + Search/Filters + Product Detail.
5. **Phase 4:** Cart + Wishlist + Checkout (address) + Payment module (static, per §9).
6. **Phase 5:** Orders, Notifications (FCM), Profile/Settings, Support/Legal pages.
7. **Phase 6:** Empty/loading/error states pass, connectivity handling, polish, app icon/splash generation.

---

## 12. Assets Checklist

- [ ] Real logo mark + wordmark (placeholder/default icon in use until provided)
- [ ] App icon source image (for `flutter_launcher_icons`)
- [ ] Splash screen graphic (for `flutter_native_splash`)
- [ ] Category icons (using Material icon substitutes until provided — see §5.5)
- [ ] `google-services.json` / `GoogleService-Info.plist` from the existing Firebase project
- [ ] Product images — **no action needed**, these come live from the backend/DB exactly as on the web

---

## 13. Open Assumptions (flag if any of these are wrong)

- Bottom navigation uses 5 tabs: Home, Categories, Cart, Orders, Profile.
- Free-delivery threshold (₹99 seen on web) is treated as a config value to confirm against backend, not a hardcoded constant.
- Admin functionality is entirely out of scope for this app (web-only, separate login).
- Dark mode and multi-language are architected for (theme/locale-ready) but their user-facing toggles are Phase 2, not MVP-blocking.
- Where §6 tags are marked **[Verify]**, the backend audit (§1) is the deciding factor — treat the tag as a starting assumption, not a final answer.
