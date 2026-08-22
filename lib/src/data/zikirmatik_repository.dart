import '../models/app_settings.dart';
import '../models/category.dart';
import '../models/dhikr.dart';
import '../models/period_summary.dart';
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

  Future<Dhikr?> getActiveDhikr() async {
    final db = await _appDatabase.database;
    final settings = await getSettings();
    if (settings.activeDhikrId != null) {
      final selected = await db.query(
        'dhikrs',
        where: 'id = ?',
        whereArgs: [settings.activeDhikrId],
        limit: 1,
      );
      if (selected.isNotEmpty) return Dhikr.fromMap(selected.single);
    }

    final rows = await db.query('dhikrs', orderBy: 'id', limit: 1);
    if (rows.isEmpty) return null;
    final first = Dhikr.fromMap(rows.single);
    await setActiveDhikr(first.id);
    return first;
  }

  Future<void> setActiveDhikr(int id) async {
    final db = await _appDatabase.database;
    await db.update('settings', {'active_dhikr_id': id}, where: 'id = 1');
  }

  Future<Dhikr> createDhikr({
    required String name,
    required int targetCount,
    required int categoryId,
    String arabicText = '',
    String transliteration = '',
    String meaning = '',
  }) async {
    final db = await _appDatabase.database;
    final id = await db.insert('dhikrs', {
      'name': name.trim(),
      'target_count': targetCount,
      'current_count': 0,
      'category_id': categoryId,
      'arabic_text': arabicText.trim(),
      'transliteration': transliteration.trim(),
      'meaning': meaning.trim(),
    });
    final rows = await db.query('dhikrs', where: 'id = ?', whereArgs: [id]);
    return Dhikr.fromMap(rows.single);
  }

  Future<Dhikr> incrementDhikr(Dhikr dhikr, {DateTime? occurredAt}) async {
    final db = await _appDatabase.database;
    final nextCount = await db.transaction((txn) async {
      await txn.rawUpdate(
        'UPDATE dhikrs SET current_count = current_count + 1 WHERE id = ?',
        [dhikr.id],
      );
      await txn.insert('count_events', {
        'dhikr_id': dhikr.id,
        'amount': 1,
        'occurred_at': (occurredAt ?? DateTime.now()).millisecondsSinceEpoch,
      });
      final rows = await txn.query(
        'dhikrs',
        columns: ['current_count'],
        where: 'id = ?',
        whereArgs: [dhikr.id],
        limit: 1,
      );
      return rows.single['current_count'] as int;
    });
    return dhikr.copyWith(currentCount: nextCount);
  }

  Future<List<PeriodSummary>> getPeriodSummary(
    HistoryPeriod period, {
    DateTime? anchor,
    int? dhikrId,
  }) async {
    final db = await _appDatabase.database;
    final range = periodRange(period, anchor ?? DateTime.now());
    final idFilter = dhikrId == null ? '' : 'AND d.id = ?';
    final arguments = <Object>[
      range.start.millisecondsSinceEpoch,
      range.end.millisecondsSinceEpoch,
      if (dhikrId != null) dhikrId,
    ];
    final rows = await db.rawQuery('''
      SELECT d.*, COALESCE(SUM(e.amount), 0) AS period_count
      FROM dhikrs d
      LEFT JOIN count_events e
        ON e.dhikr_id = d.id
        AND e.occurred_at >= ?
        AND e.occurred_at < ?
      WHERE 1 = 1 $idFilter
      GROUP BY d.id
      HAVING period_count > 0
      ORDER BY period_count DESC, d.name COLLATE NOCASE
    ''', arguments);
    return rows
        .map(
          (row) => PeriodSummary(
            dhikr: Dhikr.fromMap(row),
            count: row['period_count'] as int,
          ),
        )
        .toList(growable: false);
  }

  DateRange periodRange(HistoryPeriod period, DateTime anchor) {
    final day = DateTime(anchor.year, anchor.month, anchor.day);
    return switch (period) {
      HistoryPeriod.daily => DateRange(
        start: day,
        end: day.add(const Duration(days: 1)),
      ),
      HistoryPeriod.weekly => () {
        final start = day.subtract(Duration(days: day.weekday - 1));
        return DateRange(start: start, end: start.add(const Duration(days: 7)));
      }(),
      HistoryPeriod.monthly => DateRange(
        start: DateTime(anchor.year, anchor.month),
        end: DateTime(anchor.year, anchor.month + 1),
      ),
      HistoryPeriod.yearly => DateRange(
        start: DateTime(anchor.year),
        end: DateTime(anchor.year + 1),
      ),
    };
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
