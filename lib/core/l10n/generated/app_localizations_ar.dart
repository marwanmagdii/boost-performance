import 'app_localizations.dart';

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'Boost Performance';

  @override
  String get currency => 'ج.م';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navGarage => 'جراجي';

  @override
  String get navShop => 'المتجر';

  @override
  String get navRewards => 'المكافآت';

  @override
  String get navProfile => 'حسابي';

  @override
  String get commonSave => 'حفظ';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get commonDelete => 'حذف';

  @override
  String get commonEdit => 'تعديل';

  @override
  String get commonUndo => 'تراجع';

  @override
  String get commonDone => 'تم';

  @override
  String get commonNext => 'التالي';

  @override
  String get commonBack => 'رجوع';

  @override
  String get commonClose => 'إغلاق';

  @override
  String get commonApply => 'تطبيق';

  @override
  String get commonCopy => 'نسخ';

  @override
  String get commonCopied => 'تم النسخ';

  @override
  String get commonShare => 'مشاركة';

  @override
  String get commonMore => 'المزيد';

  @override
  String get commonAll => 'الكل';

  @override
  String get commonLoadMore => 'عرض المزيد';

  @override
  String get commonKm => 'كم';

  @override
  String get commonDays => 'يوم';

  @override
  String get commonPts => 'نقطة';

  @override
  String get commonLater => 'لاحقاً';

  @override
  String get commonRequired => 'هذا الحقل مطلوب';

  @override
  String commonStepOf(int current, int total) {
    return 'الخطوة $current من $total';
  }

  @override
  String commonDeletedUndo(String item) {
    return 'تم حذف $item';
  }

  @override
  String commonPriceEgp(String amount) {
    return '$amount ج.م';
  }

  @override
  String commonKmValue(String value) {
    return '$value كم';
  }

  @override
  String homeGreeting(String name) {
    return 'أهلاً يا $name';
  }

  @override
  String get homeActiveCar => 'العربية الحالية';

  @override
  String get homeNoCarTitle => 'مفيش عربيات في جراجك لسه';

  @override
  String get homeNoCarAction => 'أضف عربية';

  @override
  String get homeAlertsTitle => 'تنبيهات مهمة';

  @override
  String get homeNextServiceTitle => 'الصيانة الجاية';

  @override
  String get homeQuickActions => 'اختصارات سريعة';

  @override
  String get homeOffersAndNews => 'عروض وأخبار';

  @override
  String get homeSeeAll => 'عرض الكل';

  @override
  String get homeAllGood => 'كل صياناتك في معادها تمام';

  @override
  String get homeCompleteProfile => 'كمّل بيانات حسابك';

  @override
  String homeMissingDocPhoto(int count) {
    return '$count مستند ناقصه صورة';
  }

  @override
  String get homeUnfinishedCheckout => 'عندك طلب لسه ما اكتملش';

  @override
  String get homeResumeCheckout => 'كمّل الطلب';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get notificationsEmptyTitle => 'مفيش إشعارات جديدة دلوقتي';

  @override
  String get notificationsEmptyAction => 'العودة للرئيسية';

  @override
  String get notificationsMarkAllRead => 'تحديد الكل كمقروء';

  @override
  String get notificationsClear => 'مسح';

  @override
  String get garageTitle => 'جراجي';

  @override
  String get garageAddCar => 'إضافة';

  @override
  String get garageMaxCarsReached => 'الحد الأقصى 5 عربيات في الجراج';

  @override
  String get garageEmptyTitle => 'أضف أول عربية ليك عشان نتابع صيانتها';

  @override
  String get garageEmptyAction => 'أضف عربية';

  @override
  String get garageOdometer => 'عداد الكيلومترات';

  @override
  String get garageUpdateOdometer => 'تحديث عداد الكيلومترات';

  @override
  String get garageBookService => 'احجز خدمة';

  @override
  String get garageAddPastService => 'تسجيل صيانة سابقة';

  @override
  String get garageAddMaintenanceItem => 'إضافة بند صيانة';

  @override
  String get garageMaintenanceTitle => 'جدول الصيانة';

  @override
  String get garageStatusOk => 'سليمة';

  @override
  String get garageStatusDueSoon => 'قربت';

  @override
  String get garageStatusOverdue => 'متأخرة';

  @override
  String garageKmLeft(String km) {
    return 'باقي $km كم';
  }

  @override
  String garageKmOver(String km) {
    return 'متأخرة $km كم';
  }

  @override
  String garageDaysLeft(int days) {
    return 'باقي $days يوم';
  }

  @override
  String garageDaysOver(int days) {
    return 'متأخرة $days يوم';
  }

  @override
  String garageDueDate(String date) {
    return 'الموعد $date';
  }

  @override
  String get garageLastService => 'آخر صيانة';

  @override
  String get garageInterval => 'دورية الصيانة';

  @override
  String garageIntervalSpec(String km, int months) {
    return 'كل $km كم أو $months شهور';
  }

  @override
  String get garageMarkAsDone => 'تم التنفيذ';

  @override
  String garageMarkedDoneToast(String item) {
    return 'تم تحديث $item بنجاح';
  }

  @override
  String get garageOilPunchUnlocked => 'مبروك! غيار الزيت المجاني اتفتح في المكافآت!';

  @override
  String garageOdometerCurrent(String km) {
    return 'القراءة الحالية: $km كم';
  }

  @override
  String get garageOdometerHint => 'اكتب قراءة العداد الجديدة (كم)';

  @override
  String garageOdometerLowerError(String km) {
    return 'مينفعش القراءة الجديدة تكون أقل من $km كم';
  }

  @override
  String get garageOdometerInvalidError => 'اكتب رقم عداد صحيح';

  @override
  String get garageCorrectMistake => 'تصحيح خطأ في القراءة';

  @override
  String get garageConfirmCorrection => 'تأكيد القراءة الأقل';

  @override
  String get garageConfirmCorrectionDesc => 'ده هيستبدل قراءة عداد الكيلومترات الحالية بقيمة أقل.';

  @override
  String get garageCarBrand => 'الماركة';

  @override
  String get garageCarModel => 'الموديل';

  @override
  String get garageCarYear => 'سنة الصنع';

  @override
  String get garageCarPlate => 'رقم اللوحة';

  @override
  String get garageCarColor => 'اللون';

  @override
  String get garageCarOdometer => 'عداد الكيلومترات الحالي (كم)';

  @override
  String get garageAddCarTitle => 'أضف عربية';

  @override
  String get garageEditCarTitle => 'تعديل بيانات العربية';

  @override
  String get garageDeleteCar => 'حذف العربية';

  @override
  String get garagePastServiceTitle => 'تسجيل صيانة سابقة';

  @override
  String get garagePastServiceType => 'نوع الصيانة';

  @override
  String get garagePastServiceDate => 'تاريخ الصيانة';

  @override
  String get garagePastServiceKm => 'العداد وقت الصيانة (كم)';

  @override
  String get garagePastServiceCost => 'التكلفة (ج.م)';

  @override
  String get garagePastServiceSaved => 'تم تسجيل الصيانة وإعادة ضبط العداد';

  @override
  String get garageCustomItemTitle => 'إضافة بند صيانة';

  @override
  String get garageCustomItemName => 'اسم البند';

  @override
  String get garageCustomItemIntervalKm => 'كل كام كم';

  @override
  String get garageCustomItemIntervalMonths => 'كل كام شهر';

  @override
  String get garageContactTitle => 'Boost Performance (@boost_performance11)';

  @override
  String get garageContactAddress => '17 شارع المقريزي، موازي للخليفة المأمون، مصر الجديدة';

  @override
  String get garageContactHours => 'يومياً 11:00 ص – 10:00 م • 01101179922 / 01101189922';

  @override
  String get garageContactWhatsapp => 'واتساب';

  @override
  String get garageContactCall => 'اتصال';

  @override
  String get garageContactWhatsappToast => 'جاري فتح محادثة واتساب مع Boost Performance (01101179922)...';

  @override
  String get garageContactCallToast => 'جاري الاتصال بـ 01101179922 / 01101189922...';

  @override
  String get bookTitle => 'احجز خدمة';

  @override
  String get bookStepServices => 'اختر الخدمات';

  @override
  String get bookStepDateTime => 'اليوم والمعاد';

  @override
  String get bookStepBranch => 'اختر الفرع';

  @override
  String get bookSelectAtLeastOne => 'اختر خدمة واحدة على الأقل للمتابعة';

  @override
  String bookForCar(String car) {
    return 'لعربيتك $car';
  }

  @override
  String get bookConfirm => 'تأكيد الحجز';

  @override
  String get bookConfirmedTitle => 'تم تأكيد الحجز!';

  @override
  String bookConfirmedSubtitle(String car, String branch) {
    return 'مستنيين عربيتك $car في فرع $branch.';
  }

  @override
  String get bookAddToReminders => 'أضف للتنبيهات';

  @override
  String get bookAddedToReminders => 'تمت الإضافة للتنبيهات';

  @override
  String get bookBackToGarage => 'العودة لجراجي';

  @override
  String get bookCancelBooking => 'إلغاء الحجز';

  @override
  String get bookCancelledToast => 'تم إلغاء الحجز';

  @override
  String get shopTitle => 'المتجر';

  @override
  String get shopHeadline => 'قطع غيار وزيوت أصلية لطرق مصر — مضمونة لعربيتك.';

  @override
  String get shopSearchHint => 'ابحث عن زيوت، فلاتر، تيل فرامل...';

  @override
  String get shopCatAll => 'الكل';

  @override
  String get shopCatOil => 'حماية ورابينج';

  @override
  String get shopCatFilters => 'إضاءة وليدات';

  @override
  String get shopCatBrakes => 'كاليبرات 3M';

  @override
  String get shopCatTires => 'شاشات وكاربلاي';

  @override
  String get shopCatAccessories => 'بودي كيت وبطاريات';

  @override
  String get shopFitsMyCar => 'مناسب لعربيتي';

  @override
  String get shopSoldOut => 'نفدت الكمية';

  @override
  String shopSaveAmount(String amount) {
    return 'وفر $amount ج.م';
  }

  @override
  String get shopVatIncluded => 'شامل الضريبة';

  @override
  String get shopKeySpecs => 'أهم المواصفات';

  @override
  String get shopFullSpecs => 'المواصفات الكاملة';

  @override
  String get shopSelectVariant => 'اختر النوع';

  @override
  String get shopAddToCart => 'أضف للسلة';

  @override
  String get shopNotifyMe => 'نبّهني لما يرجع';

  @override
  String get shopNotified => 'هنبعتلك تنبيه أول ما يتوفر';

  @override
  String get shopOrderAnyway => 'اطلبه دلوقتي ويتشحن لاحقاً';

  @override
  String get shopSimilarProducts => 'منتجات مشابهة';

  @override
  String get shopAddedToCartTitle => 'اتضاف للسلة';

  @override
  String get shopKeepShopping => 'كمّل تسوق';

  @override
  String get shopGoToCheckout => 'إتمام الطلب';

  @override
  String get shopViewCart => 'عرض السلة';

  @override
  String get shopEmptySearch => 'مفيش منتجات مطابقة لبحثك';

  @override
  String get shopClearFilters => 'مسح الفلاتر';

  @override
  String shopGalleryCounter(int current, int total) {
    return '$current من $total';
  }

  @override
  String shopQtyLimitMessage(int max) {
    return 'الحد الأقصى $max للطلب الواحد';
  }

  @override
  String get cartTitle => 'السلة';

  @override
  String get cartEmptyTitle => 'سلتك فاضية دلوقتي';

  @override
  String get cartEmptyAction => 'تصفح المتجر';

  @override
  String cartFreeShippingProgress(String amount) {
    return 'باقي $amount ج.م على الشحن المجاني';
  }

  @override
  String get cartFreeShippingUnlocked => 'كسبت شحن مجاني!';

  @override
  String get cartSuggestedAddon => 'إضافة سريعة';

  @override
  String get cartPromoHint => 'اكتب كود الخصم';

  @override
  String cartCouponApplied(String code) {
    return 'تم تطبيق كود $code';
  }

  @override
  String get cartUsePoints => 'استخدم نقاط Boost Performance';

  @override
  String cartPointsDiscount(int pts, String amount) {
    return '$pts نقطة (-$amount ج.م)';
  }

  @override
  String get cartSubtotal => 'المجموع الفرعي';

  @override
  String get cartDiscount => 'خصم الكوبون';

  @override
  String get cartPointsUsed => 'خصم النقاط';

  @override
  String get cartShipping => 'الشحن';

  @override
  String get cartShippingFree => 'مجاني';

  @override
  String cartVatIncludedNote(String amount) {
    return 'شامل 14% ضريبة القيمة المضافة ($amount ج.م)';
  }

  @override
  String get cartTotal => 'الإجمالي';

  @override
  String get cartCheckout => 'إتمام الطلب';

  @override
  String get checkoutTitle => 'إتمام الطلب';

  @override
  String get checkoutStepContact => 'التواصل';

  @override
  String get checkoutStepDelivery => 'التوصيل';

  @override
  String get checkoutStepPayment => 'الدفع';

  @override
  String get checkoutName => 'الاسم بالكامل';

  @override
  String get checkoutPhone => 'رقم الموبايل';

  @override
  String get checkoutPhoneInvalid => 'اكتب رقم موبايل مصري صحيح';

  @override
  String get checkoutCity => 'المحافظة / المنطقة';

  @override
  String get checkoutAddress => 'الشارع والعمارة';

  @override
  String get checkoutBillingSame => 'عنوان الفاتورة نفس عنوان التوصيل';

  @override
  String get checkoutBillingAddress => 'عنوان الفاتورة';

  @override
  String get checkoutPayCod => 'الدفع عند الاستلام';

  @override
  String get checkoutPayCodSub => 'ادفع كاش لما الطلب يوصلك';

  @override
  String get checkoutPayCard => 'بطاقة بنكية';

  @override
  String get checkoutPayCardSub => 'فيزا أو ماستركارد (نموذج تجريبي)';

  @override
  String get checkoutPayWallet => 'محفظة إلكترونية';

  @override
  String get checkoutPayWalletSub => 'فودافون كاش / إنستاباي (تجريبي)';

  @override
  String get checkoutCardNumber => 'رقم البطاقة (تجريبي)';

  @override
  String get checkoutCardExpiry => 'MM/YY';

  @override
  String get checkoutCardCvv => 'CVV';

  @override
  String get checkoutWalletNumber => 'رقم المحفظة';

  @override
  String checkoutPayButton(String amount) {
    return 'ادفع $amount ج.م';
  }

  @override
  String get checkoutSuccessTitle => 'تم تأكيد طلبك!';

  @override
  String checkoutSuccessSubtitle(String number, int pts) {
    return 'تم إصدار فاتورة #$number وكسبت +$pts نقطة!';
  }

  @override
  String get checkoutViewInvoice => 'عرض الفاتورة';

  @override
  String get checkoutBackHome => 'العودة للرئيسية';

  @override
  String get rewardsTitle => 'المكافآت';

  @override
  String get rewardsPointsBalance => 'رصيد النقاط';

  @override
  String rewardsCashValue(String amount) {
    return 'بقيمة $amount ج.م';
  }

  @override
  String get rewardsRateNote => '100 نقطة = 10 ج.م • بتتخصم تلقائياً في المتجر والدفع';

  @override
  String get rewardsPunchTitle => '5 غيارات زيت والسادس مجاناً';

  @override
  String rewardsPunchProgress(int done) {
    return 'خلصت $done من 5';
  }

  @override
  String get rewardsPunchFree => 'مجاني';

  @override
  String get rewardsTabCoupons => 'الكوبونات';

  @override
  String get rewardsTabRefer => 'ادعُ صاحبك';

  @override
  String get rewardsTabHistory => 'السجل';

  @override
  String get rewardsCouponsAvailable => 'متاحة';

  @override
  String get rewardsCouponsUsed => 'مستخدمة';

  @override
  String get rewardsCouponsExpired => 'منتهية';

  @override
  String get rewardsCouponActive => 'مفعّل في السلة';

  @override
  String rewardsCouponSaved(String code) {
    return 'تم تفعيل كوبون $code في السلة';
  }

  @override
  String get rewardsCouponEmpty => 'مفيش كوبونات في القسم ده';

  @override
  String get rewardsCouponErrNotFound => 'الكود مش موجود. اتأكد من الحروف وجرب تاني.';

  @override
  String get rewardsCouponErrExpired => 'الكوبون ده انتهت صلاحيته.';

  @override
  String get rewardsCouponErrUsed => 'استخدمت الكوبون ده قبل كده.';

  @override
  String rewardsCouponErrMin(String amount) {
    return 'زوّد $amount ج.م عشان توصل للحد الأدنى للكوبون.';
  }

  @override
  String get rewardsReferTitle => 'ادعُ أصحابك واكسب +250 نقطة لكل واحد';

  @override
  String get rewardsReferCodeLabel => 'كود الدعوة الخاص بيك';

  @override
  String rewardsReferJoined(int count) {
    return '$count أصدقاء انضموا';
  }

  @override
  String get rewardsReferStep1 => 'ابعت الكود لصاحبك اللي عنده عربية';

  @override
  String get rewardsReferStep2 => 'صاحبك يزور مركز Boost Performance أو يطلب من المتجر';

  @override
  String get rewardsReferStep3 => 'إنتو الاتنين تكسبوا +250 نقطة فوراً';

  @override
  String get rewardsReferShareToast => 'تم نسخ رابط الدعوة للمشاركة!';

  @override
  String get rewardsHistoryEmpty => 'مفيش حركات نقاط لسه';

  @override
  String get invoicesTitle => 'الفواتير';

  @override
  String get invoicesSearchHint => 'ابحث برقم الفاتورة...';

  @override
  String get invoicesStatusPaid => 'مدفوعة';

  @override
  String get invoicesStatusUnpaid => 'غير مدفوعة';

  @override
  String get invoicesStatusRefunded => 'مستردة';

  @override
  String get invoicesTypeService => 'صيانة';

  @override
  String get invoicesTypeShop => 'المتجر';

  @override
  String get invoicesEmptyTitle => 'مفيش فواتير مطابقة';

  @override
  String get invoicesEmptyAction => 'مسح البحث';

  @override
  String get invoicesDetailTitle => 'تفاصيل الفاتورة';

  @override
  String get invoicesNumber => 'رقم الفاتورة';

  @override
  String get invoicesDate => 'التاريخ';

  @override
  String get invoicesCar => 'العربية';

  @override
  String get invoicesItems => 'البنود';

  @override
  String get invoicesVatLine => 'ضريبة القيمة المضافة (14% شاملة)';

  @override
  String get invoicesDownloadPdf => 'تحميل PDF';

  @override
  String get invoicesPdfToast => 'تم حفظ الفاتورة بصيغة PDF (تجريبي)';

  @override
  String get invoicesShareToast => 'ملخص الفاتورة جاهز للمشاركة (تجريبي)';

  @override
  String get documentsTitle => 'المستندات';

  @override
  String get documentsAdd => 'أضف مستند';

  @override
  String get documentsEdit => 'تعديل المستند';

  @override
  String get documentsEmptyTitle => 'احفظ ورق عربيتك عشان متنساش التجديد أبداً';

  @override
  String get documentsEmptyAction => 'أضف مستند';

  @override
  String get documentsTypeNationalId => 'البطاقة الشخصية';

  @override
  String get documentsTypeDrivingLicense => 'رخصة القيادة';

  @override
  String get documentsTypeCarLicense => 'رخصة العربية';

  @override
  String get documentsTypeInsurance => 'وثيقة التأمين';

  @override
  String get documentsTypeOther => 'أخرى';

  @override
  String get documentsStatusValid => 'ساري';

  @override
  String get documentsStatusExpiringSoon => 'قرب ينتهي';

  @override
  String get documentsStatusExpired => 'منتهي';

  @override
  String get documentsNumber => 'رقم المستند';

  @override
  String get documentsIssueDate => 'تاريخ الإصدار';

  @override
  String get documentsExpiryDate => 'تاريخ الانتهاء';

  @override
  String get documentsLinkedCar => 'العربية المرتبطة';

  @override
  String get documentsPhoto => 'صورة المستند (اختياري)';

  @override
  String get documentsPhotoAttach => 'إرفاق صورة تجريبية';

  @override
  String get documentsPhotoAttached => 'تم إرفاق الصورة';

  @override
  String get documentsReminders => 'نبّهني قبل الانتهاء';

  @override
  String documentsRemindDays(int days) {
    return 'قبلها بـ $days يوم';
  }

  @override
  String get documentsPrivacyNote => 'بيانات تجريبية على جهازك فقط. بتتصفّر مع إعادة تشغيل التطبيق.';

  @override
  String get documentsExpiryBeforeIssue => 'تاريخ الانتهاء لازم يكون بعد تاريخ الإصدار';

  @override
  String get newsTitle => 'الأخبار';

  @override
  String get newsCatAll => 'الكل';

  @override
  String get newsCatOffers => 'عروض';

  @override
  String get newsCatTips => 'نصائح';

  @override
  String get newsCatServiceCenter => 'مركز الخدمة';

  @override
  String get newsFeatured => 'مميز';

  @override
  String get newsBookmarked => 'تم الحفظ في المفضلة';

  @override
  String get newsRemovedBookmark => 'تم الإزالة من المفضلة';

  @override
  String get newsEmptyTitle => 'مفيش مقالات في القسم ده';

  @override
  String get profileTitle => 'حسابي';

  @override
  String get profileLanguage => 'اللغة';

  @override
  String get profileArabic => 'العربية';

  @override
  String get profileEnglish => 'English';

  @override
  String get profileNotifications => 'الإشعارات';

  @override
  String get profileNotifMaintenance => 'تنبيهات الصيانة';

  @override
  String get profileNotifDocuments => 'تنبيهات انتهاء المستندات';

  @override
  String get profileNotifOffers => 'العروض والأخبار';

  @override
  String get profileQuickLinks => 'السجلات والمعلومات';

  @override
  String get profileAbout => 'عن Boost Performance';

  @override
  String get profileAboutDesc => 'Boost Performance (@boost_performance11) — مركز حماية وتعديل السيارات في مصر: كاليبرات 3M العاكسة، أفلام حماية XPEL، رابينج، إضاءة محيطية GPNE، شاشات XMAX، بودي كيت، ليدات 130W وبطاريات. للحجز: 01101179922 / 01101189922.';
}
