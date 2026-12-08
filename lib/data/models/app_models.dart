import 'package:flutter/material.dart';

class LocalizedText {
  const LocalizedText({required this.ar, required this.en});

  final String ar;
  final String en;

  String of(String languageCode) => languageCode == 'ar' ? ar : en;
}

class CarModel {
  const CarModel({
    required this.id,
    required this.brand,
    required this.model,
    required this.year,
    required this.plate,
    required this.color,
    required this.odometerKm,
  });

  final String id;
  final String brand;
  final String model;
  final int year;
  final String plate;
  final LocalizedText color;
  final int odometerKm;

  String get displayName => '$brand $model $year';

  CarModel copyWith({
    String? brand,
    String? model,
    int? year,
    String? plate,
    LocalizedText? color,
    int? odometerKm,
  }) {
    return CarModel(
      id: id,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      year: year ?? this.year,
      plate: plate ?? this.plate,
      color: color ?? this.color,
      odometerKm: odometerKm ?? this.odometerKm,
    );
  }
}

enum MaintenanceStatus { ok, dueSoon, overdue }

class MaintenanceItem {
  const MaintenanceItem({
    required this.id,
    required this.carId,
    required this.title,
    required this.lastServiceKm,
    required this.lastServiceDate,
    required this.intervalKm,
    required this.intervalMonths,
    this.isEngineOil = false,
  });

  final String id;
  final String carId;
  final LocalizedText title;
  final int lastServiceKm;
  final DateTime lastServiceDate;
  final int intervalKm;
  final int intervalMonths;
  final bool isEngineOil;

  DateTime get dueDate => DateTime(
        lastServiceDate.year,
        lastServiceDate.month + intervalMonths,
        lastServiceDate.day,
      );

  int remainingKm(int currentOdometer) => (lastServiceKm + intervalKm) - currentOdometer;

  int remainingDays(DateTime now) => dueDate.difference(now).inDays;

  double distanceRatio(int currentOdometer) {
    if (intervalKm <= 0) return 0;
    final used = currentOdometer - lastServiceKm;
    return (used / intervalKm).clamp(0.0, 2.0);
  }

  double timeRatio(DateTime now) {
    final totalDays = intervalMonths * 30;
    if (totalDays <= 0) return 0;
    final usedDays = now.difference(lastServiceDate).inDays;
    return (usedDays / totalDays).clamp(0.0, 2.0);
  }

  /// Rule: use whichever comes first (distance or time) and show the closer one.
  bool isDistanceCloser(int currentOdometer, DateTime now) {
    return distanceRatio(currentOdometer) >= timeRatio(now);
  }

  double effectiveRatio(int currentOdometer, DateTime now) {
    final d = distanceRatio(currentOdometer);
    final t = timeRatio(now);
    return d >= t ? d : t;
  }

  /// Green < 80%, Amber 80-100%, Red > 100%.
  MaintenanceStatus status(int currentOdometer, DateTime now) {
    final r = effectiveRatio(currentOdometer, now);
    if (r > 1.0) return MaintenanceStatus.overdue;
    if (r >= 0.8) return MaintenanceStatus.dueSoon;
    return MaintenanceStatus.ok;
  }

  MaintenanceItem copyWith({
    int? lastServiceKm,
    DateTime? lastServiceDate,
    int? intervalKm,
    int? intervalMonths,
  }) {
    return MaintenanceItem(
      id: id,
      carId: carId,
      title: title,
      lastServiceKm: lastServiceKm ?? this.lastServiceKm,
      lastServiceDate: lastServiceDate ?? this.lastServiceDate,
      intervalKm: intervalKm ?? this.intervalKm,
      intervalMonths: intervalMonths ?? this.intervalMonths,
      isEngineOil: isEngineOil,
    );
  }
}

enum ProductCategory { oil, filters, brakes, tires, accessories }

class ProductVariant {
  const ProductVariant({
    required this.id,
    required this.label,
    this.priceDelta = 0,
    required this.stock,
  });

  final String id;
  final LocalizedText label;
  final int priceDelta;
  final int stock;

  bool get isSoldOut => stock <= 0;
}

class ProductSpec {
  const ProductSpec({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final LocalizedText label;
  final LocalizedText value;
}

class ProductModel {
  const ProductModel({
    required this.id,
    required this.name,
    required this.benefit,
    required this.category,
    required this.price,
    this.oldPrice,
    required this.compatibleBrands,
    required this.variants,
    required this.keySpecs,
    required this.fullSpecs,
    required this.icon,
    required this.tintColor,
    required this.initial,
  });

  final String id;
  final LocalizedText name;
  final LocalizedText benefit;
  final ProductCategory category;
  final int price;
  final int? oldPrice;
  final List<String> compatibleBrands;
  final List<ProductVariant> variants;
  final List<ProductSpec> keySpecs;
  final Map<LocalizedText, LocalizedText> fullSpecs;
  final IconData icon;
  final Color tintColor;
  final String initial;

  bool get isSoldOut => variants.every((v) => v.isSoldOut);

  bool fitsCar(CarModel? car) {
    if (car == null) return false;
    return compatibleBrands.contains('ALL') ||
        compatibleBrands.any((b) => b.toLowerCase() == car.brand.toLowerCase());
  }
}

class CartItem {
  const CartItem({
    required this.productId,
    required this.variantId,
    required this.quantity,
    this.orderAnyway = false,
  });

  final String productId;
  final String variantId;
  final int quantity;
  final bool orderAnyway;

  CartItem copyWith({int? quantity}) {
    return CartItem(
      productId: productId,
      variantId: variantId,
      quantity: quantity ?? this.quantity,
      orderAnyway: orderAnyway,
    );
  }
}

enum CouponStatus { available, used, expired }

class CouponModel {
  const CouponModel({
    required this.code,
    required this.title,
    required this.conditions,
    required this.discountPercent,
    required this.minOrder,
    required this.maxDiscount,
    required this.expiryDate,
    required this.status,
  });

  final String code;
  final LocalizedText title;
  final LocalizedText conditions;
  final int discountPercent;
  final int minOrder;
  final int maxDiscount;
  final DateTime expiryDate;
  final CouponStatus status;

  CouponModel copyWith({CouponStatus? status}) {
    return CouponModel(
      code: code,
      title: title,
      conditions: conditions,
      discountPercent: discountPercent,
      minOrder: minOrder,
      maxDiscount: maxDiscount,
      expiryDate: expiryDate,
      status: status ?? this.status,
    );
  }
}

class PointsEntry {
  const PointsEntry({
    required this.id,
    required this.title,
    required this.points,
    required this.date,
    required this.isEarned,
  });

  final String id;
  final LocalizedText title;
  final int points;
  final DateTime date;
  final bool isEarned;
}

enum InvoiceStatus { paid, unpaid, refunded }

enum InvoiceType { service, shop }

class InvoiceLineItem {
  const InvoiceLineItem({
    required this.title,
    required this.qty,
    required this.unitPrice,
  });

  final LocalizedText title;
  final int qty;
  final int unitPrice;

  int get lineTotal => qty * unitPrice;
}

class InvoiceModel {
  const InvoiceModel({
    required this.id,
    required this.number,
    required this.date,
    required this.carLabel,
    required this.type,
    required this.status,
    required this.items,
    required this.subtotal,
    required this.discount,
    required this.pointsDiscount,
    required this.shipping,
    required this.total,
  });

  final String id;
  final String number;
  final DateTime date;
  final String carLabel;
  final InvoiceType type;
  final InvoiceStatus status;
  final List<InvoiceLineItem> items;
  final int subtotal;
  final int discount;
  final int pointsDiscount;
  final int shipping;
  final int total;

  /// Prices include 14% VAT.
  int get vatIncluded => (total - (total / 1.14)).round();
}

enum DocumentType { nationalId, drivingLicense, carLicense, insurance, other }

enum DocumentStatus { valid, expiringSoon, expired }

class DocumentModel {
  const DocumentModel({
    required this.id,
    required this.type,
    required this.number,
    required this.issueDate,
    required this.expiryDate,
    this.carId,
    this.hasPhoto = false,
    this.remind30 = true,
    this.remind14 = true,
    this.remind7 = true,
  });

  final String id;
  final DocumentType type;
  final String number;
  final DateTime issueDate;
  final DateTime expiryDate;
  final String? carId;
  final bool hasPhoto;
  final bool remind30;
  final bool remind14;
  final bool remind7;

  int daysUntilExpiry(DateTime now) => expiryDate.difference(now).inDays;

  DocumentStatus status(DateTime now) {
    final days = daysUntilExpiry(now);
    if (days < 0) return DocumentStatus.expired;
    if (days <= 30) return DocumentStatus.expiringSoon;
    return DocumentStatus.valid;
  }

  bool isInReminderWindow(DateTime now) {
    final days = daysUntilExpiry(now);
    if (days < 0) return true;
    if (remind30 && days <= 30) return true;
    if (remind14 && days <= 14) return true;
    if (remind7 && days <= 7) return true;
    return false;
  }

  DocumentModel copyWith({
    DocumentType? type,
    String? number,
    DateTime? issueDate,
    DateTime? expiryDate,
    String? carId,
    bool? hasPhoto,
    bool? remind30,
    bool? remind14,
    bool? remind7,
  }) {
    return DocumentModel(
      id: id,
      type: type ?? this.type,
      number: number ?? this.number,
      issueDate: issueDate ?? this.issueDate,
      expiryDate: expiryDate ?? this.expiryDate,
      carId: carId ?? this.carId,
      hasPhoto: hasPhoto ?? this.hasPhoto,
      remind30: remind30 ?? this.remind30,
      remind14: remind14 ?? this.remind14,
      remind7: remind7 ?? this.remind7,
    );
  }
}

enum NewsCategory { offers, tips, serviceCenter }

class NewsArticle {
  const NewsArticle({
    required this.id,
    required this.title,
    required this.summary,
    required this.body,
    required this.category,
    required this.date,
    required this.tintColor,
    required this.icon,
    this.isFeatured = false,
    this.isBookmarked = false,
  });

  final String id;
  final LocalizedText title;
  final LocalizedText summary;
  final LocalizedText body;
  final NewsCategory category;
  final DateTime date;
  final Color tintColor;
  final IconData icon;
  final bool isFeatured;
  final bool isBookmarked;

  NewsArticle copyWith({bool? isBookmarked}) {
    return NewsArticle(
      id: id,
      title: title,
      summary: summary,
      body: body,
      category: category,
      date: date,
      tintColor: tintColor,
      icon: icon,
      isFeatured: isFeatured,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }
}

enum NotificationTone { danger, warning, success, neutral }

class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.date,
    required this.targetRoute,
    required this.icon,
    required this.tone,
    this.isRead = false,
  });

  final String id;
  final LocalizedText title;
  final LocalizedText subtitle;
  final DateTime date;
  final String targetRoute;
  final IconData icon;
  final NotificationTone tone;
  final bool isRead;

  NotificationItem copyWith({bool? isRead}) {
    return NotificationItem(
      id: id,
      title: title,
      subtitle: subtitle,
      date: date,
      targetRoute: targetRoute,
      icon: icon,
      tone: tone,
      isRead: isRead ?? this.isRead,
    );
  }
}
