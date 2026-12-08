import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../repositories/mock_seed_data.dart';

enum CouponValidationResult { valid, notFound, expired, alreadyUsed, belowMinimum }

class CouponCheck {
  const CouponCheck(this.result, {this.missingAmount = 0, this.coupon});

  final CouponValidationResult result;
  final int missingAmount;
  final CouponModel? coupon;
}

/// Top-level Locale & Theme tone provider so switching Arabic <-> English or #141518 <-> #000000
/// updates instantly and never resets app state.
class LocaleProvider extends ChangeNotifier {
  Locale _locale = const Locale('ar');
  bool _pureBlack = false;
  bool _reversedPalette = false;

  Locale get locale => _locale;
  String get languageCode => _locale.languageCode;
  bool get isArabic => _locale.languageCode == 'ar';
  bool get isPureBlack => _pureBlack;
  bool get isReversedPalette => _reversedPalette;

  void setLocale(Locale locale) {
    if (_locale == locale) return;
    _locale = locale;
    notifyListeners();
  }

  void toggleLocale() {
    setLocale(isArabic ? const Locale('en') : const Locale('ar'));
  }

  void setPureBlack(bool value) {
    if (_pureBlack == value) return;
    _pureBlack = value;
    notifyListeners();
  }

  void setReversedPalette(bool value) {
    if (_reversedPalette == value) return;
    _reversedPalette = value;
    notifyListeners();
  }
}

/// Central in-memory prototype state shared across all 10 features.
/// Preserves checkout draft, cart, active car, rewards, documents, and notifications across locale switches.
class AppState extends ChangeNotifier {
  AppState() {
    _cars = MockSeedData.cars();
    _activeCarId = _cars.isNotEmpty ? _cars.first.id : null;
    _maintenance = MockSeedData.maintenanceItems();
    _products = MockSeedData.products();
    _coupons = MockSeedData.coupons();
    _pointsHistory = MockSeedData.pointsHistory();
    _invoices = MockSeedData.invoices();
    _documents = MockSeedData.documents();
    _news = MockSeedData.newsArticles();
    _notifications = MockSeedData.notifications();
  }

  // Profile
  String userName = 'Karim';
  String userNameAr = 'كريم';
  String userPhone = '+20 100 452 8891';
  bool profileCompleted = false;
  bool notifMaintenance = true;
  bool notifDocuments = true;
  bool notifOffers = true;

  // Garage
  late List<CarModel> _cars;
  String? _activeCarId;
  late List<MaintenanceItem> _maintenance;

  // Rewards
  int _oilPunchCount = 3; // 3 of 5 completed -> advancing twice unlocks FREE
  late List<CouponModel> _coupons;
  late List<PointsEntry> _pointsHistory;
  final int referredFriends = 2;
  final String referralCode = 'BOOST-KARIM26';

  // Shop & Cart & Persistent Checkout Draft (survives language switches!)
  late List<ProductModel> _products;
  final List<CartItem> _cart = [];
  final Set<String> _notifyMeProductIds = {};
  final Set<String> _favoriteProductIds = {'p_1', 'p_5'};
  String? _activeCouponCode;
  bool _usePointsInCart = false;

  // Checkout draft state
  int checkoutStep = 0; // 0: Contact, 1: Delivery, 2: Payment
  String checkoutName = 'Karim Mansour';
  String checkoutPhone = '01004528891';
  String checkoutCity = 'New Cairo';
  String checkoutAddress = 'Fifth Settlement, Street 90, Bldg 14';
  bool checkoutBillingSame = true;
  String checkoutBillingAddress = '';
  String checkoutPaymentMethod = 'cod'; // cod, card, wallet
  String checkoutCardNumber = '';
  String checkoutCardExpiry = '';
  String checkoutCardCvv = '';
  String checkoutWalletPhone = '';

  // Invoices, Documents, News, Notifications
  late List<InvoiceModel> _invoices;
  late List<DocumentModel> _documents;
  late List<NewsArticle> _news;
  late List<NotificationItem> _notifications;

  // --- Getters ---
  List<CarModel> get cars => List.unmodifiable(_cars);
  String? get activeCarId => _activeCarId;
  CarModel? get activeCar {
    if (_cars.isEmpty) return null;
    return _cars.firstWhere(
      (c) => c.id == _activeCarId,
      orElse: () => _cars.first,
    );
  }

  List<MaintenanceItem> maintenanceForCar(String carId) {
    final car = _cars.where((c) => c.id == carId).firstOrNull;
    final odo = car?.odometerKm ?? 0;
    final now = DateTime.now();
    final items = _maintenance.where((m) => m.carId == carId).toList();
    // Serial Position Law: most urgent (highest ratio) first.
    items.sort((a, b) => b.effectiveRatio(odo, now).compareTo(a.effectiveRatio(odo, now)));
    return items;
  }

  MaintenanceItem? get nextUrgentMaintenance {
    final car = activeCar;
    if (car == null) return null;
    final list = maintenanceForCar(car.id);
    return list.isEmpty ? null : list.first;
  }

  int get oilPunchCount => _oilPunchCount;
  List<CouponModel> get coupons => List.unmodifiable(_coupons);
  List<PointsEntry> get pointsHistory {
    final copy = [..._pointsHistory]..sort((a, b) => b.date.compareTo(a.date));
    return copy;
  }

  int get pointsBalance {
    int total = 0;
    for (final entry in _pointsHistory) {
      total += entry.isEarned ? entry.points : -entry.points;
    }
    return total < 0 ? 0 : total;
  }

  /// 100 pts = 10 EGP
  int get pointsCashValueEgp => (pointsBalance / 10).floor();

  List<ProductModel> get products => List.unmodifiable(_products);
  List<CartItem> get cart => List.unmodifiable(_cart);
  int get cartCount => _cart.fold<int>(0, (sum, item) => sum + item.quantity);
  String? get activeCouponCode => _activeCouponCode;
  bool get usePointsInCart => _usePointsInCart;
  bool isNotifiedForProduct(String productId) => _notifyMeProductIds.contains(productId);
  bool isFavorite(String productId) => _favoriteProductIds.contains(productId);
  bool get hasUnfinishedCheckout => _cart.isNotEmpty && checkoutStep > 0;

  ProductModel? productById(String id) => _products.where((p) => p.id == id).firstOrNull;

  ProductVariant? variantById(ProductModel product, String variantId) {
    return product.variants.where((v) => v.id == variantId).firstOrNull ??
        (product.variants.isNotEmpty ? product.variants.first : null);
  }

  int unitPriceFor(CartItem item) {
    final p = productById(item.productId);
    if (p == null) return 0;
    final v = variantById(p, item.variantId);
    return p.price + (v?.priceDelta ?? 0);
  }

  int get cartSubtotal {
    int sum = 0;
    for (final item in _cart) {
      sum += unitPriceFor(item) * item.quantity;
    }
    return sum;
  }

  static const int freeShippingThreshold = 1500;
  static const int shippingFeeFlat = 60;

  int get cartCouponDiscount {
    if (_activeCouponCode == null) return 0;
    final coupon = _coupons.where((c) => c.code.toUpperCase() == _activeCouponCode!.toUpperCase()).firstOrNull;
    if (coupon == null || coupon.status != CouponStatus.available) return 0;
    if (cartSubtotal < coupon.minOrder) return 0;
    final raw = (cartSubtotal * coupon.discountPercent / 100).round();
    return raw > coupon.maxDiscount ? coupon.maxDiscount : raw;
  }

  /// Apply coupon first, then points (points cover up to 50% of order total after coupon).
  int get cartPointsDiscountEgp {
    if (!_usePointsInCart || cartSubtotal <= 0) return 0;
    final afterCoupon = (cartSubtotal - cartCouponDiscount).clamp(0, cartSubtotal);
    final maxByRule = (afterCoupon * 0.5).floor();
    final available = pointsCashValueEgp;
    return available < maxByRule ? available : maxByRule;
  }

  int get cartPointsUsed => cartPointsDiscountEgp * 10;

  int get cartShipping =>
      _cart.isEmpty ? 0 : (cartSubtotal >= freeShippingThreshold ? 0 : shippingFeeFlat);

  int get cartTotal {
    if (_cart.isEmpty) return 0;
    final total = cartSubtotal - cartCouponDiscount - cartPointsDiscountEgp + cartShipping;
    return total < 0 ? 0 : total;
  }

  int get cartVatIncluded => cartTotal <= 0 ? 0 : (cartTotal - (cartTotal / 1.14)).round();

  List<InvoiceModel> get invoices {
    final copy = [..._invoices]..sort((a, b) => b.date.compareTo(a.date));
    return copy;
  }

  InvoiceModel? invoiceById(String id) => _invoices.where((i) => i.id == id).firstOrNull;

  List<DocumentModel> get documents {
    final copy = [..._documents]..sort((a, b) => a.expiryDate.compareTo(b.expiryDate));
    return copy;
  }

  int get favoriteCount => _favoriteProductIds.length;
  int get availableCouponsCount =>
      _coupons.where((c) => c.status == CouponStatus.available).length;
  int get unpaidInvoicesCount =>
      _invoices.where((i) => i.status == InvoiceStatus.unpaid).length;
  int get documentsMissingPhotoCount => _documents.where((d) => !d.hasPhoto).length;

  List<DocumentModel> get alertDocuments {
    final now = DateTime.now();
    return documents.where((d) => d.isInReminderWindow(now)).toList();
  }

  List<NewsArticle> get news => List.unmodifiable(_news);
  List<NotificationItem> get notifications => List.unmodifiable(_notifications);
  int get unreadNotificationsCount => _notifications.where((n) => !n.isRead).length;

  // --- Garage Actions ---
  void selectCar(String carId) {
    if (_activeCarId == carId) return;
    _activeCarId = carId;
    notifyListeners();
  }

  bool addCar({
    required String brand,
    required String model,
    required int year,
    required String plate,
    required LocalizedText color,
    required int odometerKm,
  }) {
    if (_cars.length >= 5) return false;
    final id = 'car_${DateTime.now().millisecondsSinceEpoch}';
    final car = CarModel(
      id: id,
      brand: brand.trim(),
      model: model.trim(),
      year: year,
      plate: plate.trim(),
      color: color,
      odometerKm: odometerKm,
    );
    _cars.add(car);
    _activeCarId = id;
    final now = DateTime.now();
    _maintenance.addAll([
      MaintenanceItem(
        id: 'm_${id}_1',
        carId: id,
        title: const LocalizedText(ar: 'زيت المحرك', en: 'Engine Oil'),
        isEngineOil: true,
        lastServiceKm: odometerKm,
        lastServiceDate: now,
        intervalKm: 10000,
        intervalMonths: 6,
      ),
      MaintenanceItem(
        id: 'm_${id}_2',
        carId: id,
        title: const LocalizedText(ar: 'تيل الفرامل', en: 'Brake Pads'),
        lastServiceKm: odometerKm,
        lastServiceDate: now,
        intervalKm: 20000,
        intervalMonths: 18,
      ),
      MaintenanceItem(
        id: 'm_${id}_3',
        carId: id,
        title: const LocalizedText(ar: 'فلتر التكييف', en: 'Cabin Filter'),
        lastServiceKm: odometerKm,
        lastServiceDate: now,
        intervalKm: 15000,
        intervalMonths: 12,
      ),
      MaintenanceItem(
        id: 'm_${id}_4',
        carId: id,
        title: const LocalizedText(ar: 'تبديل وترصيص الكاوتش', en: 'Tire Rotation'),
        lastServiceKm: odometerKm,
        lastServiceDate: now,
        intervalKm: 10000,
        intervalMonths: 6,
      ),
    ]);
    notifyListeners();
    return true;
  }

  void updateCar(CarModel updated) {
    final idx = _cars.indexWhere((c) => c.id == updated.id);
    if (idx == -1) return;
    _cars[idx] = updated;
    notifyListeners();
  }

  /// Removes car & returns a restore closure for 5-second Undo snackbar.
  VoidCallback deleteCar(String carId) {
    final idx = _cars.indexWhere((c) => c.id == carId);
    if (idx == -1) return () {};
    final removedCar = _cars.removeAt(idx);
    final removedMaintenance = _maintenance.where((m) => m.carId == carId).toList();
    _maintenance.removeWhere((m) => m.carId == carId);
    final previousActive = _activeCarId;
    if (_activeCarId == carId) {
      _activeCarId = _cars.isNotEmpty ? _cars.first.id : null;
    }
    notifyListeners();

    return () {
      _cars.insert(idx.clamp(0, _cars.length), removedCar);
      _maintenance.addAll(removedMaintenance);
      _activeCarId = previousActive ?? removedCar.id;
      notifyListeners();
    };
  }

  void updateOdometer(String carId, int newKm) {
    final idx = _cars.indexWhere((c) => c.id == carId);
    if (idx == -1) return;
    final car = _cars[idx];
    _cars[idx] = car.copyWith(odometerKm: newKm);

    // Sync overdue notifications live
    final now = DateTime.now();
    for (final item in maintenanceForCar(carId)) {
      if (item.status(newKm, now) == MaintenanceStatus.overdue) {
        final overKm = -item.remainingKm(newKm);
        final notifId = 'notif_overdue_${item.id}';
        _notifications.removeWhere((n) => n.id == notifId);
        _notifications.insert(
          0,
          NotificationItem(
            id: notifId,
            title: LocalizedText(
              ar: '${item.title.ar} متأخرة ${overKm > 0 ? "$overKm كم" : ""}',
              en: '${item.title.en} overdue${overKm > 0 ? " by $overKm km" : ""}',
            ),
            subtitle: LocalizedText(
              ar: '${car.displayName} • راجع جدول الصيانة في جراجي',
              en: '${car.displayName} • Check schedule in Garage',
            ),
            date: now,
            targetRoute: '/garage',
            icon: Icons.warning_amber_rounded,
            tone: NotificationTone.danger,
          ),
        );
      }
    }
    notifyListeners();
  }

  /// Returns true if completing this item unlocked the FREE 5th oil change.
  bool markMaintenanceDone(String itemId, {int? atKm, DateTime? atDate}) {
    final idx = _maintenance.indexWhere((m) => m.id == itemId);
    if (idx == -1) return false;
    final item = _maintenance[idx];
    final car = _cars.where((c) => c.id == item.carId).firstOrNull;
    final km = atKm ?? car?.odometerKm ?? item.lastServiceKm;
    final date = atDate ?? DateTime.now();

    _maintenance[idx] = item.copyWith(lastServiceKm: km, lastServiceDate: date);
    _notifications.removeWhere((n) => n.id == 'notif_overdue_$itemId');

    bool unlockedFree = false;
    if (item.isEngineOil) {
      if (_oilPunchCount < 5) {
        _oilPunchCount += 1;
        if (_oilPunchCount == 5) {
          unlockedFree = true;
        }
      } else {
        _oilPunchCount = 1;
      }
    }
    notifyListeners();
    return unlockedFree;
  }

  void addCustomMaintenanceItem({
    required String carId,
    required String name,
    required int intervalKm,
    required int intervalMonths,
  }) {
    final car = _cars.where((c) => c.id == carId).firstOrNull;
    _maintenance.add(
      MaintenanceItem(
        id: 'm_custom_${DateTime.now().millisecondsSinceEpoch}',
        carId: carId,
        title: LocalizedText(ar: name.trim(), en: name.trim()),
        lastServiceKm: car?.odometerKm ?? 0,
        lastServiceDate: DateTime.now(),
        intervalKm: intervalKm,
        intervalMonths: intervalMonths,
      ),
    );
    notifyListeners();
  }

  void addPastService({
    required String carId,
    required String maintenanceItemId,
    required DateTime date,
    required int km,
    required int cost,
  }) {
    markMaintenanceDone(maintenanceItemId, atKm: km, atDate: date);
    final car = _cars.where((c) => c.id == carId).firstOrNull;
    final item = _maintenance.where((m) => m.id == maintenanceItemId).firstOrNull;
    if (cost > 0 && car != null && item != null) {
      _invoices.insert(
        0,
        InvoiceModel(
          id: 'inv_${DateTime.now().millisecondsSinceEpoch}',
          number: 'RW-${DateTime.now().year}-${1050 + _invoices.length}',
          date: date,
          carLabel: car.displayName,
          type: InvoiceType.service,
          status: InvoiceStatus.paid,
          items: [
            InvoiceLineItem(title: item.title, qty: 1, unitPrice: cost),
          ],
          subtotal: cost,
          discount: 0,
          pointsDiscount: 0,
          shipping: 0,
          total: cost,
        ),
      );
      notifyListeners();
    }
  }

  void addBookingReminder({
    required String carName,
    required String branchAr,
    required String branchEn,
    required String slotText,
  }) {
    _notifications.insert(
      0,
      NotificationItem(
        id: 'notif_book_${DateTime.now().millisecondsSinceEpoch}',
        title: LocalizedText(
          ar: 'موعد صيانة مؤكد • $branchAr',
          en: 'Service booking confirmed • $branchEn',
        ),
        subtitle: LocalizedText(
          ar: '$carName • $slotText',
          en: '$carName • $slotText',
        ),
        date: DateTime.now(),
        targetRoute: '/garage',
        icon: Icons.event_available_rounded,
        tone: NotificationTone.success,
      ),
    );
    notifyListeners();
  }

  // --- Shop & Cart Actions ---
  int maxQtyFor(String productId, String variantId, {bool orderAnyway = false}) {
    final p = productById(productId);
    if (p == null) return 10;
    final v = variantById(p, variantId);
    if (orderAnyway || v == null || v.isSoldOut) return 10;
    return v.stock < 10 ? v.stock : 10;
  }

  /// Adds to cart optimistically. Returns false if quantity limit is reached.
  bool addToCart(String productId, String variantId, {int qty = 1, bool orderAnyway = false}) {
    final maxAllowed = maxQtyFor(productId, variantId, orderAnyway: orderAnyway);
    final idx = _cart.indexWhere((c) => c.productId == productId && c.variantId == variantId);
    if (idx != -1) {
      final nextQty = _cart[idx].quantity + qty;
      if (nextQty > maxAllowed) {
        _cart[idx] = _cart[idx].copyWith(quantity: maxAllowed);
        notifyListeners();
        return false;
      }
      _cart[idx] = _cart[idx].copyWith(quantity: nextQty);
    } else {
      _cart.add(CartItem(
        productId: productId,
        variantId: variantId,
        quantity: qty.clamp(1, maxAllowed),
        orderAnyway: orderAnyway,
      ));
    }
    notifyListeners();
    return true;
  }

  bool updateCartQty(String productId, String variantId, int nextQty) {
    final idx = _cart.indexWhere((c) => c.productId == productId && c.variantId == variantId);
    if (idx == -1) return true;
    if (nextQty <= 0) {
      _cart.removeAt(idx);
      notifyListeners();
      return true;
    }
    final maxAllowed = maxQtyFor(productId, variantId, orderAnyway: _cart[idx].orderAnyway);
    if (nextQty > maxAllowed) {
      return false;
    }
    _cart[idx] = _cart[idx].copyWith(quantity: nextQty);
    notifyListeners();
    return true;
  }

  VoidCallback removeCartItem(String productId, String variantId) {
    final idx = _cart.indexWhere((c) => c.productId == productId && c.variantId == variantId);
    if (idx == -1) return () {};
    final removed = _cart.removeAt(idx);
    notifyListeners();
    return () {
      _cart.insert(idx.clamp(0, _cart.length), removed);
      notifyListeners();
    };
  }

  void toggleNotifyMe(String productId) {
    if (_notifyMeProductIds.contains(productId)) {
      _notifyMeProductIds.remove(productId);
    } else {
      _notifyMeProductIds.add(productId);
    }
    notifyListeners();
  }

  void toggleFavorite(String productId) {
    if (_favoriteProductIds.contains(productId)) {
      _favoriteProductIds.remove(productId);
    } else {
      _favoriteProductIds.add(productId);
    }
    notifyListeners();
  }

  void toggleUsePoints(bool value) {
    _usePointsInCart = value;
    notifyListeners();
  }

  CouponCheck applyCouponCode(String rawCode, {bool ignoreMinimum = false}) {
    final code = rawCode.trim().toUpperCase();
    final coupon = _coupons.where((c) => c.code.toUpperCase() == code).firstOrNull;
    if (coupon == null) {
      return const CouponCheck(CouponValidationResult.notFound);
    }
    if (coupon.status == CouponStatus.used) {
      return CouponCheck(CouponValidationResult.alreadyUsed, coupon: coupon);
    }
    if (coupon.status == CouponStatus.expired || coupon.expiryDate.isBefore(DateTime.now())) {
      return CouponCheck(CouponValidationResult.expired, coupon: coupon);
    }
    if (!ignoreMinimum && cartSubtotal < coupon.minOrder) {
      return CouponCheck(
        CouponValidationResult.belowMinimum,
        missingAmount: coupon.minOrder - cartSubtotal,
        coupon: coupon,
      );
    }
    _activeCouponCode = coupon.code;
    notifyListeners();
    return CouponCheck(CouponValidationResult.valid, coupon: coupon);
  }

  void clearActiveCoupon() {
    _activeCouponCode = null;
    notifyListeners();
  }

  VoidCallback deleteCoupon(String code) {
    final idx = _coupons.indexWhere((c) => c.code == code);
    if (idx == -1) return () {};
    final removed = _coupons.removeAt(idx);
    final wasActive = _activeCouponCode == code;
    if (wasActive) _activeCouponCode = null;
    notifyListeners();
    return () {
      _coupons.insert(idx.clamp(0, _coupons.length), removed);
      if (wasActive) _activeCouponCode = code;
      notifyListeners();
    };
  }

  /// Completes checkout: auto-creates Invoice, deducts redeemed points, adds earned points, clears cart.
  ({InvoiceModel invoice, int earnedPoints}) completeCheckout() {
    final now = DateTime.now();
    final invId = 'inv_${now.millisecondsSinceEpoch}';
    final invNumber = 'RW-${now.year}-${1050 + _invoices.length}';
    final lineItems = _cart.map((item) {
      final p = productById(item.productId)!;
      return InvoiceLineItem(
        title: p.name,
        qty: item.quantity,
        unitPrice: unitPriceFor(item),
      );
    }).toList();

    final sub = cartSubtotal;
    final disc = cartCouponDiscount;
    final ptsDisc = cartPointsDiscountEgp;
    final ptsUsed = cartPointsUsed;
    final ship = cartShipping;
    final tot = cartTotal;

    final invoice = InvoiceModel(
      id: invId,
      number: invNumber,
      date: now,
      carLabel: activeCar?.displayName ?? 'Boost Performance Shop',
      type: InvoiceType.shop,
      status: InvoiceStatus.paid,
      items: lineItems,
      subtotal: sub,
      discount: disc,
      pointsDiscount: ptsDisc,
      shipping: ship,
      total: tot,
    );
    _invoices.insert(0, invoice);

    if (ptsUsed > 0) {
      _pointsHistory.insert(
        0,
        PointsEntry(
          id: 'pt_spent_${now.millisecondsSinceEpoch}',
          title: LocalizedText(
            ar: 'استبدال نقاط في فاتورة #$invNumber',
            en: 'Redeemed on Invoice #$invNumber',
          ),
          points: ptsUsed,
          date: now,
          isEarned: false,
        ),
      );
    }

    final earnedPoints = (tot / 10).round().clamp(25, 1000);
    _pointsHistory.insert(
      0,
      PointsEntry(
        id: 'pt_earn_${now.millisecondsSinceEpoch}',
        title: LocalizedText(
          ar: 'مكافأة طلب المتجر #$invNumber',
          en: 'Shop Order Reward #$invNumber',
        ),
        points: earnedPoints,
        date: now,
        isEarned: true,
      ),
    );

    if (_activeCouponCode != null && disc > 0) {
      final cIdx = _coupons.indexWhere((c) => c.code == _activeCouponCode);
      if (cIdx != -1) {
        _coupons[cIdx] = _coupons[cIdx].copyWith(status: CouponStatus.used);
      }
    }

    _notifications.insert(
      0,
      NotificationItem(
        id: 'notif_order_${now.millisecondsSinceEpoch}',
        title: LocalizedText(
          ar: 'تم تأكيد طلبك #$invNumber',
          en: 'Order #$invNumber confirmed',
        ),
        subtitle: LocalizedText(
          ar: 'كسبت +$earnedPoints نقطة • اضغط لعرض الفاتورة',
          en: 'Earned +$earnedPoints pts • Tap to view invoice',
        ),
        date: now,
        targetRoute: '/invoices/$invId',
        icon: Icons.receipt_long_rounded,
        tone: NotificationTone.success,
      ),
    );

    _cart.clear();
    _activeCouponCode = null;
    _usePointsInCart = false;
    checkoutStep = 0;
    notifyListeners();
    return (invoice: invoice, earnedPoints: earnedPoints);
  }

  // --- Documents Actions ---
  void saveDocument(DocumentModel doc) {
    final idx = _documents.indexWhere((d) => d.id == doc.id);
    if (idx != -1) {
      _documents[idx] = doc;
    } else {
      _documents.add(doc);
    }

    final now = DateTime.now();
    if (doc.isInReminderWindow(now)) {
      final notifId = 'notif_doc_${doc.id}';
      _notifications.removeWhere((n) => n.id == notifId);
      final isExpired = doc.status(now) == DocumentStatus.expired;
      _notifications.insert(
        0,
        NotificationItem(
          id: notifId,
          title: LocalizedText(
            ar: isExpired ? 'مستند منتهي (${doc.number})' : 'مستند قرب ينتهي (${doc.number})',
            en: isExpired ? 'Document expired (${doc.number})' : 'Document expiring soon (${doc.number})',
          ),
          subtitle: const LocalizedText(
            ar: 'اضغط لمراجعة المستندات والتجديد',
            en: 'Tap to review in Documents',
          ),
          date: now,
          targetRoute: '/documents',
          icon: Icons.description_outlined,
          tone: isExpired ? NotificationTone.danger : NotificationTone.warning,
        ),
      );
    }
    notifyListeners();
  }

  VoidCallback deleteDocument(String docId) {
    final idx = _documents.indexWhere((d) => d.id == docId);
    if (idx == -1) return () {};
    final removed = _documents.removeAt(idx);
    notifyListeners();
    return () {
      _documents.insert(idx.clamp(0, _documents.length), removed);
      notifyListeners();
    };
  }

  // --- News Actions ---
  void toggleBookmark(String articleId) {
    final idx = _news.indexWhere((a) => a.id == articleId);
    if (idx == -1) return;
    _news[idx] = _news[idx].copyWith(isBookmarked: !_news[idx].isBookmarked);
    notifyListeners();
  }

  // --- Notifications Actions ---
  void markNotificationRead(String id) {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx == -1) return;
    _notifications[idx] = _notifications[idx].copyWith(isRead: true);
    notifyListeners();
  }

  void markAllNotificationsRead() {
    _notifications = _notifications.map((n) => n.copyWith(isRead: true)).toList();
    notifyListeners();
  }

  VoidCallback deleteNotification(String id) {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx == -1) return () {};
    final removed = _notifications.removeAt(idx);
    notifyListeners();
    return () {
      _notifications.insert(idx.clamp(0, _notifications.length), removed);
      notifyListeners();
    };
  }

  // --- Profile Actions ---
  void updateNotificationPrefs({bool? maintenance, bool? documents, bool? offers}) {
    if (maintenance != null) notifMaintenance = maintenance;
    if (documents != null) notifDocuments = documents;
    if (offers != null) notifOffers = offers;
    notifyListeners();
  }

  void markProfileCompleted() {
    profileCompleted = true;
    notifyListeners();
  }

  void updateProfile({
    required String nameEn,
    required String nameAr,
    required String phone,
  }) {
    if (nameEn.trim().isNotEmpty) {
      userName = nameEn.trim();
      checkoutName = nameEn.trim();
    }
    if (nameAr.trim().isNotEmpty) {
      userNameAr = nameAr.trim();
    }
    if (phone.trim().isNotEmpty) {
      userPhone = phone.trim();
      checkoutPhone = phone.trim();
    }
    profileCompleted = true;
    notifyListeners();
  }

  void updateDeliveryDefaults({
    required String city,
    required String address,
    required String paymentMethod,
  }) {
    if (city.trim().isNotEmpty) checkoutCity = city.trim();
    if (address.trim().isNotEmpty) checkoutAddress = address.trim();
    checkoutPaymentMethod = paymentMethod;
    notifyListeners();
  }
}
