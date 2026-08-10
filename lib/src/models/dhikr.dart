class Dhikr {
  const Dhikr({
    required this.id,
    required this.name,
    required this.targetCount,
    required this.currentCount,
    required this.categoryId,
    required this.arabicText,
    required this.transliteration,
    required this.meaning,
  });

  final int id;
  final String name;
  final int targetCount;
  final int currentCount;
  final int categoryId;
  final String arabicText;
  final String transliteration;
  final String meaning;

  factory Dhikr.fromMap(Map<String, Object?> map) {
    return Dhikr(
      id: map['id'] as int,
      name: map['name'] as String,
      targetCount: map['target_count'] as int,
      currentCount: map['current_count'] as int,
      categoryId: map['category_id'] as int,
      arabicText: map['arabic_text'] as String,
      transliteration: map['transliteration'] as String,
      meaning: map['meaning'] as String,
    );
  }

  Dhikr copyWith({int? currentCount}) {
    return Dhikr(
      id: id,
      name: name,
      targetCount: targetCount,
      currentCount: currentCount ?? this.currentCount,
      categoryId: categoryId,
      arabicText: arabicText,
      transliteration: transliteration,
      meaning: meaning,
    );
  }
}
