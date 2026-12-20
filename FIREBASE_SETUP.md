# Connecting Firebase Later (ByHanshi Flutter Storefront)

Right now the app runs automatically in **Local Mimic Mode** (`AppBackendConfig.activeMode == BackendMode.localMimic`) using seeded data from `byhanshi.com` and local persistence (`SharedPreferences`), with **no Cloud Functions required**.

All Firebase repositories (`FirebaseStoreRepository` using `firebase_core`, `firebase_auth`, `cloud_firestore`, and `firebase_storage`) are already built and ready in `lib/data/repositories/firebase_repositories.dart`.

## Step-by-Step Setup When Ready

1. **Create a Firebase Project** in the [Firebase Console](https://console.firebase.google.com/).
2. **Enable Services**:
   - **Authentication → Sign-in method**: Enable **Phone** (and add your web domain under Authorized domains).
   - **Cloud Firestore**: Create database and deploy [`firestore.rules`](./firestore.rules).
   - **Firebase Storage**: Enable Storage and upload your product/collection/feedback images if moving assets off local bundle.
3. **Connect Flutter to Your Firebase Project**:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   This overwrites `lib/firebase_options.dart` with your real keys and generates `google-services.json` / `GoogleService-Info.plist`.
4. **Activate Firebase Mode**:
   In the generated `lib/firebase_options.dart`, add:
   ```dart
   static const bool isConfigured = true;
   ```
   (Or update `AppBackendConfig.activeMode` in `lib/data/repositories/store_repositories.dart` to return `BackendMode.firebase`.)
5. **Seed Initial Firestore Collections**:
   The models in `lib/data/models/store_models.dart` (`CollectionModel`, `ProductModel`, `HeroSlide`, `FeedbackItem`, `CouponModel`, `CmsPage`) already include `.toJson()` matching Firestore collections:
   - `hero_slides`
   - `collections`
   - `products`
   - `feedback_items`
   - `pages`
   - `coupons`
   If any collection is empty in Firestore, `FirebaseStoreRepository` gracefully falls back to `ByHanshiSeed` until you populate Firestore.
