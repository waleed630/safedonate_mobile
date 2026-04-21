/// Static demo build — no backend. FCM stays opt-in via `--dart-define`.
class AppConfig {
  AppConfig._();

  /// Set true after `flutterfire configure` and platform config files exist.
  static const bool enableFirebaseMessaging = bool.fromEnvironment(
    'ENABLE_FCM',
    defaultValue: false,
  );

  /// Demo password for all seeded accounts (see `DemoDataStore`).
  static const String demoPassword = 'password';
}
