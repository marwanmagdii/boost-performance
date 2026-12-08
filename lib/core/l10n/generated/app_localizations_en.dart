import 'app_localizations.dart';

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Boost Performance';

  @override
  String get currency => 'EGP';

  @override
  String get navHome => 'Home';

  @override
  String get navGarage => 'Garage';

  @override
  String get navShop => 'Shop';

  @override
  String get navRewards => 'Rewards';

  @override
  String get navProfile => 'Profile';

  @override
  String get commonSave => 'Save';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonUndo => 'Undo';

  @override
  String get commonDone => 'Done';

  @override
  String get commonNext => 'Next';

  @override
  String get commonBack => 'Back';

  @override
  String get commonClose => 'Close';

  @override
  String get commonApply => 'Apply';

  @override
  String get commonCopy => 'Copy';

  @override
  String get commonCopied => 'Copied';

  @override
  String get commonShare => 'Share';

  @override
  String get commonMore => 'More';

  @override
  String get commonAll => 'All';

  @override
  String get commonLoadMore => 'Load more';

  @override
  String get commonKm => 'km';

  @override
  String get commonDays => 'days';

  @override
  String get commonPts => 'pts';

  @override
  String get commonLater => 'Later';

  @override
  String get commonRequired => 'This field is required';

  @override
  String commonStepOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String commonDeletedUndo(String item) {
    return '$item removed';
  }

  @override
  String commonPriceEgp(String amount) {
    return '$amount EGP';
  }

  @override
  String commonKmValue(String value) {
    return '$value km';
  }

  @override
  String homeGreeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get homeActiveCar => 'Active car';

  @override
  String get homeNoCarTitle => 'No cars in your garage yet';

  @override
  String get homeNoCarAction => 'Add car';

  @override
  String get homeAlertsTitle => 'Needs attention';

  @override
  String get homeNextServiceTitle => 'Next service due';

  @override
  String get homeQuickActions => 'Quick actions';

  @override
  String get homeOffersAndNews => 'Offers & News';

  @override
  String get homeSeeAll => 'See all';

  @override
  String get homeAllGood => 'All maintenance is up to date';

  @override
  String get homeCompleteProfile => 'Complete your profile';

  @override
  String homeMissingDocPhoto(int count) {
    return '$count document missing a photo';
  }

  @override
  String get homeUnfinishedCheckout => 'You have items waiting in checkout';

  @override
  String get homeResumeCheckout => 'Resume';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsEmptyTitle => 'You\'re all caught up';

  @override
  String get notificationsEmptyAction => 'Back to Home';

  @override
  String get notificationsMarkAllRead => 'Mark all read';

  @override
  String get notificationsClear => 'Clear';

  @override
  String get garageTitle => 'Garage';

  @override
  String get garageAddCar => 'Add';

  @override
  String get garageMaxCarsReached => 'Maximum of 5 cars reached';

  @override
  String get garageEmptyTitle => 'Add your first car to track maintenance';

  @override
  String get garageEmptyAction => 'Add car';

  @override
  String get garageOdometer => 'Odometer';

  @override
  String get garageUpdateOdometer => 'Update odometer';

  @override
  String get garageBookService => 'Book service';

  @override
  String get garageAddPastService => 'Add past service';

  @override
  String get garageAddMaintenanceItem => 'Add custom item';

  @override
  String get garageMaintenanceTitle => 'Maintenance schedule';

  @override
  String get garageStatusOk => 'OK';

  @override
  String get garageStatusDueSoon => 'Due soon';

  @override
  String get garageStatusOverdue => 'Overdue';

  @override
  String garageKmLeft(String km) {
    return '$km km left';
  }

  @override
  String garageKmOver(String km) {
    return '$km km over';
  }

  @override
  String garageDaysLeft(int days) {
    return '$days days left';
  }

  @override
  String garageDaysOver(int days) {
    return '$days days over';
  }

  @override
  String garageDueDate(String date) {
    return 'Due $date';
  }

  @override
  String get garageLastService => 'Last service';

  @override
  String get garageInterval => 'Interval';

  @override
  String garageIntervalSpec(String km, int months) {
    return 'Every $km km or $months months';
  }

  @override
  String get garageMarkAsDone => 'Mark as done';

  @override
  String garageMarkedDoneToast(String item) {
    return '$item marked as done';
  }

  @override
  String get garageOilPunchUnlocked => 'Free oil change unlocked in Rewards!';

  @override
  String garageOdometerCurrent(String km) {
    return 'Current reading: $km km';
  }

  @override
  String get garageOdometerHint => 'Enter new reading (km)';

  @override
  String garageOdometerLowerError(String km) {
    return 'New reading cannot be lower than $km km';
  }

  @override
  String get garageOdometerInvalidError => 'Enter a valid odometer number';

  @override
  String get garageCorrectMistake => 'Correct a mistake';

  @override
  String get garageConfirmCorrection => 'Confirm lower reading';

  @override
  String get garageConfirmCorrectionDesc => 'This will replace the current odometer reading with a lower value.';

  @override
  String get garageCarBrand => 'Brand';

  @override
  String get garageCarModel => 'Model';

  @override
  String get garageCarYear => 'Year';

  @override
  String get garageCarPlate => 'Plate number';

  @override
  String get garageCarColor => 'Color';

  @override
  String get garageCarOdometer => 'Current odometer (km)';

  @override
  String get garageAddCarTitle => 'Add car';

  @override
  String get garageEditCarTitle => 'Edit car';

  @override
  String get garageDeleteCar => 'Remove car';

  @override
  String get garagePastServiceTitle => 'Add past service';

  @override
  String get garagePastServiceType => 'Service type';

  @override
  String get garagePastServiceDate => 'Service date';

  @override
  String get garagePastServiceKm => 'Odometer at service (km)';

  @override
  String get garagePastServiceCost => 'Cost (EGP)';

  @override
  String get garagePastServiceSaved => 'Service recorded and schedule reset';

  @override
  String get garageCustomItemTitle => 'Add maintenance item';

  @override
  String get garageCustomItemName => 'Item name';

  @override
  String get garageCustomItemIntervalKm => 'Interval (km)';

  @override
  String get garageCustomItemIntervalMonths => 'Interval (months)';

  @override
  String get garageContactTitle => 'Boost Performance (@boost_performance11)';

  @override
  String get garageContactAddress => '17 Al-Maqrizi St., parallel to Khalifa Al-Maamoun, Heliopolis';

  @override
  String get garageContactHours => 'Daily 11:00 AM – 10:00 PM • 01101179922 / 01101189922';

  @override
  String get garageContactWhatsapp => 'WhatsApp';

  @override
  String get garageContactCall => 'Call';

  @override
  String get garageContactWhatsappToast => 'Opening WhatsApp chat with Boost Performance (01101179922)...';

  @override
  String get garageContactCallToast => 'Calling Boost Performance 01101179922 / 01101189922...';

  @override
  String get bookTitle => 'Book service';

  @override
  String get bookStepServices => 'Choose services';

  @override
  String get bookStepDateTime => 'Date & time';

  @override
  String get bookStepBranch => 'Select branch';

  @override
  String get bookSelectAtLeastOne => 'Select at least one service to continue';

  @override
  String bookForCar(String car) {
    return 'For $car';
  }

  @override
  String get bookConfirm => 'Confirm booking';

  @override
  String get bookConfirmedTitle => 'Booking confirmed!';

  @override
  String bookConfirmedSubtitle(String car, String branch) {
    return 'We\'ll be ready for your $car at $branch.';
  }

  @override
  String get bookAddToReminders => 'Add to reminders';

  @override
  String get bookAddedToReminders => 'Added to your reminders';

  @override
  String get bookBackToGarage => 'Back to Garage';

  @override
  String get bookCancelBooking => 'Cancel booking';

  @override
  String get bookCancelledToast => 'Booking cancelled';

  @override
  String get shopTitle => 'Shop';

  @override
  String get shopHeadline => 'Genuine parts & oils for Egyptian roads — guaranteed fit for your car.';

  @override
  String get shopSearchHint => 'Search oils, filters, brakes...';

  @override
  String get shopCatAll => 'All';

  @override
  String get shopCatOil => 'PPF & Wrap';

  @override
  String get shopCatFilters => 'Ambient & LED';

  @override
  String get shopCatBrakes => '3M Calipers';

  @override
  String get shopCatTires => 'Screens & CarPlay';

  @override
  String get shopCatAccessories => 'Body Kits & Power';

  @override
  String get shopFitsMyCar => 'Fits my car';

  @override
  String get shopSoldOut => 'Sold out';

  @override
  String shopSaveAmount(String amount) {
    return 'Save $amount EGP';
  }

  @override
  String get shopVatIncluded => 'VAT included';

  @override
  String get shopKeySpecs => 'Key specs';

  @override
  String get shopFullSpecs => 'Full specifications';

  @override
  String get shopSelectVariant => 'Select option';

  @override
  String get shopAddToCart => 'Add to cart';

  @override
  String get shopNotifyMe => 'Notify me when back';

  @override
  String get shopNotified => 'We\'ll notify you when it\'s back';

  @override
  String get shopOrderAnyway => 'Order anyway, ships later';

  @override
  String get shopSimilarProducts => 'Similar products';

  @override
  String get shopAddedToCartTitle => 'Added to cart';

  @override
  String get shopKeepShopping => 'Keep shopping';

  @override
  String get shopGoToCheckout => 'Checkout';

  @override
  String get shopViewCart => 'View cart';

  @override
  String get shopEmptySearch => 'No products match your search';

  @override
  String get shopClearFilters => 'Clear filters';

  @override
  String shopGalleryCounter(int current, int total) {
    return '$current of $total';
  }

  @override
  String shopQtyLimitMessage(int max) {
    return 'Maximum $max per order';
  }

  @override
  String get cartTitle => 'Cart';

  @override
  String get cartEmptyTitle => 'Your cart is empty';

  @override
  String get cartEmptyAction => 'Browse shop';

  @override
  String cartFreeShippingProgress(String amount) {
    return 'You\'re $amount EGP away from free shipping';
  }

  @override
  String get cartFreeShippingUnlocked => 'You unlocked free shipping!';

  @override
  String get cartSuggestedAddon => 'Quick add-on';

  @override
  String get cartPromoHint => 'Enter coupon code';

  @override
  String cartCouponApplied(String code) {
    return 'Coupon $code applied';
  }

  @override
  String get cartUsePoints => 'Use Boost Performance points';

  @override
  String cartPointsDiscount(int pts, String amount) {
    return '$pts pts (-$amount EGP)';
  }

  @override
  String get cartSubtotal => 'Subtotal';

  @override
  String get cartDiscount => 'Coupon discount';

  @override
  String get cartPointsUsed => 'Points redeemed';

  @override
  String get cartShipping => 'Shipping';

  @override
  String get cartShippingFree => 'Free';

  @override
  String cartVatIncludedNote(String amount) {
    return 'Includes 14% VAT ($amount EGP)';
  }

  @override
  String get cartTotal => 'Total';

  @override
  String get cartCheckout => 'Proceed to checkout';

  @override
  String get checkoutTitle => 'Checkout';

  @override
  String get checkoutStepContact => 'Contact';

  @override
  String get checkoutStepDelivery => 'Delivery';

  @override
  String get checkoutStepPayment => 'Payment';

  @override
  String get checkoutName => 'Full name';

  @override
  String get checkoutPhone => 'Mobile number';

  @override
  String get checkoutPhoneInvalid => 'Enter a valid Egyptian mobile number';

  @override
  String get checkoutCity => 'Governorate / Area';

  @override
  String get checkoutAddress => 'Street & building';

  @override
  String get checkoutBillingSame => 'Billing address same as delivery';

  @override
  String get checkoutBillingAddress => 'Billing address';

  @override
  String get checkoutPayCod => 'Cash on delivery';

  @override
  String get checkoutPayCodSub => 'Pay cash when your order arrives';

  @override
  String get checkoutPayCard => 'Credit / Debit card';

  @override
  String get checkoutPayCardSub => 'Visa or Mastercard (demo form)';

  @override
  String get checkoutPayWallet => 'Mobile wallet';

  @override
  String get checkoutPayWalletSub => 'Vodafone Cash / InstaPay (demo)';

  @override
  String get checkoutCardNumber => 'Card number (demo)';

  @override
  String get checkoutCardExpiry => 'MM/YY';

  @override
  String get checkoutCardCvv => 'CVV';

  @override
  String get checkoutWalletNumber => 'Wallet phone number';

  @override
  String checkoutPayButton(String amount) {
    return 'Pay $amount EGP';
  }

  @override
  String get checkoutSuccessTitle => 'Order confirmed!';

  @override
  String checkoutSuccessSubtitle(String number, int pts) {
    return 'Invoice #$number created. You earned +$pts pts!';
  }

  @override
  String get checkoutViewInvoice => 'View invoice';

  @override
  String get checkoutBackHome => 'Back to Home';

  @override
  String get rewardsTitle => 'Rewards';

  @override
  String get rewardsPointsBalance => 'Points balance';

  @override
  String rewardsCashValue(String amount) {
    return 'Worth $amount EGP';
  }

  @override
  String get rewardsRateNote => '100 pts = 10 EGP • Auto-applied at checkout and shop';

  @override
  String get rewardsPunchTitle => '5 oil changes, 1 free';

  @override
  String rewardsPunchProgress(int done) {
    return '$done of 5 completed';
  }

  @override
  String get rewardsPunchFree => 'FREE';

  @override
  String get rewardsTabCoupons => 'Coupons';

  @override
  String get rewardsTabRefer => 'Refer';

  @override
  String get rewardsTabHistory => 'History';

  @override
  String get rewardsCouponsAvailable => 'Available';

  @override
  String get rewardsCouponsUsed => 'Used';

  @override
  String get rewardsCouponsExpired => 'Expired';

  @override
  String get rewardsCouponActive => 'Active in cart';

  @override
  String rewardsCouponSaved(String code) {
    return 'Coupon $code applied to your cart';
  }

  @override
  String get rewardsCouponEmpty => 'No coupons in this tab';

  @override
  String get rewardsCouponErrNotFound => 'Code not found. Check spelling and try again.';

  @override
  String get rewardsCouponErrExpired => 'This coupon has expired.';

  @override
  String get rewardsCouponErrUsed => 'You already used this coupon.';

  @override
  String rewardsCouponErrMin(String amount) {
    return 'Add $amount EGP more to reach the minimum order.';
  }

  @override
  String get rewardsReferTitle => 'Invite friends, earn +250 pts each';

  @override
  String get rewardsReferCodeLabel => 'Your referral code';

  @override
  String rewardsReferJoined(int count) {
    return '$count friends joined';
  }

  @override
  String get rewardsReferStep1 => 'Share your code with a car-owner friend';

  @override
  String get rewardsReferStep2 => 'Friend visits Boost Performance or orders from the shop';

  @override
  String get rewardsReferStep3 => 'Both of you get +250 pts instantly';

  @override
  String get rewardsReferShareToast => 'Referral link copied to share!';

  @override
  String get rewardsHistoryEmpty => 'No points activity yet';

  @override
  String get invoicesTitle => 'Invoices';

  @override
  String get invoicesSearchHint => 'Search by invoice number...';

  @override
  String get invoicesStatusPaid => 'Paid';

  @override
  String get invoicesStatusUnpaid => 'Unpaid';

  @override
  String get invoicesStatusRefunded => 'Refunded';

  @override
  String get invoicesTypeService => 'Service';

  @override
  String get invoicesTypeShop => 'Shop';

  @override
  String get invoicesEmptyTitle => 'No invoices found';

  @override
  String get invoicesEmptyAction => 'Clear search';

  @override
  String get invoicesDetailTitle => 'Invoice details';

  @override
  String get invoicesNumber => 'Invoice #';

  @override
  String get invoicesDate => 'Date';

  @override
  String get invoicesCar => 'Vehicle';

  @override
  String get invoicesItems => 'Items';

  @override
  String get invoicesVatLine => 'VAT (14% included)';

  @override
  String get invoicesDownloadPdf => 'Download PDF';

  @override
  String get invoicesPdfToast => 'PDF invoice saved (demo)';

  @override
  String get invoicesShareToast => 'Invoice summary ready to share (demo)';

  @override
  String get documentsTitle => 'Documents';

  @override
  String get documentsAdd => 'Add document';

  @override
  String get documentsEdit => 'Edit document';

  @override
  String get documentsEmptyTitle => 'Keep your car papers safe & never miss a renewal';

  @override
  String get documentsEmptyAction => 'Add document';

  @override
  String get documentsTypeNationalId => 'National ID';

  @override
  String get documentsTypeDrivingLicense => 'Driving License';

  @override
  String get documentsTypeCarLicense => 'Car License';

  @override
  String get documentsTypeInsurance => 'Insurance';

  @override
  String get documentsTypeOther => 'Other';

  @override
  String get documentsStatusValid => 'Valid';

  @override
  String get documentsStatusExpiringSoon => 'Expiring soon';

  @override
  String get documentsStatusExpired => 'Expired';

  @override
  String get documentsNumber => 'Document number';

  @override
  String get documentsIssueDate => 'Issue date';

  @override
  String get documentsExpiryDate => 'Expiry date';

  @override
  String get documentsLinkedCar => 'Linked car';

  @override
  String get documentsPhoto => 'Document photo (optional)';

  @override
  String get documentsPhotoAttach => 'Attach placeholder photo';

  @override
  String get documentsPhotoAttached => 'Photo attached';

  @override
  String get documentsReminders => 'Remind me before expiry';

  @override
  String documentsRemindDays(int days) {
    return '$days days before';
  }

  @override
  String get documentsPrivacyNote => 'Demo data on this device. It resets when the app restarts.';

  @override
  String get documentsExpiryBeforeIssue => 'Expiry date must be after issue date';

  @override
  String get newsTitle => 'News';

  @override
  String get newsCatAll => 'All';

  @override
  String get newsCatOffers => 'Offers';

  @override
  String get newsCatTips => 'Tips';

  @override
  String get newsCatServiceCenter => 'Service center';

  @override
  String get newsFeatured => 'Featured';

  @override
  String get newsBookmarked => 'Saved to bookmarks';

  @override
  String get newsRemovedBookmark => 'Removed from bookmarks';

  @override
  String get newsEmptyTitle => 'No articles in this category';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileLanguage => 'Language';

  @override
  String get profileArabic => 'العربية';

  @override
  String get profileEnglish => 'English';

  @override
  String get profileNotifications => 'Notifications';

  @override
  String get profileNotifMaintenance => 'Maintenance reminders';

  @override
  String get profileNotifDocuments => 'Document expiry alerts';

  @override
  String get profileNotifOffers => 'Offers & news';

  @override
  String get profileQuickLinks => 'Records & Info';

  @override
  String get profileAbout => 'About Boost Performance';

  @override
  String get profileAboutDesc => 'Boost Performance (@boost_performance11) — Egypt\'s car styling & protection hub: 3M reflective brake calipers, XPEL PPF, vinyl wrapping, GPNE 64-color ambient lighting, XMAX screens, body kits, LEDs & batteries. Call 01101179922 / 01101189922.';
}
