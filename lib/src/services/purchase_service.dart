import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../data/zikirmatik_repository.dart';

enum PurchaseState { loading, ready, purchasing, unavailable, success, error }

class PurchaseService extends ChangeNotifier {
  PurchaseService({
    required ZikirmatikRepository repository,
    InAppPurchase? store,
  }) : _repository = repository,
       _store = store ?? InAppPurchase.instance;

  static const premiumProductId = 'zikirmatik_premium_monthly';

  final ZikirmatikRepository _repository;
  final InAppPurchase _store;
  StreamSubscription<List<PurchaseDetails>>? _subscription;
  ProductDetails? _premiumProduct;
  PurchaseState _state = PurchaseState.loading;
  String? _message;
  bool _isPremium = false;

  PurchaseState get state => _state;
  String? get message => _message;
  bool get isPremium => _isPremium;
  ProductDetails? get premiumProduct => _premiumProduct;

  Future<void> initialize() async {
    _isPremium = (await _repository.getSettings()).isPremium;
    _subscription ??= _store.purchaseStream.listen(
      _handlePurchases,
      onError: (_) =>
          _setState(PurchaseState.error, 'Satın alma bilgileri alınamadı.'),
    );
    if (_isPremium) {
      _setState(PurchaseState.success);
      return;
    }
    try {
      if (!await _store.isAvailable()) {
        _setState(PurchaseState.unavailable, 'Mağazaya şu anda ulaşılamıyor.');
        return;
      }
      final response = await _store.queryProductDetails({premiumProductId});
      if (response.error != null || response.productDetails.isEmpty) {
        _setState(
          PurchaseState.unavailable,
          'Premium paketi mağazada henüz kullanıma hazır değil.',
        );
        return;
      }
      _premiumProduct = response.productDetails.first;
      _setState(PurchaseState.ready);
    } on Object {
      _setState(PurchaseState.unavailable, 'Mağazaya şu anda ulaşılamıyor.');
    }
  }

  Future<void> buyPremium() async {
    final product = _premiumProduct;
    if (product == null || _state == PurchaseState.purchasing) return;
    _setState(PurchaseState.purchasing, 'Satın alma işlemi bekleniyor…');
    try {
      final started = await _store.buyNonConsumable(
        purchaseParam: PurchaseParam(productDetails: product),
      );
      if (!started) {
        _setState(PurchaseState.error, 'Satın alma başlatılamadı.');
      }
    } on Object {
      _setState(PurchaseState.error, 'Satın alma başlatılamadı.');
    }
  }

  Future<void> restorePurchases() async {
    _setState(PurchaseState.purchasing, 'Satın almalar geri yükleniyor…');
    try {
      await _store.restorePurchases();
    } on Object {
      _setState(PurchaseState.error, 'Satın almalar geri yüklenemedi.');
    }
  }

  Future<void> _handlePurchases(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      if (purchase.productID != premiumProductId) continue;
      try {
        switch (purchase.status) {
          case PurchaseStatus.purchased:
          case PurchaseStatus.restored:
            await _repository.updatePremium(true);
            _isPremium = true;
            _setState(
              PurchaseState.success,
              'Premium üyeliğin etkinleştirildi.',
            );
            break;
          case PurchaseStatus.pending:
            _setState(PurchaseState.purchasing, 'Satın alma onayı bekleniyor…');
            break;
          case PurchaseStatus.canceled:
            _setState(PurchaseState.ready, 'Satın alma iptal edildi.');
            break;
          case PurchaseStatus.error:
            _setState(PurchaseState.error, 'Satın alma tamamlanamadı.');
            break;
        }
      } finally {
        if (purchase.pendingCompletePurchase) {
          try {
            await _store.completePurchase(purchase);
          } on Object {
            // Tamamlama hatası bir sonraki mağaza güncellemesinde tekrar denenir.
          }
        }
      }
    }
  }

  void _setState(PurchaseState state, [String? message]) {
    _state = state;
    _message = message;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
