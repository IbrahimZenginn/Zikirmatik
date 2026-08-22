import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:zikirmatik/src/data/app_database.dart';
import 'package:zikirmatik/src/data/zikirmatik_repository.dart';
import 'package:zikirmatik/src/models/period_summary.dart';

void main() {
  sqfliteFfiInit();

  late AppDatabase database;
  late ZikirmatikRepository repository;

  setUp(() async {
    database = AppDatabase(
      databaseFactory: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );
    await database.initialize();
    repository = ZikirmatikRepository(database);
  });

  tearDown(() => database.close());

  test(
    'boş veritabanı hazır kütüphane ve varsayılan ayarlarla açılır',
    () async {
      final categories = await repository.getCategories();
      final dhikrs = await repository.getDhikrs();
      final settings = await repository.getSettings();

      expect(categories.map((item) => item.name), contains('Esma-ül Hüsna'));
      expect(dhikrs, isNotEmpty);
      expect(settings.isPremium, isFalse);
      expect(settings.themeId, 0);
      expect(settings.nightMode, isFalse);
    },
  );

  test('ayar değişiklikleri SQLite içinde saklanır', () async {
    await repository.updatePremium(true);
    await repository.updateAppearance(themeId: 2, nightMode: true);

    final settings = await repository.getSettings();
    expect(settings.isPremium, isTrue);
    expect(settings.themeId, 2);
    expect(settings.nightMode, isTrue);
  });

  test('sayaç ve premium durumu kapatıp açtıktan sonra korunur', () async {
    final temporaryDirectory = await Directory.systemTemp.createTemp(
      'zikirmatik_test_',
    );
    final databasePath = p.join(temporaryDirectory.path, 'persistence.db');
    final firstDatabase = AppDatabase(
      databaseFactory: databaseFactoryFfi,
      databasePath: databasePath,
    );

    try {
      await firstDatabase.initialize();
      final firstRepository = ZikirmatikRepository(firstDatabase);
      final firstDhikr = (await firstRepository.getDhikrs()).first;
      await firstRepository.incrementDhikr(firstDhikr);
      await firstRepository.updatePremium(true);
      await firstDatabase.close();

      final reopenedDatabase = AppDatabase(
        databaseFactory: databaseFactoryFfi,
        databasePath: databasePath,
      );
      await reopenedDatabase.initialize();
      final reopenedRepository = ZikirmatikRepository(reopenedDatabase);

      expect((await reopenedRepository.getDhikrs()).first.currentCount, 1);
      expect((await reopenedRepository.getSettings()).isPremium, isTrue);
      await reopenedDatabase.close();
    } finally {
      if (temporaryDirectory.existsSync()) {
        await temporaryDirectory.delete(recursive: true);
      }
    }
  });

  test('yeniden açılış başlangıç verilerini çoğaltmaz', () async {
    final initialDhikrCount = (await repository.getDhikrs()).length;
    await database.close();
    await database.initialize();

    expect((await repository.getDhikrs()).length, initialDhikrCount);
  });

  test('kullanıcı yeni zikir ekleyip aktif sayaç olarak seçebilir', () async {
    final categories = await repository.getCategories();
    final created = await repository.createDhikr(
      name: 'Kişisel Zikrim',
      targetCount: 41,
      categoryId: categories.first.id,
      meaning: 'Test anlamı',
    );
    await repository.setActiveDhikr(created.id);

    final active = await repository.getActiveDhikr();
    expect(active?.name, 'Kişisel Zikrim');
    expect(active?.targetCount, 41);
    expect(active?.meaning, 'Test anlamı');
  });

  test(
    'sayaç hareketleri günlük haftalık aylık ve yıllık filtrelenir',
    () async {
      final dhikr = (await repository.getDhikrs()).first;
      var current = dhikr;
      current = await repository.incrementDhikr(
        current,
        occurredAt: DateTime(2026, 8, 11, 9),
      );
      current = await repository.incrementDhikr(
        current,
        occurredAt: DateTime(2026, 8, 10, 9),
      );
      await repository.incrementDhikr(
        current,
        occurredAt: DateTime(2026, 7, 31, 9),
      );

      final daily = await repository.getPeriodSummary(
        HistoryPeriod.daily,
        anchor: DateTime(2026, 8, 11),
        dhikrId: dhikr.id,
      );
      final weekly = await repository.getPeriodSummary(
        HistoryPeriod.weekly,
        anchor: DateTime(2026, 8, 11),
        dhikrId: dhikr.id,
      );
      final monthly = await repository.getPeriodSummary(
        HistoryPeriod.monthly,
        anchor: DateTime(2026, 8, 11),
        dhikrId: dhikr.id,
      );
      final yearly = await repository.getPeriodSummary(
        HistoryPeriod.yearly,
        anchor: DateTime(2026, 8, 11),
        dhikrId: dhikr.id,
      );

      expect(daily.single.count, 1);
      expect(weekly.single.count, 2);
      expect(monthly.single.count, 2);
      expect(yearly.single.count, 3);
    },
  );

  test('hızlı art arda dokunuşlar kayıp olmadan atomik kaydedilir', () async {
    final dhikr = (await repository.getDhikrs()).first;
    await Future.wait(
      List.generate(10, (_) => repository.incrementDhikr(dhikr)),
    );

    final updated = (await repository.getDhikrs()).first;
    final today = await repository.getPeriodSummary(
      HistoryPeriod.daily,
      dhikrId: dhikr.id,
    );
    expect(updated.currentCount, 10);
    expect(today.single.count, 10);
  });

  test(
    'dönem hedefi gün, hafta ve gerçek ay uzunluğuna göre hesaplanır',
    () async {
      final dhikr = (await repository.getDhikrs()).first;

      expect(
        targetForPeriod(dhikr, HistoryPeriod.daily, DateTime(2026, 1)),
        33,
      );
      expect(
        targetForPeriod(dhikr, HistoryPeriod.weekly, DateTime(2026, 1)),
        231,
      );
      expect(
        targetForPeriod(dhikr, HistoryPeriod.monthly, DateTime(2026, 1)),
        1023,
      );
      expect(
        targetForPeriod(dhikr, HistoryPeriod.monthly, DateTime(2026, 2)),
        924,
      );
      expect(
        targetForPeriod(dhikr, HistoryPeriod.monthly, DateTime(2028, 2)),
        957,
      );
      expect(
        targetForPeriod(dhikr, HistoryPeriod.yearly, DateTime(2026)),
        12045,
      );
      expect(
        targetForPeriod(dhikr, HistoryPeriod.yearly, DateTime(2028)),
        12078,
      );
    },
  );
}
