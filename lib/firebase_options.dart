import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

/// Placeholder Firebase configuration.
///
/// While [isConfigured] is `false`, the app runs seamlessly in Local Mimic Mode
/// with full persistence via SharedPreferences and seeded ByHanshi catalog data.
///
/// When ready to connect your live Firebase project:
/// 1. Run `dart pub global activate flutterfire_cli`
/// 2. Run `flutterfire configure` in this project root
/// 3. Set [isConfigured] to `true` (or update [AppBackendConfig]).
class DefaultFirebaseOptions {
  static const bool isConfigured = false;

  static FirebaseOptions get currentPlatform {
    throw UnsupportedError(
      'DefaultFirebaseOptions are not configured yet. '
      'Run `flutterfire configure` to connect your Firebase project.',
    );
  }
}
