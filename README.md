# ByHanshi — Flutter + Firebase Storefront

A pixel-accurate Flutter implementation of **[byhanshi.com](https://byhanshi.com/)** (*"Thoughtful ceramics & beautiful everyday living"*), covering every visual section, micro-interaction, and e-commerce flow across Web and Mobile.

---

## 1. What This Project Is

- **Faithful Storefront Clone**: Reproduces the ByHanshi editorial design tokens (`#FFF0F5` blush paper, `#f6e4ec` cream surfaces, `#3c2636` plum ink, `#743b59` CTA plum, `#9d5876` rose accents), `Playfair Display` + `DM Sans` + `Manrope` typography, responsive layouts (`360px` to `1600px+`), and 3D interactions (infinite marquee announcement bar, `18px` frosted-blur sticky header, mouse-tracked 3D card tilt, image hover crossfades, 3D Y-axis product gallery flip, parabolic fly-to-bag overlay animation, bag bounce, and 20-tile customer feedback lightbox).
- **Dual-Mode Backend (Zero Cloud Functions Required)**:
  - **Local Mimic Mode (Active by Default)**: Runs immediately out of the box with zero external setup. Uses the 54 real brand/collection/product/feedback/payment-badge assets extracted from `byhanshi.com` (`lib/data/seed/byhanshi_seed.dart`) and persists cart, favourites, OTP user session, saved addresses, orders, stock decrements, bag recovery links, and bulk enquiries locally via `SharedPreferences` (`lib/data/repositories/local_mimic_repositories.dart`).
  - **Firebase Ready**: Includes complete `FirebaseAuth`, `CloudFirestore`, and `FirebaseStorage` implementations (`lib/data/repositories/firebase_repositories.dart`) plus `firestore.rules` so you can switch seamlessly when ready by running `flutterfire configure`.

---

## 2. Complete Application & User Flow

```mermaid
flowchart TD
    Home["/ Home: Marquee, Hero Slider, 9 Collections, New Collection, Feedback Reel"] --> Shop["/shop Catalog: Category, Price, In-Stock Filter, Sort, Search"]
    Home --> Product["/products/:slug Product Detail: 3D Flip Gallery, Variants, Stepper, Accordions"]
    Home --> Bulk["/bulk-orders Visual Multi-Product Picker and Enquiry Form"]
    Home --> Pages["/pages/:slug Upcoming, Our Story, Shipping, Returns, Terms, Privacy"]

    Shop --> Product
    Product -->|"Add to bag + Fly animation"| Bag["/bag Cart, Free Shipping Bar, Coupons, Save Bag Link"]
    Product -->|"Heart toggle"| Fav["/favourites Saved Pieces"]
    Bag -->|"Save link"| Recovery["/cart-recovery/:token Restore Saved Bag"]
    Recovery --> Bag

    Bag --> Checkout["/checkout Address, Guest or Signed-in, Payment Method"]
    Checkout -->|"Cash on Delivery"| OrderDetail["/orders/:orderId 4-Step Tracker and Receipt"]
    Checkout -->|"UPI / Card / Paytm / PhonePe"| PayLaunch["/payment-launch/:orderId Payment Handoff"]
    PayLaunch -->|"Complete Payment"| OrderDetail

    Home --> Login["/login Phone +91 OTP Sign-In"]
    Login --> Account["/account Dashboard: Orders, Saved Addresses, Profile"]
    Account --> OrderDetail
```

### Key Flows Implemented
1. **Discovery & Search**:
   - Header search dialog (`Search` icon) searches across titles, collections, and descriptions or jumps straight into any of the 9 collections via quick chips (`/shop?category=...`).
2. **Product Browsing & Wishlisting**:
   - Hovering product cards triggers 3D tilt + alternate image crossfade; tapping the floating heart saves/removes from `/favourites`; tapping `"Add to cart"` triggers the parabolic fly-to-bag animation, bounces the header bag badge, updates stock/cart state, and displays a bottom toast.
3. **Product Detail (`/products/:slug`)**:
   - Thumbnails flip the main gallery in 3D perspective (`rotateY`), variant dropdowns dynamically adjust INR pricing and stock limits (e.g., *Blue Bow Charm Ceramic Mug*), and accordions display dimensions, care notes, and shipping info.
4. **Bag, Coupons & Recovery (`/bag`, `/cart-recovery/:token`)**:
   - Live free-shipping progress bar (`₹999+` unlocks free delivery across India; otherwise `₹79` flat fee).
   - Validated coupons (`HANSHI10`, `WELCOME100`, `FESTIVE15`).
   - Bag recovery generates a shareable `/cart-recovery/<token>` link that restores items on visit.
5. **Phone OTP Auth & Account (`/login`, `/account`, `/orders/:orderId`)**:
   - `+91` phone input generates a 6-digit OTP (displayed inside a local test banner in Mimic Mode, or sent via Firebase SMS when Firebase is enabled).
   - Signing in seeds a sample order (`BH-2026-1042`) and address so you can inspect the Orders dashboard, Address CRUD editor, Profile editor, and 4-step order progress tracker (`Placed → Packed → In Transit → Delivered`).
6. **Checkout & Simulated Payment (`/checkout`, `/payment-launch/:orderId`)**:
   - Supports guest checkout or pre-filled saved addresses, UPI/Card/COD choice, atomic stock decrement, and a simulated payment confirmation screen for UPI/Card orders.
7. **Bulk Orders & CMS Pages (`/bulk-orders`, `/pages/*`)**:
   - Live-searchable product checklist with per-item quantity inputs + total unit counter.

---

## 3. Project Structure

```text
byhanshi/
├── assets/
│   ├── images/              # Brand logo, hero banner, 9 collections, products, 20 feedback photos
│   └── svg/                 # Visa, Mastercard, RuPay, UPI, Paytm, PhonePe badges
├── lib/
│   ├── main.dart            # App bootstrap (URL strategy, optional Firebase init, SharedPreferences)
│   ├── firebase_options.dart# Placeholder config (auto-selects Mimic Mode until configured)
│   ├── app/
│   │   ├── app.dart         # MaterialApp.router root
│   │   ├── router.dart      # GoRouter routes + editorial page transitions
│   │   └── theme.dart       # Exact ByHanshi color tokens & Playfair/DM Sans typography
│   ├── core/
│   │   ├── constants/       # Brand details, contact links, asset paths, inline hairline SVGs
│   │   ├── utils/           # Breakpoints & INR ₹ formatting
│   │   └── widgets/         # Header, Marquee, Search dialog, Footer, ProductCard, 3D Tilt & Fly-to-Bag
│   ├── data/
│   │   ├── models/          # Immutable models with JSON serialization
│   │   ├── seed/            # Seeded catalog, collections, feedback, coupons, CMS pages
│   │   └── repositories/    # StoreDataRepository + LocalMimicStoreRepository + FirebaseStoreRepository
│   ├── features/            # home, shop, product_detail, favourites, bag, checkout, auth, account, bulk_orders, pages
│   └── state/               # Riverpod providers (auth, cart, favourites, addresses, orders, toast)
├── test/widget_test.dart    # Automated widget & repository tests
├── firestore.rules          # Security rules for Firestore collections
└── FIREBASE_SETUP.md        # Guide to connect your Firebase project later
```

---

## 4. How to Run on Web & Mobile

### Prerequisites
- Flutter SDK (`3.41+` / Dart `3.11+` installed)
- Chrome (for Web), Android Studio / Android device or emulator (for Android), or Xcode (for iOS)

First, enter the project directory and fetch dependencies:
```bash
cd /Users/skazo/.gemini/antigravity/scratch/byhanshi
flutter pub get
```

### Run on Web (Chrome)
```bash
flutter run -d chrome
```
To build the production web bundle (`build/web/`):
```bash
flutter build web
```

### Run on Android (Emulator or USB Device)
1. Start an Android emulator (`flutter emulators --launch <emulator_id>`) or connect a phone with USB debugging enabled.
2. Check available devices and launch:
```bash
flutter devices
flutter run -d android
```

### Run on iOS / macOS (Optional Setup)
The project was initialized with `--platforms=web,android` to avoid auto-selecting a personal Apple signing certificate. To add iOS/macOS targets and run on an iOS Simulator or iPhone:
```bash
flutter create --platforms=ios,macos .
flutter run -d ios
```
*(When prompted for an Apple Development certificate, pick your team certificate or configure signing in `ios/Runner.xcworkspace`.)*

---

## 5. How We Test

### A. Automated Static Analysis, Tests & Build Verification

Run these three commands from `/Users/skazo/.gemini/antigravity/scratch/byhanshi`:

```bash
# 1. Static analyzer (lint & type safety across mimic + Firebase layers)
flutter analyze

# 2. Automated widget & repository tests
flutter test

# 3. Release Web bundle build
flutter build web
```

#### What `test/widget_test.dart` Verifies
1. **Desktop Homepage Render (`1440×1200`)**: Verifies brand wordmark, tagline, collections, `"New Collection"`, product stock badge (`Stock left: 6`), `"The ByHanshi Love ❤️"` feedback section, and footer copyright.
2. **Interactive Add-to-Cart Flow**: Scrolls to `"Add to cart"`, taps it, verifies bag badge count updates (`1`) and toast notification appears.
3. **Mobile Viewport Layout (`375×812`)**: Verifies responsive header/grid/footer render top-to-bottom without layout overflow.
4. **LocalMimic Repository Flow**: Tests OTP generation & verification, `HANSHI10` coupon calculation, order placement, free shipping threshold (`≥ ₹999`), payment confirmation, and automatic stock decrement (`6 → 4`).

---

### B. Manual End-to-End QA Checklist (In Browser or Mobile App)

1. **Responsive Header & Navigation**:
   - Resize browser from desktop (`>1100px`) down to mobile (`<=580px`) to confirm inline links collapse into the hamburger menu drawer, the marquee keeps scrolling smoothly (pauses on hover), and the Search icon opens the modal dialog.
2. **Collections, Search & Filters (`/shop`)**:
   - Click any collection tile on `/` (e.g., *Mighty Mugs* or *Curated Combos*), toggle **In stock only**, test **Price: Low to High** sort, and enter a Min/Max ₹ range.
3. **3D Gallery & Variants (`/products/blue-bow-charm-ceramic-mug`)**:
   - Switch thumbnails to see the 3D Y-axis flip transition, switch option from *Single Mug (₹249)* to *Set of 2 Mugs (₹479)*, adjust quantity, and tap **Add to bag** to watch the parabolic fly-to-bag animation.
4. **Cart, Coupons & Bag Recovery (`/bag`)**:
   - Try promo codes:
     - `HANSHI10` — `10%` off (`min ₹299`)
     - `WELCOME100` — flat `₹100` off (`min ₹599`)
     - `FESTIVE15` — `15%` off (`min ₹999`)
   - Watch shipping drop to **Free** once subtotal reaches `₹999+`.
   - Enter any phone/email in **"Save bag for later"** → click **Save link** → tap the generated `/cart-recovery/...` link to verify restoration.
5. **Phone OTP Sign-In & Account (`/login` → `/account`)**:
   - Enter any 10-digit number (e.g., `9014551125`) → tap **Continue**.
   - Copy the 6-digit code shown in the **`Local test OTP code:`** banner → **Verify & sign in**.
   - On `/account`, test editing your profile, adding/editing/deleting an address, and opening the seeded order `BH-2026-1042`.
6. **Checkout, Payment & 4-Step Tracker (`/checkout` → `/payment-launch/...` → `/orders/...`)**:
   - Choose **UPI** or **Cards**, place an order, click **Complete Payment** on the Payment Launch screen, then click **`Demo: Advance step →`** on the Order Details page to step through `Confirmed & packed → In transit → Delivered`.
7. **Feedback Lightbox & Bulk Orders**:
   - Tap any of the 20 tiles under **The ByHanshi Love ❤️** and use **Previous / Next / Close** (or keyboard Left/Right/Esc).
   - Visit `/bulk-orders`, filter items, check products, enter quantities, and submit an enquiry.

---

## 6. Switching to Live Firebase Later

When you are ready to connect your own Firebase project (Auth, Firestore, Storage), follow the step-by-step guide in **[FIREBASE_SETUP.md](./FIREBASE_SETUP.md)** and deploy **[firestore.rules](./firestore.rules)**.
