class AppSettings {
  const AppSettings({
    required this.isPremium,
    required this.themeId,
    required this.nightMode,
  });

  final bool isPremium;
  final int themeId;
  final bool nightMode;

  factory AppSettings.fromMap(Map<String, Object?> map) {
    return AppSettings(
      isPremium: (map['is_premium'] as int) == 1,
      themeId: map['theme_id'] as int,
      nightMode: (map['night_mode'] as int) == 1,
    );
  }
}
