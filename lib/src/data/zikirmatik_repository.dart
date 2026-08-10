import '../models/app_settings.dart';
import '../models/category.dart';
import '../models/dhikr.dart';
import 'app_database.dart';

class ZikirmatikRepository {
  const ZikirmatikRepository(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<List<ZikirCategory>> getCategories() async {
    final db = await _appDatabase.database;
    final rows = await db.query('categories', orderBy: 'id');
    return rows.map(ZikirCategory.fromMap).toList(growable: false);
  }

  Future<List<Dhikr>> getDhikrs() async {
    final db = await _appDatabase.database;
    final rows = await db.query('dhikrs', orderBy: 'category_id, id');
    return rows.map(Dhikr.fromMap).toList(growable: false);
  }

  Future<Dhikr> incrementDhikr(Dhikr dhikr) async {
    final nextCount = dhikr.currentCount + 1;
    final db = await _appDatabase.database;
    await db.update(
      'dhikrs',
      {'current_count': nextCount},
      where: 'id = ?',
      whereArgs: [dhikr.id],
    );
    return dhikr.copyWith(currentCount: nextCount);
  }

  Future<void> resetDhikr(int id) async {
    final db = await _appDatabase.database;
    await db.update(
      'dhikrs',
      const {'current_count': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<AppSettings> getSettings() async {
    final db = await _appDatabase.database;
    final rows = await db.query('settings', where: 'id = 1', limit: 1);
    return AppSettings.fromMap(rows.single);
  }

  Future<void> updatePremium(bool isPremium) async {
    final db = await _appDatabase.database;
    await db.update('settings', {
      'is_premium': isPremium ? 1 : 0,
    }, where: 'id = 1');
  }

  Future<void> updateAppearance({
    required int themeId,
    required bool nightMode,
  }) async {
    final db = await _appDatabase.database;
    await db.update('settings', {
      'theme_id': themeId,
      'night_mode': nightMode ? 1 : 0,
    }, where: 'id = 1');
  }
}
