class AppSettings {
  const AppSettings({
    required this.isPremium,
    required this.themeId,
    required this.nightMode,
    required this.activeDhikrId,
  });

  final bool isPremium;
  final int themeId;
  final bool nightMode;
  final int? activeDhikrId;

  factory AppSettings.fromMap(Map<String, Object?> map) {
    return AppSettings(
      isPremium: (map['is_premium'] as int) == 1,
      themeId: map['theme_id'] as int,
      nightMode: (map['night_mode'] as int) == 1,
      activeDhikrId: map['active_dhikr_id'] as int?,
    );
  }
}
