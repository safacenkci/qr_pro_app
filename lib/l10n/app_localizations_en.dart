// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'QR Code Reader';

  @override
  String get navScan => 'Scan';

  @override
  String get navGenerate => 'Create';

  @override
  String get navHistory => 'History';

  @override
  String get navSettings => 'Settings';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String get share => 'Share';

  @override
  String get close => 'Close';

  @override
  String get getPremium => 'Get Premium';

  @override
  String get scanModeSingle => 'Scanning';

  @override
  String scanModeBatch(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Batch ($countString)';
  }

  @override
  String get torchOn => 'Flashlight on';

  @override
  String get torchOff => 'Flashlight off';

  @override
  String get scanFromGallery => 'Scan from Gallery';

  @override
  String get batchScanStart => 'Batch Scan';

  @override
  String get batchScanStop => 'Stop Batch';

  @override
  String get batchScanPremiumTitle => 'Batch Scan (Premium)';

  @override
  String get batchScanPremiumDescription =>
      'Scan QR codes back to back and collect them in a list.';

  @override
  String get scanNoQrInImage => 'No QR code found in the image.';

  @override
  String get scanQrUnreadable => 'Couldn\'t read the QR code.';

  @override
  String get scanImageUnsupported => 'Scanning images isn\'t supported.';

  @override
  String get wifiConnect => 'Connect to Wi‑Fi';

  @override
  String get wifiConnectAttempted =>
      'Connection attempted. If it worked, you\'ll see it in the status bar.';

  @override
  String get wifiConnectFailed =>
      'Couldn\'t turn on or connect to Wi‑Fi. If a panel opened, turn Wi‑Fi on and come back.';

  @override
  String get wifiShareFailed => 'Couldn\'t share the Wi‑Fi QR';

  @override
  String get wifiQrShareText => 'Wi‑Fi QR';

  @override
  String get linkOpenFailed => 'Couldn\'t open the link';

  @override
  String get linkInsecureWarning =>
      'This link isn\'t encrypted (http). Don\'t enter personal information.';

  @override
  String linkRealHost(String host) {
    return 'Opens site: $host';
  }

  @override
  String get open => 'Open';

  @override
  String get batchListTitle => 'Batch List';

  @override
  String get clear => 'Clear';

  @override
  String get batchListEmpty => 'Nothing here yet. Keep scanning QR codes.';

  @override
  String get generateTitle => 'Create';

  @override
  String get generateType => 'Type';

  @override
  String get generateTypeText => 'Text';

  @override
  String get generateTypeUrl => 'URL';

  @override
  String get generateTypeWifi => 'Wi‑Fi';

  @override
  String get generateResetCustomization => 'Reset style';

  @override
  String get addToHistory => 'Add to History';

  @override
  String get addedToHistory => 'Added to history';

  @override
  String get generateCustomization => 'Customize';

  @override
  String get color => 'Color';

  @override
  String get colorPremiumTitle => 'Custom Color (Premium)';

  @override
  String get colorPremiumDescription =>
      'Changing the QR color is a Premium feature.';

  @override
  String get addLogo => 'Add Logo';

  @override
  String get logoPremiumTitle => 'Add Logo (Premium)';

  @override
  String get logoPremiumDescription =>
      'Adding a logo to the center of the QR code is a Premium feature.';

  @override
  String get pickQrColor => 'Choose QR Color';

  @override
  String get savedToGallery => 'Saved to gallery';

  @override
  String get saveToGalleryFailed => 'Couldn\'t save to gallery';

  @override
  String get saveFailed => 'Couldn\'t save';

  @override
  String get qrShareText => 'QR Code';

  @override
  String get shareFailed => 'Couldn\'t share';

  @override
  String get generateTextLabel => 'Text';

  @override
  String get generateTextHint => 'e.g. “Hello World”';

  @override
  String get generateUrlLabel => 'URL';

  @override
  String get wifiSsidLabel => 'Network Name';

  @override
  String get wifiPasswordLabel => 'Password';

  @override
  String get wifiSecurityLabel => 'Security';

  @override
  String get wifiAuthWpa3 => 'WPA3‑Personal (SAE)';

  @override
  String get wifiAuthNone => 'None';

  @override
  String get historyTitle => 'History';

  @override
  String get exportCsv => 'Export CSV';

  @override
  String get exportCsvPremium => 'Export CSV (Premium)';

  @override
  String get csvShareText => 'My QR history (CSV)';

  @override
  String get exportFailed => 'Export failed';

  @override
  String get deleteAll => 'Delete All';

  @override
  String get historyCleared => 'History cleared';

  @override
  String errorWithDetail(String error) {
    return 'Error: $error';
  }

  @override
  String get historyEmpty => 'No history yet.';

  @override
  String historyItemSubtitle(String type, String date) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'scanned': 'Scanned',
      'other': 'Created',
    });
    return '$_temp0 • $date';
  }

  @override
  String get openLink => 'Open Link';

  @override
  String get delete => 'Delete';

  @override
  String get deleted => 'Deleted';

  @override
  String get csvPremiumTitle => 'CSV Export (Premium)';

  @override
  String get csvPremiumDescription =>
      'Exporting your history as CSV/Excel is a Premium feature.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get premiumActive => 'Premium Active';

  @override
  String get premiumActiveDescription =>
      'All Premium features are unlocked. Thank you!';

  @override
  String get freePlan => 'Free Plan';

  @override
  String get freePlanDescription =>
      'Unlock colors, logos, batch scanning and CSV export with Premium.';

  @override
  String get premiumTitle => 'Premium';

  @override
  String get premiumOneTimePayment => 'One-time payment, no subscription.';

  @override
  String get restorePurchase => 'Restore Purchase';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get version => 'Version';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get premiumMsgPurchaseError =>
      'Something went wrong with the purchase.';

  @override
  String get premiumMsgStoreUnavailable =>
      'Google Play is unavailable right now. Please try again later.';

  @override
  String get premiumMsgPurchaseStartFailed => 'Couldn\'t start the purchase.';

  @override
  String get premiumMsgRestored => 'Premium restored.';

  @override
  String get premiumMsgNothingToRestore =>
      'No Premium purchase found on this Google account.';

  @override
  String get premiumMsgRestoreFailed => 'Restore failed.';

  @override
  String get premiumMsgPaymentPending => 'Waiting for payment confirmation…';

  @override
  String get premiumMsgPurchaseFailed => 'The purchase couldn\'t be completed.';

  @override
  String get premiumMsgPurchaseSuccess => 'Thanks! Premium is now active.';

  @override
  String get premiumMsgVerificationFailed => 'Couldn\'t verify the purchase.';

  @override
  String get generateTypeEmail => 'Email';

  @override
  String get generateTypePhone => 'Phone';

  @override
  String get generateTypeSms => 'SMS';

  @override
  String get generateTypeContact => 'Contact';

  @override
  String get fieldName => 'Full name';

  @override
  String get fieldPhone => 'Phone';

  @override
  String get fieldEmail => 'Email';

  @override
  String get fieldOrganization => 'Organization';

  @override
  String get fieldSubject => 'Subject';

  @override
  String get fieldMessage => 'Message';

  @override
  String get phoneHint => '+1 555 123 4567';

  @override
  String get emailHint => 'name@example.com';

  @override
  String get invalidPhone => 'Enter a valid phone number';

  @override
  String get invalidEmail => 'Enter a valid email address';

  @override
  String get actionCall => 'Call';

  @override
  String get actionEmail => 'Write email';

  @override
  String get actionSms => 'Send SMS';

  @override
  String get actionNoApp => 'No app found to open this.';

  @override
  String get historySearchHint => 'Search history';

  @override
  String get historySearchClear => 'Clear search';

  @override
  String get historyFilterAll => 'All';

  @override
  String get historyFilterScanned => 'Scanned';

  @override
  String get historyFilterGenerated => 'Created';

  @override
  String get historyNoMatches => 'No matching items.';

  @override
  String get scanAlignHint => 'Align the QR code within the frame';

  @override
  String get contentTypeLink => 'Link';

  @override
  String get scanAgain => 'Scan again';

  @override
  String get saveToGallery => 'Save to gallery';

  @override
  String get historyToday => 'Today';

  @override
  String get historyYesterday => 'Yesterday';

  @override
  String get historyOlder => 'Older';

  @override
  String get historyEmptyHint =>
      'QR codes you scan and create will show up here.';

  @override
  String get premiumBenefitColor => 'Color your QR codes';

  @override
  String get premiumBenefitLogo => 'Add a logo to the center of your QR code';

  @override
  String get premiumBenefitBatch =>
      'Batch scan: read codes back to back into a list';

  @override
  String get premiumBenefitCsv => 'Export your history as CSV';

  @override
  String get themeTitle => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSheetHint =>
      'Your choice applies right away. System follows your device’s light/dark setting.';

  @override
  String get settingsSectionAppearance => 'Appearance';

  @override
  String get settingsSectionSupport => 'Support';

  @override
  String get settingsSectionAbout => 'About';

  @override
  String get helpTitle => 'Help';

  @override
  String get helpSubtitle => 'FAQ and walkthrough';

  @override
  String get rateApp => 'Rate the app';

  @override
  String get rateAppSubtitle => 'Rate us on Google Play';

  @override
  String get sendFeedback => 'Send feedback';

  @override
  String get sendFeedbackSubtitle => 'Email us an idea or a problem';

  @override
  String feedbackSubject(String version) {
    return 'QR Code Reader – feedback (v$version)';
  }

  @override
  String feedbackBodyAppVersion(String version) {
    return 'App version: $version';
  }

  @override
  String feedbackBodyAndroidVersion(String version) {
    return 'Android version: $version';
  }

  @override
  String feedbackNoMailApp(String email) {
    return 'No email app found. You can write to us at $email';
  }

  @override
  String get storeOpenFailed => 'Couldn’t open Google Play.';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingStart => 'Get started';

  @override
  String onboardingPageIndicator(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String get onboardingScanTitle => 'Scan in seconds';

  @override
  String get onboardingScanBody =>
      'Point your camera at a QR code and you’re done. Scan codes in screenshots from your gallery, or read many in a row with batch scan (Premium).';

  @override
  String get onboardingCreateTitle => 'Create your own QR codes';

  @override
  String get onboardingCreateBody =>
      'Make QR codes for links, text, Wi‑Fi, email, phone, SMS or contact cards. Save them to your gallery or share them with one tap.';

  @override
  String get onboardingHistoryTitle => 'Your history at hand';

  @override
  String get onboardingHistoryBody =>
      'Codes you scan are saved to your history automatically, and you can add the ones you create. Search, filter, and export to CSV with Premium.';

  @override
  String get onboardingPrivateTitle => 'Private and simple';

  @override
  String get onboardingPrivateBody =>
      'No account, no sign-in. Your history is stored on your device, and the app never sends the codes you scan or create to a server.';

  @override
  String get helpFaqTitle => 'Frequently asked questions';

  @override
  String get helpShowWalkthrough => 'Show walkthrough again';

  @override
  String get helpScanQuestion => 'How do I scan a QR code?';

  @override
  String get helpScanAnswer =>
      'Open the Scan tab and point the camera at the code, lining it up with the frame. The first time, the app asks for camera permission. Once read, the content opens in a sheet and is saved to your history. In the dark, use the flashlight button at the top right.';

  @override
  String get helpGalleryQuestion => 'How do I scan a picture from my gallery?';

  @override
  String get helpGalleryAnswer =>
      'On the Scan tab, tap “Scan from Gallery” and pick an image that contains a QR code, such as a screenshot. If no code is found, you’ll see a message.';

  @override
  String get helpBatchQuestion => 'What is batch scan?';

  @override
  String get helpBatchAnswer =>
      'A Premium feature. On the Scan tab, tap “Batch Scan”: codes you read are added to the list at the bottom without opening a result sheet, and saved to your history. When you’re done, tap “Stop Batch”.';

  @override
  String get helpWifiQuestion => 'How do I join Wi‑Fi from a QR code?';

  @override
  String get helpWifiAnswer =>
      'Scan the Wi‑Fi QR code; the result sheet shows the network name and security type (the password is not shown). Tap “Connect to Wi‑Fi” and approve the connection request Android shows. If Wi‑Fi is off, the system panel opens: turn Wi‑Fi on and come back to the app. Some devices don’t support connecting this way; then join the network from your Wi‑Fi settings.';

  @override
  String get helpCreateQuestion => 'How do I create a QR code?';

  @override
  String get helpCreateAnswer =>
      'On the Create tab, pick a type (URL, text, Wi‑Fi, email, phone, SMS, contact card) and fill in the fields; the preview updates as you type. With Premium you can change the QR color and add a logo in the middle.';

  @override
  String get helpSaveShareQuestion =>
      'How do I save or share a QR code I created?';

  @override
  String get helpSaveShareAnswer =>
      'Below the preview, “Save to gallery” saves the image to your photos and “Share” sends it to another app. Use “Add to History” to keep the code in your history too.';

  @override
  String get helpHistoryQuestion => 'How do I search or export my history?';

  @override
  String get helpHistoryAnswer =>
      'On the History tab, type in the box at the top to search, and use All, Scanned and Created to filter. Use an entry’s menu to copy, share or delete it, or swipe it left to delete. With Premium, the download button at the top right shares your history as a CSV file.';

  @override
  String get helpRestoreQuestion => 'How do I restore my Premium purchase?';

  @override
  String get helpRestoreAnswer =>
      'In Settings, tap “Restore Purchase” on the plan card. Play Store on your phone must be signed in with the Google account you bought Premium with. It’s a one-time purchase, so you won’t pay again.';

  @override
  String get premiumMsgStoreUnavailableIos =>
      'The App Store is unavailable right now. Please try again later.';

  @override
  String get premiumMsgNothingToRestoreIos =>
      'No Premium purchase found on this Apple Account.';

  @override
  String get rateAppSubtitleIos => 'Rate us on the App Store';

  @override
  String get storeOpenFailedIos => 'Couldn’t open the App Store.';

  @override
  String get helpRestoreAnswerIos =>
      'In Settings, tap “Restore Purchase” on the plan card. You must be signed in to the App Store with the Apple Account you bought Premium with. It’s a one-time purchase, so you won’t pay again.';

  @override
  String get helpWifiAnswerIos =>
      'Scan the Wi‑Fi QR code; the result sheet shows the network name and security type (the password is not shown). Tap “Connect to Wi‑Fi” and tap “Join” on the request your iPhone shows. If that doesn’t work, join the network from Settings › Wi‑Fi.';
}
