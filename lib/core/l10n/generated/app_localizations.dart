import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Boost Performance'**
  String get appName;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'EGP'**
  String get currency;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navGarage.
  ///
  /// In en, this message translates to:
  /// **'Garage'**
  String get navGarage;

  /// No description provided for @navShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get navShop;

  /// No description provided for @navRewards.
  ///
  /// In en, this message translates to:
  /// **'Rewards'**
  String get navRewards;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get commonUndo;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get commonNext;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get commonApply;

  /// No description provided for @commonCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get commonCopy;

  /// No description provided for @commonCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get commonCopied;

  /// No description provided for @commonShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get commonShare;

  /// No description provided for @commonMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get commonMore;

  /// No description provided for @commonAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get commonAll;

  /// No description provided for @commonLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get commonLoadMore;

  /// No description provided for @commonKm.
  ///
  /// In en, this message translates to:
  /// **'km'**
  String get commonKm;

  /// No description provided for @commonDays.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get commonDays;

  /// No description provided for @commonPts.
  ///
  /// In en, this message translates to:
  /// **'pts'**
  String get commonPts;

  /// No description provided for @commonLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get commonLater;

  /// No description provided for @commonRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get commonRequired;

  /// No description provided for @commonStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String commonStepOf(int current, int total);

  /// No description provided for @commonDeletedUndo.
  ///
  /// In en, this message translates to:
  /// **'{item} removed'**
  String commonDeletedUndo(String item);

  /// No description provided for @commonPriceEgp.
  ///
  /// In en, this message translates to:
  /// **'{amount} EGP'**
  String commonPriceEgp(String amount);

  /// No description provided for @commonKmValue.
  ///
  /// In en, this message translates to:
  /// **'{value} km'**
  String commonKmValue(String value);

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String homeGreeting(String name);

  /// No description provided for @homeActiveCar.
  ///
  /// In en, this message translates to:
  /// **'Active car'**
  String get homeActiveCar;

  /// No description provided for @homeNoCarTitle.
  ///
  /// In en, this message translates to:
  /// **'No cars in your garage yet'**
  String get homeNoCarTitle;

  /// No description provided for @homeNoCarAction.
  ///
  /// In en, this message translates to:
  /// **'Add car'**
  String get homeNoCarAction;

  /// No description provided for @homeAlertsTitle.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get homeAlertsTitle;

  /// No description provided for @homeNextServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Next service due'**
  String get homeNextServiceTitle;

  /// No description provided for @homeQuickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get homeQuickActions;

  /// No description provided for @homeOffersAndNews.
  ///
  /// In en, this message translates to:
  /// **'Offers & News'**
  String get homeOffersAndNews;

  /// No description provided for @homeSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get homeSeeAll;

  /// No description provided for @homeAllGood.
  ///
  /// In en, this message translates to:
  /// **'All maintenance is up to date'**
  String get homeAllGood;

  /// No description provided for @homeCompleteProfile.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile'**
  String get homeCompleteProfile;

  /// No description provided for @homeMissingDocPhoto.
  ///
  /// In en, this message translates to:
  /// **'{count} document missing a photo'**
  String homeMissingDocPhoto(int count);

  /// No description provided for @homeUnfinishedCheckout.
  ///
  /// In en, this message translates to:
  /// **'You have items waiting in checkout'**
  String get homeUnfinishedCheckout;

  /// No description provided for @homeResumeCheckout.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get homeResumeCheckout;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up'**
  String get notificationsEmptyTitle;

  /// No description provided for @notificationsEmptyAction.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get notificationsEmptyAction;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get notificationsClear;

  /// No description provided for @garageTitle.
  ///
  /// In en, this message translates to:
  /// **'Garage'**
  String get garageTitle;

  /// No description provided for @garageAddCar.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get garageAddCar;

  /// No description provided for @garageMaxCarsReached.
  ///
  /// In en, this message translates to:
  /// **'Maximum of 5 cars reached'**
  String get garageMaxCarsReached;

  /// No description provided for @garageEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Add your first car to track maintenance'**
  String get garageEmptyTitle;

  /// No description provided for @garageEmptyAction.
  ///
  /// In en, this message translates to:
  /// **'Add car'**
  String get garageEmptyAction;

  /// No description provided for @garageOdometer.
  ///
  /// In en, this message translates to:
  /// **'Odometer'**
  String get garageOdometer;

  /// No description provided for @garageUpdateOdometer.
  ///
  /// In en, this message translates to:
  /// **'Update odometer'**
  String get garageUpdateOdometer;

  /// No description provided for @garageBookService.
  ///
  /// In en, this message translates to:
  /// **'Book service'**
  String get garageBookService;

  /// No description provided for @garageAddPastService.
  ///
  /// In en, this message translates to:
  /// **'Add past service'**
  String get garageAddPastService;

  /// No description provided for @garageAddMaintenanceItem.
  ///
  /// In en, this message translates to:
  /// **'Add custom item'**
  String get garageAddMaintenanceItem;

  /// No description provided for @garageMaintenanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Maintenance schedule'**
  String get garageMaintenanceTitle;

  /// No description provided for @garageStatusOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get garageStatusOk;

  /// No description provided for @garageStatusDueSoon.
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get garageStatusDueSoon;

  /// No description provided for @garageStatusOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get garageStatusOverdue;

  /// No description provided for @garageKmLeft.
  ///
  /// In en, this message translates to:
  /// **'{km} km left'**
  String garageKmLeft(String km);

  /// No description provided for @garageKmOver.
  ///
  /// In en, this message translates to:
  /// **'{km} km over'**
  String garageKmOver(String km);

  /// No description provided for @garageDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days} days left'**
  String garageDaysLeft(int days);

  /// No description provided for @garageDaysOver.
  ///
  /// In en, this message translates to:
  /// **'{days} days over'**
  String garageDaysOver(int days);

  /// No description provided for @garageDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String garageDueDate(String date);

  /// No description provided for @garageLastService.
  ///
  /// In en, this message translates to:
  /// **'Last service'**
  String get garageLastService;

  /// No description provided for @garageInterval.
  ///
  /// In en, this message translates to:
  /// **'Interval'**
  String get garageInterval;

  /// No description provided for @garageIntervalSpec.
  ///
  /// In en, this message translates to:
  /// **'Every {km} km or {months} months'**
  String garageIntervalSpec(String km, int months);

  /// No description provided for @garageMarkAsDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get garageMarkAsDone;

  /// No description provided for @garageMarkedDoneToast.
  ///
  /// In en, this message translates to:
  /// **'{item} marked as done'**
  String garageMarkedDoneToast(String item);

  /// No description provided for @garageOilPunchUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Free oil change unlocked in Rewards!'**
  String get garageOilPunchUnlocked;

  /// No description provided for @garageOdometerCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current reading: {km} km'**
  String garageOdometerCurrent(String km);

  /// No description provided for @garageOdometerHint.
  ///
  /// In en, this message translates to:
  /// **'Enter new reading (km)'**
  String get garageOdometerHint;

  /// No description provided for @garageOdometerLowerError.
  ///
  /// In en, this message translates to:
  /// **'New reading cannot be lower than {km} km'**
  String garageOdometerLowerError(String km);

  /// No description provided for @garageOdometerInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid odometer number'**
  String get garageOdometerInvalidError;

  /// No description provided for @garageCorrectMistake.
  ///
  /// In en, this message translates to:
  /// **'Correct a mistake'**
  String get garageCorrectMistake;

  /// No description provided for @garageConfirmCorrection.
  ///
  /// In en, this message translates to:
  /// **'Confirm lower reading'**
  String get garageConfirmCorrection;

  /// No description provided for @garageConfirmCorrectionDesc.
  ///
  /// In en, this message translates to:
  /// **'This will replace the current odometer reading with a lower value.'**
  String get garageConfirmCorrectionDesc;

  /// No description provided for @garageCarBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get garageCarBrand;

  /// No description provided for @garageCarModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get garageCarModel;

  /// No description provided for @garageCarYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get garageCarYear;

  /// No description provided for @garageCarPlate.
  ///
  /// In en, this message translates to:
  /// **'Plate number'**
  String get garageCarPlate;

  /// No description provided for @garageCarColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get garageCarColor;

  /// No description provided for @garageCarOdometer.
  ///
  /// In en, this message translates to:
  /// **'Current odometer (km)'**
  String get garageCarOdometer;

  /// No description provided for @garageAddCarTitle.
  ///
  /// In en, this message translates to:
  /// **'Add car'**
  String get garageAddCarTitle;

  /// No description provided for @garageEditCarTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit car'**
  String get garageEditCarTitle;

  /// No description provided for @garageDeleteCar.
  ///
  /// In en, this message translates to:
  /// **'Remove car'**
  String get garageDeleteCar;

  /// No description provided for @garagePastServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Add past service'**
  String get garagePastServiceTitle;

  /// No description provided for @garagePastServiceType.
  ///
  /// In en, this message translates to:
  /// **'Service type'**
  String get garagePastServiceType;

  /// No description provided for @garagePastServiceDate.
  ///
  /// In en, this message translates to:
  /// **'Service date'**
  String get garagePastServiceDate;

  /// No description provided for @garagePastServiceKm.
  ///
  /// In en, this message translates to:
  /// **'Odometer at service (km)'**
  String get garagePastServiceKm;

  /// No description provided for @garagePastServiceCost.
  ///
  /// In en, this message translates to:
  /// **'Cost (EGP)'**
  String get garagePastServiceCost;

  /// No description provided for @garagePastServiceSaved.
  ///
  /// In en, this message translates to:
  /// **'Service recorded and schedule reset'**
  String get garagePastServiceSaved;

  /// No description provided for @garageCustomItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Add maintenance item'**
  String get garageCustomItemTitle;

  /// No description provided for @garageCustomItemName.
  ///
  /// In en, this message translates to:
  /// **'Item name'**
  String get garageCustomItemName;

  /// No description provided for @garageCustomItemIntervalKm.
  ///
  /// In en, this message translates to:
  /// **'Interval (km)'**
  String get garageCustomItemIntervalKm;

  /// No description provided for @garageCustomItemIntervalMonths.
  ///
  /// In en, this message translates to:
  /// **'Interval (months)'**
  String get garageCustomItemIntervalMonths;

  /// No description provided for @garageContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Boost Performance (@boost_performance11)'**
  String get garageContactTitle;

  /// No description provided for @garageContactAddress.
  ///
  /// In en, this message translates to:
  /// **'17 Al-Maqrizi St., parallel to Khalifa Al-Maamoun, Heliopolis'**
  String get garageContactAddress;

  /// No description provided for @garageContactHours.
  ///
  /// In en, this message translates to:
  /// **'Daily 11:00 AM – 10:00 PM • 01101179922 / 01101189922'**
  String get garageContactHours;

  /// No description provided for @garageContactWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get garageContactWhatsapp;

  /// No description provided for @garageContactCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get garageContactCall;

  /// No description provided for @garageContactWhatsappToast.
  ///
  /// In en, this message translates to:
  /// **'Opening WhatsApp chat with Boost Performance (01101179922)...'**
  String get garageContactWhatsappToast;

  /// No description provided for @garageContactCallToast.
  ///
  /// In en, this message translates to:
  /// **'Calling Boost Performance 01101179922 / 01101189922...'**
  String get garageContactCallToast;

  /// No description provided for @bookTitle.
  ///
  /// In en, this message translates to:
  /// **'Book service'**
  String get bookTitle;

  /// No description provided for @bookStepServices.
  ///
  /// In en, this message translates to:
  /// **'Choose services'**
  String get bookStepServices;

  /// No description provided for @bookStepDateTime.
  ///
  /// In en, this message translates to:
  /// **'Date & time'**
  String get bookStepDateTime;

  /// No description provided for @bookStepBranch.
  ///
  /// In en, this message translates to:
  /// **'Select branch'**
  String get bookStepBranch;

  /// No description provided for @bookSelectAtLeastOne.
  ///
  /// In en, this message translates to:
  /// **'Select at least one service to continue'**
  String get bookSelectAtLeastOne;

  /// No description provided for @bookForCar.
  ///
  /// In en, this message translates to:
  /// **'For {car}'**
  String bookForCar(String car);

  /// No description provided for @bookConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm booking'**
  String get bookConfirm;

  /// No description provided for @bookConfirmedTitle.
  ///
  /// In en, this message translates to:
  /// **'Booking confirmed!'**
  String get bookConfirmedTitle;

  /// No description provided for @bookConfirmedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ll be ready for your {car} at {branch}.'**
  String bookConfirmedSubtitle(String car, String branch);

  /// No description provided for @bookAddToReminders.
  ///
  /// In en, this message translates to:
  /// **'Add to reminders'**
  String get bookAddToReminders;

  /// No description provided for @bookAddedToReminders.
  ///
  /// In en, this message translates to:
  /// **'Added to your reminders'**
  String get bookAddedToReminders;

  /// No description provided for @bookBackToGarage.
  ///
  /// In en, this message translates to:
  /// **'Back to Garage'**
  String get bookBackToGarage;

  /// No description provided for @bookCancelBooking.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking'**
  String get bookCancelBooking;

  /// No description provided for @bookCancelledToast.
  ///
  /// In en, this message translates to:
  /// **'Booking cancelled'**
  String get bookCancelledToast;

  /// No description provided for @shopTitle.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get shopTitle;

  /// No description provided for @shopHeadline.
  ///
  /// In en, this message translates to:
  /// **'Genuine parts & oils for Egyptian roads — guaranteed fit for your car.'**
  String get shopHeadline;

  /// No description provided for @shopSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search oils, filters, brakes...'**
  String get shopSearchHint;

  /// No description provided for @shopCatAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get shopCatAll;

  /// No description provided for @shopCatOil.
  ///
  /// In en, this message translates to:
  /// **'PPF & Wrap'**
  String get shopCatOil;

  /// No description provided for @shopCatFilters.
  ///
  /// In en, this message translates to:
  /// **'Ambient & LED'**
  String get shopCatFilters;

  /// No description provided for @shopCatBrakes.
  ///
  /// In en, this message translates to:
  /// **'3M Calipers'**
  String get shopCatBrakes;

  /// No description provided for @shopCatTires.
  ///
  /// In en, this message translates to:
  /// **'Screens & CarPlay'**
  String get shopCatTires;

  /// No description provided for @shopCatAccessories.
  ///
  /// In en, this message translates to:
  /// **'Body Kits & Power'**
  String get shopCatAccessories;

  /// No description provided for @shopFitsMyCar.
  ///
  /// In en, this message translates to:
  /// **'Fits my car'**
  String get shopFitsMyCar;

  /// No description provided for @shopSoldOut.
  ///
  /// In en, this message translates to:
  /// **'Sold out'**
  String get shopSoldOut;

  /// No description provided for @shopSaveAmount.
  ///
  /// In en, this message translates to:
  /// **'Save {amount} EGP'**
  String shopSaveAmount(String amount);

  /// No description provided for @shopVatIncluded.
  ///
  /// In en, this message translates to:
  /// **'VAT included'**
  String get shopVatIncluded;

  /// No description provided for @shopKeySpecs.
  ///
  /// In en, this message translates to:
  /// **'Key specs'**
  String get shopKeySpecs;

  /// No description provided for @shopFullSpecs.
  ///
  /// In en, this message translates to:
  /// **'Full specifications'**
  String get shopFullSpecs;

  /// No description provided for @shopSelectVariant.
  ///
  /// In en, this message translates to:
  /// **'Select option'**
  String get shopSelectVariant;

  /// No description provided for @shopAddToCart.
  ///
  /// In en, this message translates to:
  /// **'Add to cart'**
  String get shopAddToCart;

  /// No description provided for @shopNotifyMe.
  ///
  /// In en, this message translates to:
  /// **'Notify me when back'**
  String get shopNotifyMe;

  /// No description provided for @shopNotified.
  ///
  /// In en, this message translates to:
  /// **'We\'ll notify you when it\'s back'**
  String get shopNotified;

  /// No description provided for @shopOrderAnyway.
  ///
  /// In en, this message translates to:
  /// **'Order anyway, ships later'**
  String get shopOrderAnyway;

  /// No description provided for @shopSimilarProducts.
  ///
  /// In en, this message translates to:
  /// **'Similar products'**
  String get shopSimilarProducts;

  /// No description provided for @shopAddedToCartTitle.
  ///
  /// In en, this message translates to:
  /// **'Added to cart'**
  String get shopAddedToCartTitle;

  /// No description provided for @shopKeepShopping.
  ///
  /// In en, this message translates to:
  /// **'Keep shopping'**
  String get shopKeepShopping;

  /// No description provided for @shopGoToCheckout.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get shopGoToCheckout;

  /// No description provided for @shopViewCart.
  ///
  /// In en, this message translates to:
  /// **'View cart'**
  String get shopViewCart;

  /// No description provided for @shopEmptySearch.
  ///
  /// In en, this message translates to:
  /// **'No products match your search'**
  String get shopEmptySearch;

  /// No description provided for @shopClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get shopClearFilters;

  /// No description provided for @shopGalleryCounter.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}'**
  String shopGalleryCounter(int current, int total);

  /// No description provided for @shopQtyLimitMessage.
  ///
  /// In en, this message translates to:
  /// **'Maximum {max} per order'**
  String shopQtyLimitMessage(int max);

  /// No description provided for @cartTitle.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get cartTitle;

  /// No description provided for @cartEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty'**
  String get cartEmptyTitle;

  /// No description provided for @cartEmptyAction.
  ///
  /// In en, this message translates to:
  /// **'Browse shop'**
  String get cartEmptyAction;

  /// No description provided for @cartFreeShippingProgress.
  ///
  /// In en, this message translates to:
  /// **'You\'re {amount} EGP away from free shipping'**
  String cartFreeShippingProgress(String amount);

  /// No description provided for @cartFreeShippingUnlocked.
  ///
  /// In en, this message translates to:
  /// **'You unlocked free shipping!'**
  String get cartFreeShippingUnlocked;

  /// No description provided for @cartSuggestedAddon.
  ///
  /// In en, this message translates to:
  /// **'Quick add-on'**
  String get cartSuggestedAddon;

  /// No description provided for @cartPromoHint.
  ///
  /// In en, this message translates to:
  /// **'Enter coupon code'**
  String get cartPromoHint;

  /// No description provided for @cartCouponApplied.
  ///
  /// In en, this message translates to:
  /// **'Coupon {code} applied'**
  String cartCouponApplied(String code);

  /// No description provided for @cartUsePoints.
  ///
  /// In en, this message translates to:
  /// **'Use Boost Performance points'**
  String get cartUsePoints;

  /// No description provided for @cartPointsDiscount.
  ///
  /// In en, this message translates to:
  /// **'{pts} pts (-{amount} EGP)'**
  String cartPointsDiscount(int pts, String amount);

  /// No description provided for @cartSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get cartSubtotal;

  /// No description provided for @cartDiscount.
  ///
  /// In en, this message translates to:
  /// **'Coupon discount'**
  String get cartDiscount;

  /// No description provided for @cartPointsUsed.
  ///
  /// In en, this message translates to:
  /// **'Points redeemed'**
  String get cartPointsUsed;

  /// No description provided for @cartShipping.
  ///
  /// In en, this message translates to:
  /// **'Shipping'**
  String get cartShipping;

  /// No description provided for @cartShippingFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get cartShippingFree;

  /// No description provided for @cartVatIncludedNote.
  ///
  /// In en, this message translates to:
  /// **'Includes 14% VAT ({amount} EGP)'**
  String cartVatIncludedNote(String amount);

  /// No description provided for @cartTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get cartTotal;

  /// No description provided for @cartCheckout.
  ///
  /// In en, this message translates to:
  /// **'Proceed to checkout'**
  String get cartCheckout;

  /// No description provided for @checkoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkoutTitle;

  /// No description provided for @checkoutStepContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get checkoutStepContact;

  /// No description provided for @checkoutStepDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get checkoutStepDelivery;

  /// No description provided for @checkoutStepPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get checkoutStepPayment;

  /// No description provided for @checkoutName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get checkoutName;

  /// No description provided for @checkoutPhone.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get checkoutPhone;

  /// No description provided for @checkoutPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Egyptian mobile number'**
  String get checkoutPhoneInvalid;

  /// No description provided for @checkoutCity.
  ///
  /// In en, this message translates to:
  /// **'Governorate / Area'**
  String get checkoutCity;

  /// No description provided for @checkoutAddress.
  ///
  /// In en, this message translates to:
  /// **'Street & building'**
  String get checkoutAddress;

  /// No description provided for @checkoutBillingSame.
  ///
  /// In en, this message translates to:
  /// **'Billing address same as delivery'**
  String get checkoutBillingSame;

  /// No description provided for @checkoutBillingAddress.
  ///
  /// In en, this message translates to:
  /// **'Billing address'**
  String get checkoutBillingAddress;

  /// No description provided for @checkoutPayCod.
  ///
  /// In en, this message translates to:
  /// **'Cash on delivery'**
  String get checkoutPayCod;

  /// No description provided for @checkoutPayCodSub.
  ///
  /// In en, this message translates to:
  /// **'Pay cash when your order arrives'**
  String get checkoutPayCodSub;

  /// No description provided for @checkoutPayCard.
  ///
  /// In en, this message translates to:
  /// **'Credit / Debit card'**
  String get checkoutPayCard;

  /// No description provided for @checkoutPayCardSub.
  ///
  /// In en, this message translates to:
  /// **'Visa or Mastercard (demo form)'**
  String get checkoutPayCardSub;

  /// No description provided for @checkoutPayWallet.
  ///
  /// In en, this message translates to:
  /// **'Mobile wallet'**
  String get checkoutPayWallet;

  /// No description provided for @checkoutPayWalletSub.
  ///
  /// In en, this message translates to:
  /// **'Vodafone Cash / InstaPay (demo)'**
  String get checkoutPayWalletSub;

  /// No description provided for @checkoutCardNumber.
  ///
  /// In en, this message translates to:
  /// **'Card number (demo)'**
  String get checkoutCardNumber;

  /// No description provided for @checkoutCardExpiry.
  ///
  /// In en, this message translates to:
  /// **'MM/YY'**
  String get checkoutCardExpiry;

  /// No description provided for @checkoutCardCvv.
  ///
  /// In en, this message translates to:
  /// **'CVV'**
  String get checkoutCardCvv;

  /// No description provided for @checkoutWalletNumber.
  ///
  /// In en, this message translates to:
  /// **'Wallet phone number'**
  String get checkoutWalletNumber;

  /// No description provided for @checkoutPayButton.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount} EGP'**
  String checkoutPayButton(String amount);

  /// No description provided for @checkoutSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Order confirmed!'**
  String get checkoutSuccessTitle;

  /// No description provided for @checkoutSuccessSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Invoice #{number} created. You earned +{pts} pts!'**
  String checkoutSuccessSubtitle(String number, int pts);

  /// No description provided for @checkoutViewInvoice.
  ///
  /// In en, this message translates to:
  /// **'View invoice'**
  String get checkoutViewInvoice;

  /// No description provided for @checkoutBackHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get checkoutBackHome;

  /// No description provided for @rewardsTitle.
  ///
  /// In en, this message translates to:
  /// **'Rewards'**
  String get rewardsTitle;

  /// No description provided for @rewardsPointsBalance.
  ///
  /// In en, this message translates to:
  /// **'Points balance'**
  String get rewardsPointsBalance;

  /// No description provided for @rewardsCashValue.
  ///
  /// In en, this message translates to:
  /// **'Worth {amount} EGP'**
  String rewardsCashValue(String amount);

  /// No description provided for @rewardsRateNote.
  ///
  /// In en, this message translates to:
  /// **'100 pts = 10 EGP • Auto-applied at checkout and shop'**
  String get rewardsRateNote;

  /// No description provided for @rewardsPunchTitle.
  ///
  /// In en, this message translates to:
  /// **'5 oil changes, 1 free'**
  String get rewardsPunchTitle;

  /// No description provided for @rewardsPunchProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of 5 completed'**
  String rewardsPunchProgress(int done);

  /// No description provided for @rewardsPunchFree.
  ///
  /// In en, this message translates to:
  /// **'FREE'**
  String get rewardsPunchFree;

  /// No description provided for @rewardsTabCoupons.
  ///
  /// In en, this message translates to:
  /// **'Coupons'**
  String get rewardsTabCoupons;

  /// No description provided for @rewardsTabRefer.
  ///
  /// In en, this message translates to:
  /// **'Refer'**
  String get rewardsTabRefer;

  /// No description provided for @rewardsTabHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get rewardsTabHistory;

  /// No description provided for @rewardsCouponsAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get rewardsCouponsAvailable;

  /// No description provided for @rewardsCouponsUsed.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get rewardsCouponsUsed;

  /// No description provided for @rewardsCouponsExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get rewardsCouponsExpired;

  /// No description provided for @rewardsCouponActive.
  ///
  /// In en, this message translates to:
  /// **'Active in cart'**
  String get rewardsCouponActive;

  /// No description provided for @rewardsCouponSaved.
  ///
  /// In en, this message translates to:
  /// **'Coupon {code} applied to your cart'**
  String rewardsCouponSaved(String code);

  /// No description provided for @rewardsCouponEmpty.
  ///
  /// In en, this message translates to:
  /// **'No coupons in this tab'**
  String get rewardsCouponEmpty;

  /// No description provided for @rewardsCouponErrNotFound.
  ///
  /// In en, this message translates to:
  /// **'Code not found. Check spelling and try again.'**
  String get rewardsCouponErrNotFound;

  /// No description provided for @rewardsCouponErrExpired.
  ///
  /// In en, this message translates to:
  /// **'This coupon has expired.'**
  String get rewardsCouponErrExpired;

  /// No description provided for @rewardsCouponErrUsed.
  ///
  /// In en, this message translates to:
  /// **'You already used this coupon.'**
  String get rewardsCouponErrUsed;

  /// No description provided for @rewardsCouponErrMin.
  ///
  /// In en, this message translates to:
  /// **'Add {amount} EGP more to reach the minimum order.'**
  String rewardsCouponErrMin(String amount);

  /// No description provided for @rewardsReferTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite friends, earn +250 pts each'**
  String get rewardsReferTitle;

  /// No description provided for @rewardsReferCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Your referral code'**
  String get rewardsReferCodeLabel;

  /// No description provided for @rewardsReferJoined.
  ///
  /// In en, this message translates to:
  /// **'{count} friends joined'**
  String rewardsReferJoined(int count);

  /// No description provided for @rewardsReferStep1.
  ///
  /// In en, this message translates to:
  /// **'Share your code with a car-owner friend'**
  String get rewardsReferStep1;

  /// No description provided for @rewardsReferStep2.
  ///
  /// In en, this message translates to:
  /// **'Friend visits Boost Performance or orders from the shop'**
  String get rewardsReferStep2;

  /// No description provided for @rewardsReferStep3.
  ///
  /// In en, this message translates to:
  /// **'Both of you get +250 pts instantly'**
  String get rewardsReferStep3;

  /// No description provided for @rewardsReferShareToast.
  ///
  /// In en, this message translates to:
  /// **'Referral link copied to share!'**
  String get rewardsReferShareToast;

  /// No description provided for @rewardsHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No points activity yet'**
  String get rewardsHistoryEmpty;

  /// No description provided for @invoicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get invoicesTitle;

  /// No description provided for @invoicesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by invoice number...'**
  String get invoicesSearchHint;

  /// No description provided for @invoicesStatusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get invoicesStatusPaid;

  /// No description provided for @invoicesStatusUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get invoicesStatusUnpaid;

  /// No description provided for @invoicesStatusRefunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get invoicesStatusRefunded;

  /// No description provided for @invoicesTypeService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get invoicesTypeService;

  /// No description provided for @invoicesTypeShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get invoicesTypeShop;

  /// No description provided for @invoicesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No invoices found'**
  String get invoicesEmptyTitle;

  /// No description provided for @invoicesEmptyAction.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get invoicesEmptyAction;

  /// No description provided for @invoicesDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Invoice details'**
  String get invoicesDetailTitle;

  /// No description provided for @invoicesNumber.
  ///
  /// In en, this message translates to:
  /// **'Invoice #'**
  String get invoicesNumber;

  /// No description provided for @invoicesDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get invoicesDate;

  /// No description provided for @invoicesCar.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get invoicesCar;

  /// No description provided for @invoicesItems.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get invoicesItems;

  /// No description provided for @invoicesVatLine.
  ///
  /// In en, this message translates to:
  /// **'VAT (14% included)'**
  String get invoicesVatLine;

  /// No description provided for @invoicesDownloadPdf.
  ///
  /// In en, this message translates to:
  /// **'Download PDF'**
  String get invoicesDownloadPdf;

  /// No description provided for @invoicesPdfToast.
  ///
  /// In en, this message translates to:
  /// **'PDF invoice saved (demo)'**
  String get invoicesPdfToast;

  /// No description provided for @invoicesShareToast.
  ///
  /// In en, this message translates to:
  /// **'Invoice summary ready to share (demo)'**
  String get invoicesShareToast;

  /// No description provided for @documentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get documentsTitle;

  /// No description provided for @documentsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add document'**
  String get documentsAdd;

  /// No description provided for @documentsEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit document'**
  String get documentsEdit;

  /// No description provided for @documentsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep your car papers safe & never miss a renewal'**
  String get documentsEmptyTitle;

  /// No description provided for @documentsEmptyAction.
  ///
  /// In en, this message translates to:
  /// **'Add document'**
  String get documentsEmptyAction;

  /// No description provided for @documentsTypeNationalId.
  ///
  /// In en, this message translates to:
  /// **'National ID'**
  String get documentsTypeNationalId;

  /// No description provided for @documentsTypeDrivingLicense.
  ///
  /// In en, this message translates to:
  /// **'Driving License'**
  String get documentsTypeDrivingLicense;

  /// No description provided for @documentsTypeCarLicense.
  ///
  /// In en, this message translates to:
  /// **'Car License'**
  String get documentsTypeCarLicense;

  /// No description provided for @documentsTypeInsurance.
  ///
  /// In en, this message translates to:
  /// **'Insurance'**
  String get documentsTypeInsurance;

  /// No description provided for @documentsTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get documentsTypeOther;

  /// No description provided for @documentsStatusValid.
  ///
  /// In en, this message translates to:
  /// **'Valid'**
  String get documentsStatusValid;

  /// No description provided for @documentsStatusExpiringSoon.
  ///
  /// In en, this message translates to:
  /// **'Expiring soon'**
  String get documentsStatusExpiringSoon;

  /// No description provided for @documentsStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get documentsStatusExpired;

  /// No description provided for @documentsNumber.
  ///
  /// In en, this message translates to:
  /// **'Document number'**
  String get documentsNumber;

  /// No description provided for @documentsIssueDate.
  ///
  /// In en, this message translates to:
  /// **'Issue date'**
  String get documentsIssueDate;

  /// No description provided for @documentsExpiryDate.
  ///
  /// In en, this message translates to:
  /// **'Expiry date'**
  String get documentsExpiryDate;

  /// No description provided for @documentsLinkedCar.
  ///
  /// In en, this message translates to:
  /// **'Linked car'**
  String get documentsLinkedCar;

  /// No description provided for @documentsPhoto.
  ///
  /// In en, this message translates to:
  /// **'Document photo (optional)'**
  String get documentsPhoto;

  /// No description provided for @documentsPhotoAttach.
  ///
  /// In en, this message translates to:
  /// **'Attach placeholder photo'**
  String get documentsPhotoAttach;

  /// No description provided for @documentsPhotoAttached.
  ///
  /// In en, this message translates to:
  /// **'Photo attached'**
  String get documentsPhotoAttached;

  /// No description provided for @documentsReminders.
  ///
  /// In en, this message translates to:
  /// **'Remind me before expiry'**
  String get documentsReminders;

  /// No description provided for @documentsRemindDays.
  ///
  /// In en, this message translates to:
  /// **'{days} days before'**
  String documentsRemindDays(int days);

  /// No description provided for @documentsPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Demo data on this device. It resets when the app restarts.'**
  String get documentsPrivacyNote;

  /// No description provided for @documentsExpiryBeforeIssue.
  ///
  /// In en, this message translates to:
  /// **'Expiry date must be after issue date'**
  String get documentsExpiryBeforeIssue;

  /// No description provided for @newsTitle.
  ///
  /// In en, this message translates to:
  /// **'News'**
  String get newsTitle;

  /// No description provided for @newsCatAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get newsCatAll;

  /// No description provided for @newsCatOffers.
  ///
  /// In en, this message translates to:
  /// **'Offers'**
  String get newsCatOffers;

  /// No description provided for @newsCatTips.
  ///
  /// In en, this message translates to:
  /// **'Tips'**
  String get newsCatTips;

  /// No description provided for @newsCatServiceCenter.
  ///
  /// In en, this message translates to:
  /// **'Service center'**
  String get newsCatServiceCenter;

  /// No description provided for @newsFeatured.
  ///
  /// In en, this message translates to:
  /// **'Featured'**
  String get newsFeatured;

  /// No description provided for @newsBookmarked.
  ///
  /// In en, this message translates to:
  /// **'Saved to bookmarks'**
  String get newsBookmarked;

  /// No description provided for @newsRemovedBookmark.
  ///
  /// In en, this message translates to:
  /// **'Removed from bookmarks'**
  String get newsRemovedBookmark;

  /// No description provided for @newsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No articles in this category'**
  String get newsEmptyTitle;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profileLanguage;

  /// No description provided for @profileArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get profileArabic;

  /// No description provided for @profileEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get profileEnglish;

  /// No description provided for @profileNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get profileNotifications;

  /// No description provided for @profileNotifMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance reminders'**
  String get profileNotifMaintenance;

  /// No description provided for @profileNotifDocuments.
  ///
  /// In en, this message translates to:
  /// **'Document expiry alerts'**
  String get profileNotifDocuments;

  /// No description provided for @profileNotifOffers.
  ///
  /// In en, this message translates to:
  /// **'Offers & news'**
  String get profileNotifOffers;

  /// No description provided for @profileQuickLinks.
  ///
  /// In en, this message translates to:
  /// **'Records & Info'**
  String get profileQuickLinks;

  /// No description provided for @profileAbout.
  ///
  /// In en, this message translates to:
  /// **'About Boost Performance'**
  String get profileAbout;

  /// No description provided for @profileAboutDesc.
  ///
  /// In en, this message translates to:
  /// **'Boost Performance (@boost_performance11) — Egypt\'s car styling & protection hub: 3M reflective brake calipers, XPEL PPF, vinyl wrapping, GPNE 64-color ambient lighting, XMAX screens, body kits, LEDs & batteries. Call 01101179922 / 01101189922.'**
  String get profileAboutDesc;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar': return AppLocalizationsAr();
    case 'en': return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
