import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:zikirmatik/src/data/app_database.dart';
import 'package:zikirmatik/src/data/zikirmatik_repository.dart';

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
}
