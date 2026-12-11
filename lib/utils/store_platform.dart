import 'package:flutter/foundation.dart';

import '../l10n/app_localizations.dart';

/// Uygulama App Store'dan mı (iOS) çalışıyor? Mağaza adına göre değişen
/// metinler bunu kullanır: Apple, iOS uygulamasında Google Play'den söz
/// edilmesine izin vermez (App Review 2.3.10).
bool get isAppleStore => defaultTargetPlatform == TargetPlatform.iOS;

/// Mağazaya göre değişen metinler.
extension StoreTexts on AppLocalizations {
  String get storeUnavailableText =>
      isAppleStore ? premiumMsgStoreUnavailableIos : premiumMsgStoreUnavailable;

  String get nothingToRestoreText =>
      isAppleStore ? premiumMsgNothingToRestoreIos : premiumMsgNothingToRestore;

  String get rateAppSubtitleText =>
      isAppleStore ? rateAppSubtitleIos : rateAppSubtitle;

  String get storeOpenFailedText =>
      isAppleStore ? storeOpenFailedIos : storeOpenFailed;

  String get helpRestoreAnswerText =>
      isAppleStore ? helpRestoreAnswerIos : helpRestoreAnswer;

  String get helpWifiAnswerText =>
      isAppleStore ? helpWifiAnswerIos : helpWifiAnswer;
}
