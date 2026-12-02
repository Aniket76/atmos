/// Every SharedPreferences key the app uses (project-overview §11).
///
/// The stored key is the enum's [name]. Only these keys are cached and
/// writable ([allowList]), so a typo is a compile error instead of a value
/// that silently never loads. Never rename a value: that loses what users
/// have saved under the old name.
enum PreferenceKey {
  /// `metric` or `imperial` (D2).
  units,

  /// `system`, `light` or `dark`.
  themeMode,

  /// A language code, `en` or `hi`.
  locale,

  /// `true` once onboarding is finished.
  onboardingCompleted,

  /// The home city, as JSON.
  homeCity;

  /// The stored names of every key, for the preferences cache allowlist.
  static Set<String> get allowList => {for (final key in values) key.name};
}
