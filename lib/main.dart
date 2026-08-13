import 'dart:async';

import 'package:flutter/material.dart';

import 'src/app.dart';
import 'src/data/app_database.dart';
import 'src/data/zikirmatik_repository.dart';
import 'src/services/ads_gateway.dart';
import 'src/services/ads_manager.dart';
import 'src/services/network_status_service.dart';
import 'src/services/purchase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final database = AppDatabase();
  await database.initialize();

  final repository = ZikirmatikRepository(database);
  final adsManager = AdsManager(
    repository: repository,
    networkStatus: const SilentNetworkStatusService(),
    gateway: GoogleMobileAdsGateway(),
  );
  final purchaseService = PurchaseService(repository: repository);
  unawaited(adsManager.initialize());

  runApp(
    ZikirmatikApp(
      repository: repository,
      adsManager: adsManager,
      purchaseService: purchaseService,
    ),
  );
}
