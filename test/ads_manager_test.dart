import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:zikirmatik/src/data/app_database.dart';
import 'package:zikirmatik/src/data/zikirmatik_repository.dart';
import 'package:zikirmatik/src/services/ads_gateway.dart';
import 'package:zikirmatik/src/services/ads_manager.dart';
import 'package:zikirmatik/src/services/network_status_service.dart';

void main() {
  sqfliteFfiInit();

  late AppDatabase database;
  late ZikirmatikRepository repository;
  late FakeAdsGateway gateway;

  setUp(() async {
    database = AppDatabase(
      databaseFactory: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );
    await database.initialize();
    repository = ZikirmatikRepository(database);
    gateway = FakeAdsGateway();
  });

  tearDown(() => database.close());

  test('premium kullanıcıda banner reklam SDK çağrılmaz', () async {
    await repository.updatePremium(true);
    final manager = _manager(repository, gateway, connected: true);

    expect(await manager.prepareBanner(), isFalse);
    expect(gateway.initializeCalls, 0);
  });

  test('internet yokken banner reklam SDK çağrılmaz', () async {
    final manager = _manager(repository, gateway, connected: false);

    expect(await manager.prepareBanner(), isFalse);
    expect(gateway.initializeCalls, 0);
  });

  test('reklam SDK hatası uygulama akışına fırlatılmaz', () async {
    gateway.shouldThrow = true;
    final manager = _manager(repository, gateway, connected: true);

    await expectLater(manager.prepareBanner(), completion(isFalse));
  });

  test('premium sonradan etkinleşince banner hemen durur', () async {
    final manager = _manager(repository, gateway, connected: true);
    expect(await manager.prepareBanner(), isTrue);
    expect(gateway.initializeCalls, 1);

    await repository.updatePremium(true);
    expect(await manager.prepareBanner(), isFalse);
    expect(gateway.initializeCalls, 1);
  });
}

AdsManager _manager(
  ZikirmatikRepository repository,
  FakeAdsGateway gateway, {
  required bool connected,
}) {
  return AdsManager(
    repository: repository,
    networkStatus: FakeNetworkStatus(connected),
    gateway: gateway,
  );
}

class FakeNetworkStatus implements NetworkStatusService {
  const FakeNetworkStatus(this.connected);
  final bool connected;

  @override
  Future<bool> hasInternetAccess() async => connected;
}

class FakeAdsGateway implements AdsGateway {
  int initializeCalls = 0;
  bool shouldThrow = false;

  @override
  Future<void> initialize() async {
    initializeCalls++;
    if (shouldThrow) throw StateError('SDK başlatılamadı');
  }

  @override
  void dispose() {}
}
