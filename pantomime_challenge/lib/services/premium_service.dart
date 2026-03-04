import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum PremiumProductType {
  premiumLifetime,
  premiumMonthly,
  trendPack,
}

class PremiumService {
  static final PremiumService _instance = PremiumService._internal();
  factory PremiumService() => _instance;
  PremiumService._internal();

  static const String _premiumKey = 'is_premium_user';
  static const String _trendPackExpiryKey = 'trend_pack_expiry';
  static const Duration _trendPackAccessDuration = Duration(days: 7);

  static const Map<PremiumProductType, String> _productIds = {
    PremiumProductType.premiumLifetime: 'pantomime_premium',
    PremiumProductType.premiumMonthly: 'pantomime_plus_monthly',
    PremiumProductType.trendPack: 'trend_pack_weekly',
  };

  // Kategorien
  static const List<String> premiumCategories = [
    'Promis',
    'Filme & Serien',
    'Abstrakt',
    'Länder & Städte',
  ];

  static const List<String> freeCategories = [
    'Alltag',
    'Berufe',
    'Tiere',
    'Sportarten',
    'Essen & Trinken',
    'Gegenstände',
  ];

  final ValueNotifier<bool> premiumNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<bool> trendPackActiveNotifier = ValueNotifier<bool>(false);

  bool _isPremium = false;
  bool get isPremium => _isPremium;

  DateTime? _trendPackExpiry;
  DateTime? get trendPackExpiry => _trendPackExpiry;
  bool get hasActiveTrendPack =>
      _trendPackExpiry != null && _trendPackExpiry!.isAfter(DateTime.now());

  final Map<PremiumProductType, ProductDetails> _productDetails = {};
  bool _productsLoaded = false;
  bool _isInitializing = false;

  StreamSubscription<List<PurchaseDetails>>? _purchaseUpdateSubscription;

  Future<void> initialize() async {
    if (_isInitializing) return;
    _isInitializing = true;
    try {
      await _loadPremiumStatus();
      await _initializeInAppPurchase();
    } finally {
      _isInitializing = false;
    }
  }

  Future<void> _loadPremiumStatus() async {
    final prefs = await SharedPreferences.getInstance();
    _isPremium = prefs.getBool(_premiumKey) ?? false;
    premiumNotifier.value = _isPremium;

    final expiryString = prefs.getString(_trendPackExpiryKey);
    if (expiryString != null) {
      final expiry = DateTime.tryParse(expiryString);
      if (expiry != null && expiry.isAfter(DateTime.now())) {
        _trendPackExpiry = expiry;
      } else {
        _trendPackExpiry = null;
      }
    }
    trendPackActiveNotifier.value = hasActiveTrendPack;
  }

  Future<void> _savePremiumStatus(bool isPremium) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_premiumKey, isPremium);
    _isPremium = isPremium;
    premiumNotifier.value = isPremium;
  }

  Future<void> _activateTrendPackAccess() async {
    final prefs = await SharedPreferences.getInstance();
    _trendPackExpiry = DateTime.now().add(_trendPackAccessDuration);
    await prefs.setString(_trendPackExpiryKey, _trendPackExpiry!.toIso8601String());
    trendPackActiveNotifier.value = true;
  }

  Future<void> _initializeInAppPurchase() async {
    try {
      final available = await InAppPurchase.instance.isAvailable();
      if (!available) {
        print('In-App-Purchase nicht verfügbar');
        return;
      }

      _purchaseUpdateSubscription ??=
          InAppPurchase.instance.purchaseStream.listen(
        _handlePurchaseUpdate,
        onDone: () => _purchaseUpdateSubscription?.cancel(),
        onError: (error) => print('Purchase Stream Error: $error'),
      );

      await _loadProductDetails();
    } catch (e, stackTrace) {
      print('Fehler bei IAP Initialisierung: $e');
      print(stackTrace);
    }
  }

  Future<void> _loadProductDetails() async {
    if (_productsLoaded) return;

    try {
      final response = await InAppPurchase.instance.queryProductDetails(
        _productIds.values.toSet(),
      );

      if (response.error != null) {
        print('Fehler beim Laden der Produkte: ${response.error}');
        return;
      }

      if (response.productDetails.isEmpty) {
        print('Keine Produkte gefunden. Prüfe Produkt-IDs in App/Store.');
        return;
      }

      _productDetails.clear();
      for (final product in response.productDetails) {
        final type = _mapProductIdToType(product.id);
        if (type != null) {
          _productDetails[type] = product;
          print('Produkt geladen: ${product.id} - ${product.price}');
        }
      }
      _productsLoaded = true;
    } catch (e) {
      print('Produkt-Details konnten nicht geladen werden: $e');
    }
  }

  String getPrice(PremiumProductType type) {
    final product = _productDetails[type];
    if (product != null) return product.price;

    switch (type) {
      case PremiumProductType.premiumLifetime:
        return '€2,99';
      case PremiumProductType.premiumMonthly:
        return '€0,99'; // Optimiert für niedrigere Einstiegshürde
      case PremiumProductType.trendPack:
        return '€0,99';
    }
  }

  Future<bool> purchasePremiumLifetime() async {
    return _purchaseProduct(PremiumProductType.premiumLifetime);
  }

  Future<bool> purchasePremiumMonthly() async {
    return _purchaseProduct(PremiumProductType.premiumMonthly);
  }

  Future<bool> purchaseTrendPack() async {
    return _purchaseProduct(PremiumProductType.trendPack);
  }

  Future<bool> _purchaseProduct(PremiumProductType type) async {
    try {
      final available = await InAppPurchase.instance.isAvailable();
      if (!available) {
        print('IAP nicht verfügbar.');
        return false;
      }

      if (!_productsLoaded) {
        await _loadProductDetails();
      }

      final product = _productDetails[type];
      if (product == null) {
        print('Produktdetails für $type nicht verfügbar');
        return false;
      }

      final purchaseParam = PurchaseParam(productDetails: product);

      if (type == PremiumProductType.trendPack) {
        return await InAppPurchase.instance.buyConsumable(
          purchaseParam: purchaseParam,
          autoConsume: true,
        );
      } else {
        return await InAppPurchase.instance.buyNonConsumable(
          purchaseParam: purchaseParam,
        );
      }
    } catch (e) {
      print('Fehler beim Kauf von $type: $e');
      return false;
    }
  }

  Future<void> _handlePurchaseUpdate(
      List<PurchaseDetails> purchaseDetailsList) async {
    for (final purchaseDetails in purchaseDetailsList) {
      switch (purchaseDetails.status) {
        case PurchaseStatus.pending:
          print('Kauf wird verarbeitet: ${purchaseDetails.productID}');
          break;
        case PurchaseStatus.error:
          print('Purchase Error: ${purchaseDetails.error}');
          break;
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          await _processCompletedPurchase(purchaseDetails);
          break;
        case PurchaseStatus.canceled:
          print('Kauf abgebrochen: ${purchaseDetails.productID}');
          break;
      }

      if (purchaseDetails.pendingCompletePurchase) {
        await InAppPurchase.instance.completePurchase(purchaseDetails);
      }
    }
  }

  Future<void> _processCompletedPurchase(PurchaseDetails details) async {
    final productId = details.productID;
    final matchedType = _mapProductIdToType(productId);

    if (matchedType == null) {
      print('Unbekanntes Produkt: $productId');
      return;
    }

    switch (matchedType) {
      case PremiumProductType.premiumLifetime:
      case PremiumProductType.premiumMonthly:
        await _savePremiumStatus(true);
        print('Premium aktiviert über Produkt: $productId');
        break;
      case PremiumProductType.trendPack:
        await _activateTrendPackAccess();
        print('Trend-Pack aktiviert (gültig bis ${_trendPackExpiry?.toIso8601String()})');
        break;
    }
  }

  Future<bool> restorePurchases() async {
    try {
      await InAppPurchase.instance.restorePurchases();
      final prefs = await SharedPreferences.getInstance();
      final restoredPremium = prefs.getBool(_premiumKey) ?? false;
      final expiryString = prefs.getString(_trendPackExpiryKey);
      if (expiryString != null) {
        final expiry = DateTime.tryParse(expiryString);
        if (expiry != null && expiry.isAfter(DateTime.now())) {
          _trendPackExpiry = expiry;
        }
      }
      trendPackActiveNotifier.value = hasActiveTrendPack;
      if (restoredPremium) {
        await _savePremiumStatus(true);
      }
      return restoredPremium || hasActiveTrendPack;
    } catch (e) {
      print('Fehler beim Restaurieren: $e');
      return false;
    }
  }

  void dispose() {
    _purchaseUpdateSubscription?.cancel();
  }

  bool isPremiumCategory(String category) {
    return premiumCategories.contains(category);
  }

  PremiumProductType? _mapProductIdToType(String productId) {
    for (final entry in _productIds.entries) {
      if (entry.value == productId) return entry.key;
    }
    return null;
  }

  bool isCategoryAvailable(String category) {
    if (isPremium) return true;
    return !isPremiumCategory(category);
  }

  List<String> getAvailableCategories() {
    if (isPremium) {
      return [...freeCategories, ...premiumCategories];
    }
    return freeCategories;
  }

  String? get trendPackExpiryLabel {
    if (!hasActiveTrendPack || _trendPackExpiry == null) return null;
    final expiry = _trendPackExpiry!.toLocal();
    final twoDigits = (int value) => value.toString().padLeft(2, '0');
    final date =
        '${twoDigits(expiry.day)}.${twoDigits(expiry.month)}.${expiry.year}';
    final time =
        '${twoDigits(expiry.hour)}:${twoDigits(expiry.minute)}';
    return '$date $time';
  }

  Future<void> setPremiumStatus(bool isPremium) async {
    await _savePremiumStatus(isPremium);
  }

  Future<void> simulatePremiumPurchase() async {
    await _savePremiumStatus(true);
  }
}
