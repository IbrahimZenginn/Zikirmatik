import 'package:flutter_test/flutter_test.dart';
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

  test('sayaç ve premium durumu veritabanında kalıcıdır', () async {
    final first = (await repository.getDhikrs()).first;
    await repository.incrementDhikr(first);
    await repository.updatePremium(true);

    expect((await repository.getDhikrs()).first.currentCount, 1);
    expect((await repository.getSettings()).isPremium, isTrue);
  });
}
