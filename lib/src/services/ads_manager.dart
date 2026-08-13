import '../data/zikirmatik_repository.dart';
import 'ads_gateway.dart';
import 'network_status_service.dart';

class AdsManager {
  AdsManager({
    required ZikirmatikRepository repository,
    required NetworkStatusService networkStatus,
    required AdsGateway gateway,
  }) : _repository = repository,
       _networkStatus = networkStatus,
       _gateway = gateway;

  final ZikirmatikRepository _repository;
  final NetworkStatusService _networkStatus;
  final AdsGateway _gateway;
  bool _initialized = false;

  Future<bool> canRequestAds() async {
    try {
      if ((await _repository.getSettings()).isPremium) return false;
      return await _networkStatus.hasInternetAccess();
    } on Object {
      return false;
    }
  }

  Future<void> initialize() async {
    if (_initialized || !await canRequestAds()) return;
    try {
      await _gateway.initialize();
      _initialized = true;
    } on Object {
      _initialized = false;
    }
  }

  Future<bool> prepareBanner() async {
    if (!await canRequestAds()) return false;
    try {
      await initialize();
      return _initialized;
    } on Object {
      return false;
    }
  }

  void dispose() => _gateway.dispose();
}
