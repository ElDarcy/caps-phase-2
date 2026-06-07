import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalizationService {
  static const String _localeKey = 'app_locale';
  
  final Locale locale;
  Map<String, String> _localizedValues = {};

  LocalizationService(this.locale) {
    _loadLocalization();
  }

  static LocalizationService? _instance;
  static Locale? _currentLocale;

  static LocalizationService get instance {
    _instance ??= LocalizationService(_currentLocale ?? const Locale('en'));
    return _instance!;
  }

  static void setLocale(Locale locale) {
    _currentLocale = locale;
    _instance = LocalizationService(locale);
  }

  static Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLocale = prefs.getString(_localeKey);
    if (savedLocale != null) {
      setLocale(Locale(savedLocale));
    }
  }

  static Future<void> changeLocale(String languageCode) async {
    setLocale(Locale(languageCode));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, languageCode);
  }

  Future<void> _loadLocalization() async {
    try {
      final jsonString = await rootBundle.loadString(
        'lib/localization/${locale.languageCode}.json'
      );
      final Map<String, dynamic> jsonMap = json.decode(jsonString);
      _localizedValues = jsonMap.map((key, value) => 
        MapEntry(key, value.toString())
      );
    } catch (e) {
      // Fallback to empty map if loading fails
      _localizedValues = {};
    }
  }

  String translate(String key) {
    return _localizedValues[key] ?? key;
  }

  String operator [](String key) => translate(key);

  static String getString(String key) {
    return instance.translate(key);
  }
}

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ?? 
           AppLocalizations(const Locale('en'));
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = 
    _AppLocalizationsDelegate();

  String get appName => LocalizationService.getString('appName');
  String get welcome => LocalizationService.getString('welcome');
  String get login => LocalizationService.getString('login');
  String get register => LocalizationService.getString('register');
  String get logout => LocalizationService.getString('logout');
  String get home => LocalizationService.getString('home');
  String get profile => LocalizationService.getString('profile');
  String get settings => LocalizationService.getString('settings');
  String get orders => LocalizationService.getString('orders');
  String get orderHistory => LocalizationService.getString('orderHistory');
  String get newOrder => LocalizationService.getString('newOrder');
  String get trackOrder => LocalizationService.getString('trackOrder');
  String get loyalty => LocalizationService.getString('loyalty');
  String get promos => LocalizationService.getString('promos');
  String get subscriptions => LocalizationService.getString('subscriptions');
  String get machines => LocalizationService.getString('machines');
  String get availableMachines => LocalizationService.getString('availableMachines');
  String get payment => LocalizationService.getString('payment');
  String get cash => LocalizationService.getString('cash');
  String get gcash => LocalizationService.getString('gcash');
  String get staff => LocalizationService.getString('staff');
  String get admin => LocalizationService.getString('admin');
  String get dashboard => LocalizationService.getString('dashboard');
  String get reports => LocalizationService.getString('reports');
  String get users => LocalizationService.getString('users');
  String get email => LocalizationService.getString('email');
  String get password => LocalizationService.getString('password');
  String get confirmPassword => LocalizationService.getString('confirmPassword');
  String get fullName => LocalizationService.getString('fullName');
  String get phoneNumber => LocalizationService.getString('phoneNumber');
  String get address => LocalizationService.getString('address');
  String get laundryWeight => LocalizationService.getString('laundryWeight');
  String get serviceType => LocalizationService.getString('serviceType');
  String get washOnly => LocalizationService.getString('washOnly');
  String get dryOnly => LocalizationService.getString('dryOnly');
  String get washAndDry => LocalizationService.getString('washAndDry');
  String get soapPreference => LocalizationService.getString('soapPreference');
  String get shopProvided => LocalizationService.getString('shopProvided');
  String get customerProvided => LocalizationService.getString('customerProvided');
  String get pickupDelivery => LocalizationService.getString('pickupDelivery');
  String get requestPickup => LocalizationService.getString('requestPickup');
  String get requestDelivery => LocalizationService.getString('requestDelivery');
  String get promoCode => LocalizationService.getString('promoCode');
  String get applyPromo => LocalizationService.getString('applyPromo');
  String get apply => LocalizationService.getString('apply');
  String get totalAmount => LocalizationService.getString('totalAmount');
  String get discount => LocalizationService.getString('discount');
  String get subtotal => LocalizationService.getString('subtotal');
  String get placeOrder => LocalizationService.getString('placeOrder');
  String get orderPlaced => LocalizationService.getString('orderPlaced');
  String get orderStatus => LocalizationService.getString('orderStatus');
  String get received => LocalizationService.getString('received');
  String get washing => LocalizationService.getString('washing');
  String get drying => LocalizationService.getString('drying');
  String get folding => LocalizationService.getString('folding');
  String get readyForDelivery => LocalizationService.getString('readyForDelivery');
  String get outForDelivery => LocalizationService.getString('outForDelivery');
  String get completed => LocalizationService.getString('completed');
  String get cancelled => LocalizationService.getString('cancelled');
  String get loyaltyPoints => LocalizationService.getString('loyaltyPoints');
  String get pointsBalance => LocalizationService.getString('pointsBalance');
  String get totalEarned => LocalizationService.getString('totalEarned');
  String get totalRedeemed => LocalizationService.getString('totalRedeemed');
  String get redeemPoints => LocalizationService.getString('redeemPoints');
  String get subscription => LocalizationService.getString('subscription');
  String get basicPlan => LocalizationService.getString('basicPlan');
  String get premiumPlan => LocalizationService.getString('premiumPlan');
  String get activeSubscription => LocalizationService.getString('activeSubscription');
  String get subscribe => LocalizationService.getString('subscribe');
  String get machineStatus => LocalizationService.getString('machineStatus');
  String get available => LocalizationService.getString('available');
  String get inUse => LocalizationService.getString('inUse');
  String get maintenance => LocalizationService.getString('maintenance');
  String get offline => LocalizationService.getString('offline');
  String get capacity => LocalizationService.getString('capacity');
  String get estimatedTime => LocalizationService.getString('estimatedTime');
  String get minutes => LocalizationService.getString('minutes');
  String get tasks => LocalizationService.getString('tasks');
  String get assignedTasks => LocalizationService.getString('assignedTasks');
  String get deliveryQueue => LocalizationService.getString('deliveryQueue');
  String get pickupQueue => LocalizationService.getString('pickupQueue');
  String get markComplete => LocalizationService.getString('markComplete');
  String get verifyPayment => LocalizationService.getString('verifyPayment');
  String get rejectPayment => LocalizationService.getString('rejectPayment');
  String get paymentVerified => LocalizationService.getString('paymentVerified');
  String get paymentPending => LocalizationService.getString('paymentPending');
  String get todayRevenue => LocalizationService.getString('todayRevenue');
  String get totalOrders => LocalizationService.getString('totalOrders');
  String get activeOrders => LocalizationService.getString('activeOrders');
  String get machineUtilization => LocalizationService.getString('machineUtilization');
  String get noOrders => LocalizationService.getString('noOrders');
  String get noMachines => LocalizationService.getString('noMachines');
  String get loading => LocalizationService.getString('loading');
  String get error => LocalizationService.getString('error');
  String get success => LocalizationService.getString('success');
  String get cancel => LocalizationService.getString('cancel');
  String get confirm => LocalizationService.getString('confirm');
  String get save => LocalizationService.getString('save');
  String get delete => LocalizationService.getString('delete');
  String get edit => LocalizationService.getString('edit');
  String get search => LocalizationService.getString('search');
  String get filter => LocalizationService.getString('filter');
  String get refresh => LocalizationService.getString('refresh');
  String get retry => LocalizationService.getString('retry');
  String get back => LocalizationService.getString('back');
  String get next => LocalizationService.getString('next');
  String get continueText => LocalizationService.getString('continueText');
  String get enterValidEmail => LocalizationService.getString('enterValidEmail');
  String get passwordTooShort => LocalizationService.getString('passwordTooShort');
  String get passwordsDoNotMatch => LocalizationService.getString('passwordsDoNotMatch');
  String get requiredField => LocalizationService.getString('requiredField');
  String get invalidWeight => LocalizationService.getString('invalidWeight');
  String get invalidPromo => LocalizationService.getString('invalidPromo');
  String get thankYou => LocalizationService.getString('thankYou');
  String get orderNumber => LocalizationService.getString('orderNumber');
  String get estimatedCompletion => LocalizationService.getString('estimatedCompletion');
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'fil'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
