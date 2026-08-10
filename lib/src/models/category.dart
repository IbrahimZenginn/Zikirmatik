class ZikirCategory {
  const ZikirCategory({required this.id, required this.name});

  final int id;
  final String name;

  factory ZikirCategory.fromMap(Map<String, Object?> map) {
    return ZikirCategory(id: map['id'] as int, name: map['name'] as String);
  }
}
