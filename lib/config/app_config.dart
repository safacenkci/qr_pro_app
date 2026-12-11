import 'package:flutter/foundation.dart';

/// Uygulama genelindeki sabit yapılandırma.
class AppConfig {
  AppConfig._();

  /// android/app/build.gradle.kts içindeki applicationId ile aynı olmalı.
  static const String packageName = 'com.safarahmancenkci.qrpro';

  /// Satın alma doğrulama ve gizlilik politikası sunucusu.
  static const String apiBaseUrl = 'https://qrpro.safarahmancenkci.com';

  /// Play Console'daki gizlilik politikası alanına da bu adres yazılır.
  static const String privacyPolicyUrl = '$apiBaseUrl/privacy';

  /// Play Console → Ürünler → Uygulama içi ürünler'de tanımlanan
  /// tek seferlik (yönetilen) ürünün kimliği.
  static const String premiumProductId = 'qr_pro_lifetime';

  /// Geri bildirim adresi (gizlilik politikası sayfasında da yazılı).
  static const String supportEmail = 'safacenkci@gmail.com';

  /// Play Store uygulaması açılamazsa değerlendirme için web sayfası.
  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=$packageName';

  /// App Store Connect → Uygulama Bilgileri → "Apple Kimliği" (yalnızca
  /// rakamlar; "QR Pro: QR Kod Okuyucu"). Boşken iOS'ta "Uygulamayı
  /// değerlendir" satırı gizlenir.
  static const String appStoreId = '6845983081';

  /// Bu platformun mağaza sayfası; iOS'ta [appStoreId] boşsa null.
  static String? get storeUrl {
    if (defaultTargetPlatform != TargetPlatform.iOS) return playStoreUrl;
    if (appStoreId.isEmpty) return null;
    return 'https://apps.apple.com/app/id$appStoreId';
  }
}
