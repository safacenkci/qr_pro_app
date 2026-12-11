// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'QR Kod Okuyucu';

  @override
  String get navScan => 'Tara';

  @override
  String get navGenerate => 'Oluştur';

  @override
  String get navHistory => 'Geçmiş';

  @override
  String get navSettings => 'Ayarlar';

  @override
  String get copy => 'Kopyala';

  @override
  String get copied => 'Kopyalandı';

  @override
  String get share => 'Paylaş';

  @override
  String get close => 'Kapat';

  @override
  String get getPremium => 'Premium Al';

  @override
  String get scanModeSingle => 'Tarama';

  @override
  String scanModeBatch(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Toplu ($countString)';
  }

  @override
  String get torchOn => 'Fener açık';

  @override
  String get torchOff => 'Fener kapalı';

  @override
  String get scanFromGallery => 'Galeriden Tara';

  @override
  String get batchScanStart => 'Toplu Tarama';

  @override
  String get batchScanStop => 'Toplu Durdur';

  @override
  String get batchScanPremiumTitle => 'Toplu Tarama (Premium)';

  @override
  String get batchScanPremiumDescription =>
      'Toplu tarama ile art arda QR kod okuyup listeye ekleyebilirsin.';

  @override
  String get scanNoQrInImage => 'Görselden QR kod bulunamadı.';

  @override
  String get scanQrUnreadable => 'QR kod okunamadı.';

  @override
  String get scanImageUnsupported => 'Görsel tarama desteklenmiyor.';

  @override
  String get wifiConnect => 'Wi‑Fi’ye Bağlan';

  @override
  String get wifiConnectAttempted =>
      'Bağlantı denendi. Bağlandıysa bildirim çubuğunda görürsün.';

  @override
  String get wifiConnectFailed =>
      'Wi‑Fi açılamadı/bağlanılamadı. Panel açıldıysa Wi‑Fi’yi açıp geri dön.';

  @override
  String get wifiShareFailed => 'Wi‑Fi QR paylaşımı başarısız oldu';

  @override
  String get wifiQrShareText => 'Wi‑Fi QR';

  @override
  String get linkOpenFailed => 'Link açılamadı';

  @override
  String get linkInsecureWarning =>
      'Bu bağlantı şifrelenmemiş (http). Kişisel bilgi girmeyin.';

  @override
  String linkRealHost(String host) {
    return 'Açılacak site: $host';
  }

  @override
  String get open => 'Aç';

  @override
  String get batchListTitle => 'Toplu Liste';

  @override
  String get clear => 'Temizle';

  @override
  String get batchListEmpty =>
      'Henüz bir şey eklenmedi. QR kod okutmaya devam et.';

  @override
  String get generateTitle => 'Oluştur';

  @override
  String get generateType => 'Tür';

  @override
  String get generateTypeText => 'Metin';

  @override
  String get generateTypeUrl => 'URL';

  @override
  String get generateTypeWifi => 'Wi‑Fi';

  @override
  String get generateResetCustomization => 'Sadeleştir';

  @override
  String get addToHistory => 'Geçmişe Ekle';

  @override
  String get addedToHistory => 'Geçmişe eklendi';

  @override
  String get generateCustomization => 'Özelleştirme';

  @override
  String get color => 'Renk';

  @override
  String get colorPremiumTitle => 'Renk Değiştirme (Premium)';

  @override
  String get colorPremiumDescription =>
      'QR rengini değiştirmek Premium özellik.';

  @override
  String get addLogo => 'Logo Ekle';

  @override
  String get logoPremiumTitle => 'Logo Ekleme (Premium)';

  @override
  String get logoPremiumDescription =>
      'QR kodun ortasına logo eklemek Premium özellik.';

  @override
  String get pickQrColor => 'QR Rengi Seç';

  @override
  String get savedToGallery => 'Galeriye kaydedildi';

  @override
  String get saveToGalleryFailed => 'Galeriye kaydedilemedi';

  @override
  String get saveFailed => 'Kaydetme başarısız oldu';

  @override
  String get qrShareText => 'QR Kod';

  @override
  String get shareFailed => 'Paylaşma başarısız oldu';

  @override
  String get generateTextLabel => 'Metin';

  @override
  String get generateTextHint => 'Örn. “Merhaba Dünya”';

  @override
  String get generateUrlLabel => 'URL';

  @override
  String get wifiSsidLabel => 'Wi‑Fi Adı';

  @override
  String get wifiPasswordLabel => 'Şifre';

  @override
  String get wifiSecurityLabel => 'Güvenlik';

  @override
  String get wifiAuthWpa3 => 'WPA3‑Kişisel (SAE)';

  @override
  String get wifiAuthNone => 'Şifresiz';

  @override
  String get historyTitle => 'Geçmiş';

  @override
  String get exportCsv => 'CSV İndir';

  @override
  String get exportCsvPremium => 'CSV İndir (Premium)';

  @override
  String get csvShareText => 'QR geçmişim (CSV)';

  @override
  String get exportFailed => 'Dışa aktarma başarısız';

  @override
  String get deleteAll => 'Tümünü Sil';

  @override
  String get historyCleared => 'Tüm geçmiş silindi';

  @override
  String errorWithDetail(String error) {
    return 'Hata: $error';
  }

  @override
  String get historyEmpty => 'Henüz bir geçmiş yok.';

  @override
  String historyItemSubtitle(String type, String date) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'scanned': 'Okutuldu',
      'other': 'Oluşturuldu',
    });
    return '$_temp0 • $date';
  }

  @override
  String get openLink => 'Linki Aç';

  @override
  String get delete => 'Sil';

  @override
  String get deleted => 'Silindi';

  @override
  String get csvPremiumTitle => 'CSV Dışa Aktarma (Premium)';

  @override
  String get csvPremiumDescription =>
      'Geçmişi CSV/Excel olarak indirmek Premium özellik.';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get premiumActive => 'Premium Aktif';

  @override
  String get premiumActiveDescription =>
      'Tüm premium özellikler açık. Teşekkürler!';

  @override
  String get freePlan => 'Ücretsiz Plan';

  @override
  String get freePlanDescription =>
      'Renk, logo, toplu tarama ve CSV dışa aktarma Premium ile açılır.';

  @override
  String get premiumTitle => 'Premium';

  @override
  String get premiumOneTimePayment => 'Tek seferlik ödeme, abonelik yok.';

  @override
  String get restorePurchase => 'Satın Alımı Geri Yükle';

  @override
  String get privacyPolicy => 'Gizlilik Politikası';

  @override
  String get version => 'Sürüm';

  @override
  String get language => 'Dil';

  @override
  String get languageSystem => 'Sistem';

  @override
  String get premiumMsgPurchaseError => 'Satın alma sırasında bir hata oluştu.';

  @override
  String get premiumMsgStoreUnavailable =>
      'Google Play mağazasına şu anda ulaşılamıyor. Lütfen daha sonra tekrar deneyin.';

  @override
  String get premiumMsgPurchaseStartFailed => 'Satın alma başlatılamadı.';

  @override
  String get premiumMsgRestored => 'Premium geri yüklendi.';

  @override
  String get premiumMsgNothingToRestore =>
      'Bu Google hesabında Premium satın alımı bulunamadı.';

  @override
  String get premiumMsgRestoreFailed => 'Geri yükleme başarısız.';

  @override
  String get premiumMsgPaymentPending => 'Ödeme onayı bekleniyor…';

  @override
  String get premiumMsgPurchaseFailed => 'Satın alma tamamlanamadı.';

  @override
  String get premiumMsgPurchaseSuccess => 'Teşekkürler! Premium aktif.';

  @override
  String get premiumMsgVerificationFailed => 'Satın alma doğrulanamadı.';

  @override
  String get generateTypeEmail => 'E-posta';

  @override
  String get generateTypePhone => 'Telefon';

  @override
  String get generateTypeSms => 'SMS';

  @override
  String get generateTypeContact => 'Kişi kartı';

  @override
  String get fieldName => 'Ad soyad';

  @override
  String get fieldPhone => 'Telefon';

  @override
  String get fieldEmail => 'E-posta';

  @override
  String get fieldOrganization => 'Kurum';

  @override
  String get fieldSubject => 'Konu';

  @override
  String get fieldMessage => 'Mesaj';

  @override
  String get phoneHint => '+90 555 123 45 67';

  @override
  String get emailHint => 'ornek@alanadi.com';

  @override
  String get invalidPhone => 'Geçerli bir telefon numarası girin';

  @override
  String get invalidEmail => 'Geçerli bir e-posta adresi girin';

  @override
  String get actionCall => 'Ara';

  @override
  String get actionEmail => 'E-posta yaz';

  @override
  String get actionSms => 'SMS gönder';

  @override
  String get actionNoApp => 'Bunu açabilecek bir uygulama bulunamadı.';

  @override
  String get historySearchHint => 'Geçmişte ara';

  @override
  String get historySearchClear => 'Aramayı temizle';

  @override
  String get historyFilterAll => 'Tümü';

  @override
  String get historyFilterScanned => 'Taranan';

  @override
  String get historyFilterGenerated => 'Oluşturulan';

  @override
  String get historyNoMatches => 'Eşleşen kayıt yok.';

  @override
  String get scanAlignHint => 'QR kodu çerçeveye hizala';

  @override
  String get contentTypeLink => 'Bağlantı';

  @override
  String get scanAgain => 'Yeniden tara';

  @override
  String get saveToGallery => 'Galeriye kaydet';

  @override
  String get historyToday => 'Bugün';

  @override
  String get historyYesterday => 'Dün';

  @override
  String get historyOlder => 'Daha eski';

  @override
  String get historyEmptyHint =>
      'Taradığın ve oluşturduğun QR kodlar burada listelenir.';

  @override
  String get premiumBenefitColor => 'QR kodlarını istediğin renge boya';

  @override
  String get premiumBenefitLogo => 'QR kodun ortasına logo ekle';

  @override
  String get premiumBenefitBatch =>
      'Toplu tarama: art arda okut, listede topla';

  @override
  String get premiumBenefitCsv => 'Geçmişi CSV olarak dışa aktar';

  @override
  String get themeTitle => 'Tema';

  @override
  String get themeSystem => 'Sistem';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';

  @override
  String get themeSheetHint =>
      'Seçimin hemen uygulanır. Sistem, cihazının açık/koyu ayarını izler.';

  @override
  String get settingsSectionAppearance => 'Görünüm';

  @override
  String get settingsSectionSupport => 'Destek';

  @override
  String get settingsSectionAbout => 'Hakkında';

  @override
  String get helpTitle => 'Yardım';

  @override
  String get helpSubtitle => 'Sık sorulan sorular ve tanıtım';

  @override
  String get rateApp => 'Uygulamayı değerlendir';

  @override
  String get rateAppSubtitle => 'Google Play’de puan ver';

  @override
  String get sendFeedback => 'Geri bildirim gönder';

  @override
  String get sendFeedbackSubtitle => 'Öneri ya da sorun için e-posta yaz';

  @override
  String feedbackSubject(String version) {
    return 'QR Kod Okuyucu – geri bildirim (v$version)';
  }

  @override
  String feedbackBodyAppVersion(String version) {
    return 'Uygulama sürümü: $version';
  }

  @override
  String feedbackBodyAndroidVersion(String version) {
    return 'Android sürümü: $version';
  }

  @override
  String feedbackNoMailApp(String email) {
    return 'E-posta uygulaması bulunamadı. Bize şu adresten yazabilirsin: $email';
  }

  @override
  String get storeOpenFailed => 'Google Play açılamadı.';

  @override
  String get onboardingSkip => 'Atla';

  @override
  String get onboardingNext => 'İleri';

  @override
  String get onboardingStart => 'Başla';

  @override
  String onboardingPageIndicator(int current, int total) {
    return 'Sayfa $current / $total';
  }

  @override
  String get onboardingScanTitle => 'Saniyeler içinde tara';

  @override
  String get onboardingScanBody =>
      'Kamerayı QR koda tut, gerisini uygulama halletsin. Ekran görüntüsündeki kodları galeriden tara; Premium’la toplu taramada art arda okut.';

  @override
  String get onboardingCreateTitle => 'Kendi QR kodunu oluştur';

  @override
  String get onboardingCreateBody =>
      'URL, metin, Wi‑Fi, e-posta, telefon, SMS ya da kişi kartı için QR kod oluştur. Galeriye kaydet ya da tek dokunuşla paylaş.';

  @override
  String get onboardingHistoryTitle => 'Geçmişin elinin altında';

  @override
  String get onboardingHistoryBody =>
      'Taradığın kodlar geçmişe kendiliğinden kaydedilir, oluşturduklarını da ekleyebilirsin. Ara, türe göre süz; Premium’la CSV olarak dışa aktar.';

  @override
  String get onboardingPrivateTitle => 'Gizli ve sade';

  @override
  String get onboardingPrivateBody =>
      'Hesap yok, giriş yok. Geçmişin cihazında saklanır; uygulama taradığın ve oluşturduğun kodları hiçbir sunucuya göndermez.';

  @override
  String get helpFaqTitle => 'Sık sorulan sorular';

  @override
  String get helpShowWalkthrough => 'Tanıtımı yeniden göster';

  @override
  String get helpScanQuestion => 'QR kodu nasıl taratırım?';

  @override
  String get helpScanAnswer =>
      'Tara sekmesini aç ve kamerayı QR koda tut; kodu çerçeveye hizala. İlk seferde kamera izni istenir. Kod okununca içeriği bir sayfada açılır ve geçmişe kaydedilir. Karanlıkta sağ üstteki fener düğmesini kullan.';

  @override
  String get helpGalleryQuestion => 'Galerideki bir görselden nasıl taratırım?';

  @override
  String get helpGalleryAnswer =>
      'Tara sekmesinde “Galeriden Tara”ya dokun ve QR kod içeren bir görsel (ör. ekran görüntüsü) seç. Görselde kod bulunamazsa uyarı görürsün.';

  @override
  String get helpBatchQuestion => 'Toplu tarama nedir?';

  @override
  String get helpBatchAnswer =>
      'Premium özelliği. Tara sekmesinde “Toplu Tarama”ya dokun: okuttuğun kodlar sonuç sayfası açılmadan alttaki listeye eklenir ve geçmişe kaydedilir. Bitirince “Toplu Durdur”a dokun.';

  @override
  String get helpWifiQuestion => 'QR koddan Wi‑Fi’ye nasıl bağlanırım?';

  @override
  String get helpWifiAnswer =>
      'Wi‑Fi QR kodunu tara; sonuç sayfasında ağ adı ve güvenlik türü görünür (parola gösterilmez). “Wi‑Fi’ye Bağlan”a dokun ve Android’in gösterdiği bağlantı isteğini onayla. Wi‑Fi kapalıysa sistem paneli açılır: Wi‑Fi’yi açıp uygulamaya dön. Bazı cihazlar bu yolla bağlanmayı desteklemez; o zaman ağa Wi‑Fi ayarlarından bağlan.';

  @override
  String get helpCreateQuestion => 'Nasıl QR kod oluştururum?';

  @override
  String get helpCreateAnswer =>
      'Oluştur sekmesinde türü seç (URL, metin, Wi‑Fi, e-posta, telefon, SMS, kişi kartı) ve alanları doldur; önizleme yazdıkça güncellenir. Premium’la QR’ın rengini değiştirip ortasına logo ekleyebilirsin.';

  @override
  String get helpSaveShareQuestion =>
      'Oluşturduğum QR’ı nasıl kaydeder ya da paylaşırım?';

  @override
  String get helpSaveShareAnswer =>
      'Önizlemenin altındaki “Galeriye kaydet” görseli fotoğraflarına kaydeder, “Paylaş” başka bir uygulamaya gönderir. “Geçmişe Ekle” ile kodu geçmişine de ekleyebilirsin.';

  @override
  String get helpHistoryQuestion => 'Geçmişte nasıl arar ya da dışa aktarırım?';

  @override
  String get helpHistoryAnswer =>
      'Geçmiş sekmesinde üstteki kutuya yazarak ara; Tümü, Taranan ve Oluşturulan ile süz. Bir kaydın menüsünden kopyala, paylaş ya da sil; kaydı sola kaydırarak da silebilirsin. Premium’la sağ üstteki indirme düğmesi geçmişi CSV dosyası olarak paylaşır.';

  @override
  String get helpRestoreQuestion =>
      'Premium satın alımımı nasıl geri yüklerim?';

  @override
  String get helpRestoreAnswer =>
      'Ayarlar’daki plan kartında “Satın Alımı Geri Yükle”ye dokun. Telefonda, Premium’u aldığın Google hesabıyla Play Store’a giriş yapmış olman gerekir. Satın alım tek seferliktir; yeniden ödeme yapmazsın.';

  @override
  String get premiumMsgStoreUnavailableIos =>
      'App Store’a şu anda ulaşılamıyor. Lütfen daha sonra tekrar deneyin.';

  @override
  String get premiumMsgNothingToRestoreIos =>
      'Bu Apple hesabında Premium satın alımı bulunamadı.';

  @override
  String get rateAppSubtitleIos => 'App Store’da puan ver';

  @override
  String get storeOpenFailedIos => 'App Store açılamadı.';

  @override
  String get helpRestoreAnswerIos =>
      'Ayarlar’daki plan kartında “Satın Alımı Geri Yükle”ye dokun. Premium’u aldığın Apple hesabıyla App Store’a giriş yapmış olman gerekir. Satın alım tek seferliktir; yeniden ödeme yapmazsın.';

  @override
  String get helpWifiAnswerIos =>
      'Wi‑Fi QR kodunu tara; sonuç sayfasında ağ adı ve güvenlik türü görünür (parola gösterilmez). “Wi‑Fi’ye Bağlan”a dokun ve iPhone’un gösterdiği “Katıl” isteğini onayla. Bağlanılamazsa ağa Ayarlar › Wi‑Fi’den bağlan.';
}
