// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// Uygulama adı (görev değiştiricide görünen başlık).
  ///
  /// In tr, this message translates to:
  /// **'QR Kod Okuyucu'**
  String get appTitle;

  /// Alt gezinme çubuğu: tarama sekmesi.
  ///
  /// In tr, this message translates to:
  /// **'Tara'**
  String get navScan;

  /// Alt gezinme çubuğu: QR oluşturma sekmesi.
  ///
  /// In tr, this message translates to:
  /// **'Oluştur'**
  String get navGenerate;

  /// Alt gezinme çubuğu: geçmiş sekmesi.
  ///
  /// In tr, this message translates to:
  /// **'Geçmiş'**
  String get navHistory;

  /// Alt gezinme çubuğu: ayarlar sekmesi.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get navSettings;

  /// Değeri panoya kopyalama düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Kopyala'**
  String get copy;

  /// Panoya kopyalandıktan sonraki bildirim.
  ///
  /// In tr, this message translates to:
  /// **'Kopyalandı'**
  String get copied;

  /// Paylaşma düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Paylaş'**
  String get share;

  /// Diyaloğu kapatma düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Kapat'**
  String get close;

  /// Premium tanıtım diyaloğundaki satın alma düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Premium Al'**
  String get getPremium;

  /// Kamera ekranındaki mod etiketi: tekli tarama.
  ///
  /// In tr, this message translates to:
  /// **'Tarama'**
  String get scanModeSingle;

  /// Kamera ekranındaki mod etiketi: toplu tarama ve listedeki kod sayısı.
  ///
  /// In tr, this message translates to:
  /// **'Toplu ({count})'**
  String scanModeBatch(int count);

  /// Fener düğmesinin ipucu: fener açıkken.
  ///
  /// In tr, this message translates to:
  /// **'Fener açık'**
  String get torchOn;

  /// Fener düğmesinin ipucu: fener kapalıyken.
  ///
  /// In tr, this message translates to:
  /// **'Fener kapalı'**
  String get torchOff;

  /// Galeriden görsel seçip QR okuma düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Galeriden Tara'**
  String get scanFromGallery;

  /// Toplu tarama modunu başlatan düğme.
  ///
  /// In tr, this message translates to:
  /// **'Toplu Tarama'**
  String get batchScanStart;

  /// Toplu tarama modunu durduran düğme.
  ///
  /// In tr, this message translates to:
  /// **'Toplu Durdur'**
  String get batchScanStop;

  /// Toplu tarama için Premium diyaloğunun başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Toplu Tarama (Premium)'**
  String get batchScanPremiumTitle;

  /// Toplu tarama için Premium diyaloğunun açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Toplu tarama ile art arda QR kod okuyup listeye ekleyebilirsin.'**
  String get batchScanPremiumDescription;

  /// Galeriden seçilen görselde QR kod yoksa.
  ///
  /// In tr, this message translates to:
  /// **'Görselden QR kod bulunamadı.'**
  String get scanNoQrInImage;

  /// QR bulundu ama içeriği okunamadıysa.
  ///
  /// In tr, this message translates to:
  /// **'QR kod okunamadı.'**
  String get scanQrUnreadable;

  /// Cihaz görselden tarama yapamıyorsa.
  ///
  /// In tr, this message translates to:
  /// **'Görsel tarama desteklenmiyor.'**
  String get scanImageUnsupported;

  /// Wi‑Fi QR kodundaki ağa bağlanma düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Wi‑Fi’ye Bağlan'**
  String get wifiConnect;

  /// Wi‑Fi bağlantısı başlatıldıktan sonraki bildirim.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı denendi. Bağlandıysa bildirim çubuğunda görürsün.'**
  String get wifiConnectAttempted;

  /// Wi‑Fi bağlantısı başarısız olduğunda.
  ///
  /// In tr, this message translates to:
  /// **'Wi‑Fi açılamadı/bağlanılamadı. Panel açıldıysa Wi‑Fi’yi açıp geri dön.'**
  String get wifiConnectFailed;

  /// Wi‑Fi QR görseli paylaşılamadığında.
  ///
  /// In tr, this message translates to:
  /// **'Wi‑Fi QR paylaşımı başarısız oldu'**
  String get wifiShareFailed;

  /// Wi‑Fi QR görseli paylaşılırken eklenen metin.
  ///
  /// In tr, this message translates to:
  /// **'Wi‑Fi QR'**
  String get wifiQrShareText;

  /// Bağlantı tarayıcıda açılamadığında.
  ///
  /// In tr, this message translates to:
  /// **'Link açılamadı'**
  String get linkOpenFailed;

  /// Taranan http bağlantısının altında gösterilen hafif uyarı.
  ///
  /// In tr, this message translates to:
  /// **'Bu bağlantı şifrelenmemiş (http). Kişisel bilgi girmeyin.'**
  String get linkInsecureWarning;

  /// Adreste kullanıcı bilgisi (@) olduğunda bağlantının gerçekten açacağı site.
  ///
  /// In tr, this message translates to:
  /// **'Açılacak site: {host}'**
  String linkRealHost(String host);

  /// Bağlantıyı tarayıcıda açma düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Aç'**
  String get open;

  /// Toplu taramada okunan kodların listesi başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Toplu Liste'**
  String get batchListTitle;

  /// Toplu listeyi temizleme düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Temizle'**
  String get clear;

  /// Toplu liste boşken.
  ///
  /// In tr, this message translates to:
  /// **'Henüz bir şey eklenmedi. QR kod okutmaya devam et.'**
  String get batchListEmpty;

  /// QR oluşturma ekranının başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Oluştur'**
  String get generateTitle;

  /// QR içerik türü seçiminin başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Tür'**
  String get generateType;

  /// İçerik türü: düz metin.
  ///
  /// In tr, this message translates to:
  /// **'Metin'**
  String get generateTypeText;

  /// İçerik türü: web adresi.
  ///
  /// In tr, this message translates to:
  /// **'URL'**
  String get generateTypeUrl;

  /// İçerik türü: Wi‑Fi ağı.
  ///
  /// In tr, this message translates to:
  /// **'Wi‑Fi'**
  String get generateTypeWifi;

  /// Renk ve logoyu kaldıran düğmenin ipucu.
  ///
  /// In tr, this message translates to:
  /// **'Sadeleştir'**
  String get generateResetCustomization;

  /// Oluşturulan QR'ı geçmişe ekleme düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Geçmişe Ekle'**
  String get addToHistory;

  /// QR geçmişe eklendikten sonraki bildirim.
  ///
  /// In tr, this message translates to:
  /// **'Geçmişe eklendi'**
  String get addedToHistory;

  /// Renk ve logo seçeneklerinin başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Özelleştirme'**
  String get generateCustomization;

  /// QR rengini seçme düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Renk'**
  String get color;

  /// Renk seçimi için Premium diyaloğunun başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Renk Değiştirme (Premium)'**
  String get colorPremiumTitle;

  /// Renk seçimi için Premium diyaloğunun açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'QR rengini değiştirmek Premium özellik.'**
  String get colorPremiumDescription;

  /// QR ortasına logo ekleme düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Logo Ekle'**
  String get addLogo;

  /// Logo ekleme için Premium diyaloğunun başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Logo Ekleme (Premium)'**
  String get logoPremiumTitle;

  /// Logo ekleme için Premium diyaloğunun açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'QR kodun ortasına logo eklemek Premium özellik.'**
  String get logoPremiumDescription;

  /// Renk seçme diyaloğunun başlığı.
  ///
  /// In tr, this message translates to:
  /// **'QR Rengi Seç'**
  String get pickQrColor;

  /// QR görseli galeriye kaydedildiğinde.
  ///
  /// In tr, this message translates to:
  /// **'Galeriye kaydedildi'**
  String get savedToGallery;

  /// QR görseli galeriye kaydedilemediğinde.
  ///
  /// In tr, this message translates to:
  /// **'Galeriye kaydedilemedi'**
  String get saveToGalleryFailed;

  /// Kaydetme sırasında beklenmeyen hata.
  ///
  /// In tr, this message translates to:
  /// **'Kaydetme başarısız oldu'**
  String get saveFailed;

  /// QR görseli paylaşılırken eklenen metin.
  ///
  /// In tr, this message translates to:
  /// **'QR Kod'**
  String get qrShareText;

  /// Paylaşma sırasında hata.
  ///
  /// In tr, this message translates to:
  /// **'Paylaşma başarısız oldu'**
  String get shareFailed;

  /// Metin alanının etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Metin'**
  String get generateTextLabel;

  /// Metin alanının örnek ipucu.
  ///
  /// In tr, this message translates to:
  /// **'Örn. “Merhaba Dünya”'**
  String get generateTextHint;

  /// Web adresi alanının etiketi.
  ///
  /// In tr, this message translates to:
  /// **'URL'**
  String get generateUrlLabel;

  /// Wi‑Fi ağ adı (SSID) alanının etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Wi‑Fi Adı'**
  String get wifiSsidLabel;

  /// Wi‑Fi şifresi alanının etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Şifre'**
  String get wifiPasswordLabel;

  /// Wi‑Fi güvenlik türü seçiminin etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Güvenlik'**
  String get wifiSecurityLabel;

  /// Wi‑Fi güvenlik türü: WPA3 Personal.
  ///
  /// In tr, this message translates to:
  /// **'WPA3‑Kişisel (SAE)'**
  String get wifiAuthWpa3;

  /// Wi‑Fi güvenlik türü: açık ağ, şifre yok.
  ///
  /// In tr, this message translates to:
  /// **'Şifresiz'**
  String get wifiAuthNone;

  /// Geçmiş ekranının başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Geçmiş'**
  String get historyTitle;

  /// Geçmişi CSV olarak dışa aktarma düğmesinin ipucu.
  ///
  /// In tr, this message translates to:
  /// **'CSV İndir'**
  String get exportCsv;

  /// Ücretsiz planda CSV dışa aktarma düğmesinin ipucu.
  ///
  /// In tr, this message translates to:
  /// **'CSV İndir (Premium)'**
  String get exportCsvPremium;

  /// CSV dosyası paylaşılırken eklenen metin.
  ///
  /// In tr, this message translates to:
  /// **'QR geçmişim (CSV)'**
  String get csvShareText;

  /// CSV dışa aktarılamadığında.
  ///
  /// In tr, this message translates to:
  /// **'Dışa aktarma başarısız'**
  String get exportFailed;

  /// Bütün geçmişi silme menü öğesi.
  ///
  /// In tr, this message translates to:
  /// **'Tümünü Sil'**
  String get deleteAll;

  /// Bütün geçmiş silindikten sonraki bildirim.
  ///
  /// In tr, this message translates to:
  /// **'Tüm geçmiş silindi'**
  String get historyCleared;

  /// Geçmiş yüklenemediğinde gösterilen hata.
  ///
  /// In tr, this message translates to:
  /// **'Hata: {error}'**
  String errorWithDetail(String error);

  /// Geçmiş boşken.
  ///
  /// In tr, this message translates to:
  /// **'Henüz bir geçmiş yok.'**
  String get historyEmpty;

  /// Geçmiş öğesinin alt satırı: kaydın türü (scanned = taranan, generated = oluşturulan) ve tarihi.
  ///
  /// In tr, this message translates to:
  /// **'{type, select, scanned{Okutuldu} other{Oluşturuldu}} • {date}'**
  String historyItemSubtitle(String type, String date);

  /// Geçmiş öğesindeki bağlantıyı açma menü öğesi.
  ///
  /// In tr, this message translates to:
  /// **'Linki Aç'**
  String get openLink;

  /// Geçmiş öğesini silme menü öğesi.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get delete;

  /// Geçmiş öğesi silindikten sonraki bildirim.
  ///
  /// In tr, this message translates to:
  /// **'Silindi'**
  String get deleted;

  /// CSV dışa aktarma için Premium diyaloğunun başlığı.
  ///
  /// In tr, this message translates to:
  /// **'CSV Dışa Aktarma (Premium)'**
  String get csvPremiumTitle;

  /// CSV dışa aktarma için Premium diyaloğunun açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Geçmişi CSV/Excel olarak indirmek Premium özellik.'**
  String get csvPremiumDescription;

  /// Ayarlar ekranının başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get settingsTitle;

  /// Premium sahibinin plan başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Premium Aktif'**
  String get premiumActive;

  /// Premium sahibinin plan açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Tüm premium özellikler açık. Teşekkürler!'**
  String get premiumActiveDescription;

  /// Ücretsiz kullanıcının plan başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Ücretsiz Plan'**
  String get freePlan;

  /// Ücretsiz kullanıcının plan açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Renk, logo, toplu tarama ve CSV dışa aktarma Premium ile açılır.'**
  String get freePlanDescription;

  /// Premium satın alma kartının başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Premium'**
  String get premiumTitle;

  /// Premium satın alma kartının açıklaması.
  ///
  /// In tr, this message translates to:
  /// **'Tek seferlik ödeme, abonelik yok.'**
  String get premiumOneTimePayment;

  /// Önceki satın alımı geri yükleme düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Satın Alımı Geri Yükle'**
  String get restorePurchase;

  /// Gizlilik politikasını açan satır.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik Politikası'**
  String get privacyPolicy;

  /// Uygulama sürümü satırı.
  ///
  /// In tr, this message translates to:
  /// **'Sürüm'**
  String get version;

  /// Dil seçimi satırının ve diyaloğunun başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Dil'**
  String get language;

  /// Dil seçeneği: cihaz dilini kullan.
  ///
  /// In tr, this message translates to:
  /// **'Sistem'**
  String get languageSystem;

  /// Satın alma akışından hata geldiğinde.
  ///
  /// In tr, this message translates to:
  /// **'Satın alma sırasında bir hata oluştu.'**
  String get premiumMsgPurchaseError;

  /// Mağaza ya da ürün bilgisi kullanılamadığında.
  ///
  /// In tr, this message translates to:
  /// **'Google Play mağazasına şu anda ulaşılamıyor. Lütfen daha sonra tekrar deneyin.'**
  String get premiumMsgStoreUnavailable;

  /// Satın alma ekranı açılamadığında.
  ///
  /// In tr, this message translates to:
  /// **'Satın alma başlatılamadı.'**
  String get premiumMsgPurchaseStartFailed;

  /// Geri yükleme başarılı olduğunda.
  ///
  /// In tr, this message translates to:
  /// **'Premium geri yüklendi.'**
  String get premiumMsgRestored;

  /// Geri yüklenecek satın alım bulunamadığında.
  ///
  /// In tr, this message translates to:
  /// **'Bu Google hesabında Premium satın alımı bulunamadı.'**
  String get premiumMsgNothingToRestore;

  /// Geri yükleme sırasında hata.
  ///
  /// In tr, this message translates to:
  /// **'Geri yükleme başarısız.'**
  String get premiumMsgRestoreFailed;

  /// Ödeme beklemede olduğunda.
  ///
  /// In tr, this message translates to:
  /// **'Ödeme onayı bekleniyor…'**
  String get premiumMsgPaymentPending;

  /// Mağaza satın almayı hata ile bitirdiğinde.
  ///
  /// In tr, this message translates to:
  /// **'Satın alma tamamlanamadı.'**
  String get premiumMsgPurchaseFailed;

  /// Satın alma doğrulanıp Premium açıldığında.
  ///
  /// In tr, this message translates to:
  /// **'Teşekkürler! Premium aktif.'**
  String get premiumMsgPurchaseSuccess;

  /// Sunucu satın almayı geçersiz saydığında.
  ///
  /// In tr, this message translates to:
  /// **'Satın alma doğrulanamadı.'**
  String get premiumMsgVerificationFailed;

  /// İçerik türü: e-posta (adres, konu, mesaj).
  ///
  /// In tr, this message translates to:
  /// **'E-posta'**
  String get generateTypeEmail;

  /// İçerik türü: telefon numarası.
  ///
  /// In tr, this message translates to:
  /// **'Telefon'**
  String get generateTypePhone;

  /// İçerik türü: SMS (numara ve mesaj).
  ///
  /// In tr, this message translates to:
  /// **'SMS'**
  String get generateTypeSms;

  /// İçerik türü: kişi kartı (ad, telefon, e-posta, kurum).
  ///
  /// In tr, this message translates to:
  /// **'Kişi kartı'**
  String get generateTypeContact;

  /// Kişi kartındaki ad alanı (oluşturma formu ve tarama sonucu).
  ///
  /// In tr, this message translates to:
  /// **'Ad soyad'**
  String get fieldName;

  /// Telefon numarası alanı (oluşturma formu ve tarama sonucu).
  ///
  /// In tr, this message translates to:
  /// **'Telefon'**
  String get fieldPhone;

  /// E-posta adresi alanı (oluşturma formu ve tarama sonucu).
  ///
  /// In tr, this message translates to:
  /// **'E-posta'**
  String get fieldEmail;

  /// Kişi kartındaki kurum/şirket alanı.
  ///
  /// In tr, this message translates to:
  /// **'Kurum'**
  String get fieldOrganization;

  /// E-posta konusu alanı.
  ///
  /// In tr, this message translates to:
  /// **'Konu'**
  String get fieldSubject;

  /// E-posta gövdesi ya da SMS metni alanı.
  ///
  /// In tr, this message translates to:
  /// **'Mesaj'**
  String get fieldMessage;

  /// Telefon alanındaki örnek numara (ipucu).
  ///
  /// In tr, this message translates to:
  /// **'+90 555 123 45 67'**
  String get phoneHint;

  /// E-posta alanındaki örnek adres (ipucu).
  ///
  /// In tr, this message translates to:
  /// **'ornek@alanadi.com'**
  String get emailHint;

  /// Telefon alanı geçersizken gösterilen hata.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir telefon numarası girin'**
  String get invalidPhone;

  /// E-posta alanı geçersizken gösterilen hata.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir e-posta adresi girin'**
  String get invalidEmail;

  /// Tarama sonucu: telefon numarasını çeviricide açan düğme (arama kullanıcıya kalır).
  ///
  /// In tr, this message translates to:
  /// **'Ara'**
  String get actionCall;

  /// Tarama sonucu: e-posta uygulamasında yeni ileti açan düğme.
  ///
  /// In tr, this message translates to:
  /// **'E-posta yaz'**
  String get actionEmail;

  /// Tarama sonucu: mesajlaşma uygulamasında yeni SMS açan düğme.
  ///
  /// In tr, this message translates to:
  /// **'SMS gönder'**
  String get actionSms;

  /// Telefon, e-posta ya da SMS uygulaması açılamadığında gösterilen bildirim.
  ///
  /// In tr, this message translates to:
  /// **'Bunu açabilecek bir uygulama bulunamadı.'**
  String get actionNoApp;

  /// Geçmiş ekranındaki arama kutusunun ipucu.
  ///
  /// In tr, this message translates to:
  /// **'Geçmişte ara'**
  String get historySearchHint;

  /// Arama kutusunu temizleyen düğmenin ipucu.
  ///
  /// In tr, this message translates to:
  /// **'Aramayı temizle'**
  String get historySearchClear;

  /// Geçmiş süzgeci: tüm kayıtlar.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get historyFilterAll;

  /// Geçmiş süzgeci: yalnızca taranan kayıtlar.
  ///
  /// In tr, this message translates to:
  /// **'Taranan'**
  String get historyFilterScanned;

  /// Geçmiş süzgeci: yalnızca oluşturulan kayıtlar.
  ///
  /// In tr, this message translates to:
  /// **'Oluşturulan'**
  String get historyFilterGenerated;

  /// Arama ya da süzgece uyan kayıt olmadığında gösterilir.
  ///
  /// In tr, this message translates to:
  /// **'Eşleşen kayıt yok.'**
  String get historyNoMatches;

  /// Tarama ekranında kamera çerçevesinin altındaki ipucu.
  ///
  /// In tr, this message translates to:
  /// **'QR kodu çerçeveye hizala'**
  String get scanAlignHint;

  /// İçerik türü adı: web bağlantısı (tarama sonucu başlığı).
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı'**
  String get contentTypeLink;

  /// Tarama sonucu sayfasını kapatıp taramaya dönen metin düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Yeniden tara'**
  String get scanAgain;

  /// Oluştur ekranında QR görselini galeriye kaydeden düğme.
  ///
  /// In tr, this message translates to:
  /// **'Galeriye kaydet'**
  String get saveToGallery;

  /// Geçmiş listesinde bugünkü kayıtların grup başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get historyToday;

  /// Geçmiş listesinde dünkü kayıtların grup başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Dün'**
  String get historyYesterday;

  /// Geçmiş listesinde dünden eski kayıtların grup başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Daha eski'**
  String get historyOlder;

  /// Geçmiş boşken başlığın altındaki açıklama.
  ///
  /// In tr, this message translates to:
  /// **'Taradığın ve oluşturduğun QR kodlar burada listelenir.'**
  String get historyEmptyHint;

  /// Premium fayda listesi: renk.
  ///
  /// In tr, this message translates to:
  /// **'QR kodlarını istediğin renge boya'**
  String get premiumBenefitColor;

  /// Premium fayda listesi: logo.
  ///
  /// In tr, this message translates to:
  /// **'QR kodun ortasına logo ekle'**
  String get premiumBenefitLogo;

  /// Premium fayda listesi: toplu tarama.
  ///
  /// In tr, this message translates to:
  /// **'Toplu tarama: art arda okut, listede topla'**
  String get premiumBenefitBatch;

  /// Premium fayda listesi: CSV dışa aktarma.
  ///
  /// In tr, this message translates to:
  /// **'Geçmişi CSV olarak dışa aktar'**
  String get premiumBenefitCsv;

  /// Ayarlar: tema satırı ve tema seçim sayfasının başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Tema'**
  String get themeTitle;

  /// Tema seçeneği: cihazın açık/koyu ayarını izler.
  ///
  /// In tr, this message translates to:
  /// **'Sistem'**
  String get themeSystem;

  /// Tema seçeneği: açık tema.
  ///
  /// In tr, this message translates to:
  /// **'Açık'**
  String get themeLight;

  /// Tema seçeneği: koyu tema.
  ///
  /// In tr, this message translates to:
  /// **'Koyu'**
  String get themeDark;

  /// Tema seçim sayfasında başlığın altındaki kısa açıklama.
  ///
  /// In tr, this message translates to:
  /// **'Seçimin hemen uygulanır. Sistem, cihazının açık/koyu ayarını izler.'**
  String get themeSheetHint;

  /// Ayarlar bölüm başlığı: tema ve dil.
  ///
  /// In tr, this message translates to:
  /// **'Görünüm'**
  String get settingsSectionAppearance;

  /// Ayarlar bölüm başlığı: yardım, değerlendirme, geri bildirim.
  ///
  /// In tr, this message translates to:
  /// **'Destek'**
  String get settingsSectionSupport;

  /// Ayarlar bölüm başlığı: gizlilik politikası ve sürüm.
  ///
  /// In tr, this message translates to:
  /// **'Hakkında'**
  String get settingsSectionAbout;

  /// Ayarlar satırı ve Yardım sayfasının başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Yardım'**
  String get helpTitle;

  /// Ayarlar: Yardım satırının alt yazısı.
  ///
  /// In tr, this message translates to:
  /// **'Sık sorulan sorular ve tanıtım'**
  String get helpSubtitle;

  /// Ayarlar satırı: Google Play sayfasını açar.
  ///
  /// In tr, this message translates to:
  /// **'Uygulamayı değerlendir'**
  String get rateApp;

  /// Ayarlar: değerlendir satırının alt yazısı.
  ///
  /// In tr, this message translates to:
  /// **'Google Play’de puan ver'**
  String get rateAppSubtitle;

  /// Ayarlar satırı: geri bildirim e-postası açar.
  ///
  /// In tr, this message translates to:
  /// **'Geri bildirim gönder'**
  String get sendFeedback;

  /// Ayarlar: geri bildirim satırının alt yazısı.
  ///
  /// In tr, this message translates to:
  /// **'Öneri ya da sorun için e-posta yaz'**
  String get sendFeedbackSubtitle;

  /// Geri bildirim e-postasının konusu; version: uygulama sürümü (ör. 1.2.0).
  ///
  /// In tr, this message translates to:
  /// **'QR Kod Okuyucu – geri bildirim (v{version})'**
  String feedbackSubject(String version);

  /// Geri bildirim e-postası gövdesindeki sürüm satırı; version: ör. 1.2.0 (6).
  ///
  /// In tr, this message translates to:
  /// **'Uygulama sürümü: {version}'**
  String feedbackBodyAppVersion(String version);

  /// Geri bildirim e-postası gövdesindeki Android sürümü satırı; version: ör. 14 (API 34).
  ///
  /// In tr, this message translates to:
  /// **'Android sürümü: {version}'**
  String feedbackBodyAndroidVersion(String version);

  /// E-posta uygulaması yoksa gösterilen bildirim; email: destek adresi (yanında Kopyala düğmesi).
  ///
  /// In tr, this message translates to:
  /// **'E-posta uygulaması bulunamadı. Bize şu adresten yazabilirsin: {email}'**
  String feedbackNoMailApp(String email);

  /// Değerlendir: mağaza sayfası açılamadı.
  ///
  /// In tr, this message translates to:
  /// **'Google Play açılamadı.'**
  String get storeOpenFailed;

  /// Tanıtım: sağ üstteki atla düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Atla'**
  String get onboardingSkip;

  /// Tanıtım: sonraki sayfa düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'İleri'**
  String get onboardingNext;

  /// Tanıtım: son sayfadaki bitir düğmesi.
  ///
  /// In tr, this message translates to:
  /// **'Başla'**
  String get onboardingStart;

  /// Tanıtım: sayfa noktalarının ekran okuyucu etiketi.
  ///
  /// In tr, this message translates to:
  /// **'Sayfa {current} / {total}'**
  String onboardingPageIndicator(int current, int total);

  /// Tanıtım 1. sayfa başlığı: tarama.
  ///
  /// In tr, this message translates to:
  /// **'Saniyeler içinde tara'**
  String get onboardingScanTitle;

  /// Tanıtım 1. sayfa metni: kamera, galeriden tarama, toplu tarama.
  ///
  /// In tr, this message translates to:
  /// **'Kamerayı QR koda tut, gerisini uygulama halletsin. Ekran görüntüsündeki kodları galeriden tara; Premium’la toplu taramada art arda okut.'**
  String get onboardingScanBody;

  /// Tanıtım 2. sayfa başlığı: oluşturma.
  ///
  /// In tr, this message translates to:
  /// **'Kendi QR kodunu oluştur'**
  String get onboardingCreateTitle;

  /// Tanıtım 2. sayfa metni: QR türleri, kaydet ve paylaş.
  ///
  /// In tr, this message translates to:
  /// **'URL, metin, Wi‑Fi, e-posta, telefon, SMS ya da kişi kartı için QR kod oluştur. Galeriye kaydet ya da tek dokunuşla paylaş.'**
  String get onboardingCreateBody;

  /// Tanıtım 3. sayfa başlığı: geçmiş.
  ///
  /// In tr, this message translates to:
  /// **'Geçmişin elinin altında'**
  String get onboardingHistoryTitle;

  /// Tanıtım 3. sayfa metni: arama, süzme, dışa aktarma.
  ///
  /// In tr, this message translates to:
  /// **'Taradığın kodlar geçmişe kendiliğinden kaydedilir, oluşturduklarını da ekleyebilirsin. Ara, türe göre süz; Premium’la CSV olarak dışa aktar.'**
  String get onboardingHistoryBody;

  /// Tanıtım 4. sayfa başlığı: gizlilik.
  ///
  /// In tr, this message translates to:
  /// **'Gizli ve sade'**
  String get onboardingPrivateTitle;

  /// Tanıtım 4. sayfa metni: veriler cihazda, hesap yok.
  ///
  /// In tr, this message translates to:
  /// **'Hesap yok, giriş yok. Geçmişin cihazında saklanır; uygulama taradığın ve oluşturduğun kodları hiçbir sunucuya göndermez.'**
  String get onboardingPrivateBody;

  /// Yardım sayfası: SSS bölüm başlığı.
  ///
  /// In tr, this message translates to:
  /// **'Sık sorulan sorular'**
  String get helpFaqTitle;

  /// Yardım sayfası: tanıtımı açan düğme.
  ///
  /// In tr, this message translates to:
  /// **'Tanıtımı yeniden göster'**
  String get helpShowWalkthrough;

  /// SSS sorusu: tarama.
  ///
  /// In tr, this message translates to:
  /// **'QR kodu nasıl taratırım?'**
  String get helpScanQuestion;

  /// SSS cevabı: tarama.
  ///
  /// In tr, this message translates to:
  /// **'Tara sekmesini aç ve kamerayı QR koda tut; kodu çerçeveye hizala. İlk seferde kamera izni istenir. Kod okununca içeriği bir sayfada açılır ve geçmişe kaydedilir. Karanlıkta sağ üstteki fener düğmesini kullan.'**
  String get helpScanAnswer;

  /// SSS sorusu: galeriden tarama.
  ///
  /// In tr, this message translates to:
  /// **'Galerideki bir görselden nasıl taratırım?'**
  String get helpGalleryQuestion;

  /// SSS cevabı: galeriden tarama.
  ///
  /// In tr, this message translates to:
  /// **'Tara sekmesinde “Galeriden Tara”ya dokun ve QR kod içeren bir görsel (ör. ekran görüntüsü) seç. Görselde kod bulunamazsa uyarı görürsün.'**
  String get helpGalleryAnswer;

  /// SSS sorusu: toplu tarama.
  ///
  /// In tr, this message translates to:
  /// **'Toplu tarama nedir?'**
  String get helpBatchQuestion;

  /// SSS cevabı: toplu tarama.
  ///
  /// In tr, this message translates to:
  /// **'Premium özelliği. Tara sekmesinde “Toplu Tarama”ya dokun: okuttuğun kodlar sonuç sayfası açılmadan alttaki listeye eklenir ve geçmişe kaydedilir. Bitirince “Toplu Durdur”a dokun.'**
  String get helpBatchAnswer;

  /// SSS sorusu: Wi-Fi QR ile bağlanma.
  ///
  /// In tr, this message translates to:
  /// **'QR koddan Wi‑Fi’ye nasıl bağlanırım?'**
  String get helpWifiQuestion;

  /// SSS cevabı: Wi-Fi QR ile bağlanma.
  ///
  /// In tr, this message translates to:
  /// **'Wi‑Fi QR kodunu tara; sonuç sayfasında ağ adı ve güvenlik türü görünür (parola gösterilmez). “Wi‑Fi’ye Bağlan”a dokun ve Android’in gösterdiği bağlantı isteğini onayla. Wi‑Fi kapalıysa sistem paneli açılır: Wi‑Fi’yi açıp uygulamaya dön. Bazı cihazlar bu yolla bağlanmayı desteklemez; o zaman ağa Wi‑Fi ayarlarından bağlan.'**
  String get helpWifiAnswer;

  /// SSS sorusu: QR oluşturma.
  ///
  /// In tr, this message translates to:
  /// **'Nasıl QR kod oluştururum?'**
  String get helpCreateQuestion;

  /// SSS cevabı: QR oluşturma.
  ///
  /// In tr, this message translates to:
  /// **'Oluştur sekmesinde türü seç (URL, metin, Wi‑Fi, e-posta, telefon, SMS, kişi kartı) ve alanları doldur; önizleme yazdıkça güncellenir. Premium’la QR’ın rengini değiştirip ortasına logo ekleyebilirsin.'**
  String get helpCreateAnswer;

  /// SSS sorusu: kaydetme ve paylaşma.
  ///
  /// In tr, this message translates to:
  /// **'Oluşturduğum QR’ı nasıl kaydeder ya da paylaşırım?'**
  String get helpSaveShareQuestion;

  /// SSS cevabı: kaydetme ve paylaşma.
  ///
  /// In tr, this message translates to:
  /// **'Önizlemenin altındaki “Galeriye kaydet” görseli fotoğraflarına kaydeder, “Paylaş” başka bir uygulamaya gönderir. “Geçmişe Ekle” ile kodu geçmişine de ekleyebilirsin.'**
  String get helpSaveShareAnswer;

  /// SSS sorusu: geçmişte arama ve dışa aktarma.
  ///
  /// In tr, this message translates to:
  /// **'Geçmişte nasıl arar ya da dışa aktarırım?'**
  String get helpHistoryQuestion;

  /// SSS cevabı: geçmişte arama ve dışa aktarma.
  ///
  /// In tr, this message translates to:
  /// **'Geçmiş sekmesinde üstteki kutuya yazarak ara; Tümü, Taranan ve Oluşturulan ile süz. Bir kaydın menüsünden kopyala, paylaş ya da sil; kaydı sola kaydırarak da silebilirsin. Premium’la sağ üstteki indirme düğmesi geçmişi CSV dosyası olarak paylaşır.'**
  String get helpHistoryAnswer;

  /// SSS sorusu: satın alımı geri yükleme.
  ///
  /// In tr, this message translates to:
  /// **'Premium satın alımımı nasıl geri yüklerim?'**
  String get helpRestoreQuestion;

  /// SSS cevabı: satın alımı geri yükleme.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar’daki plan kartında “Satın Alımı Geri Yükle”ye dokun. Telefonda, Premium’u aldığın Google hesabıyla Play Store’a giriş yapmış olman gerekir. Satın alım tek seferliktir; yeniden ödeme yapmazsın.'**
  String get helpRestoreAnswer;

  /// iOS: mağaza ya da ürün bilgisi kullanılamadığında.
  ///
  /// In tr, this message translates to:
  /// **'App Store’a şu anda ulaşılamıyor. Lütfen daha sonra tekrar deneyin.'**
  String get premiumMsgStoreUnavailableIos;

  /// iOS: geri yüklenecek satın alım bulunamadığında.
  ///
  /// In tr, this message translates to:
  /// **'Bu Apple hesabında Premium satın alımı bulunamadı.'**
  String get premiumMsgNothingToRestoreIos;

  /// iOS: değerlendir satırının alt yazısı.
  ///
  /// In tr, this message translates to:
  /// **'App Store’da puan ver'**
  String get rateAppSubtitleIos;

  /// iOS: mağaza sayfası açılamadı.
  ///
  /// In tr, this message translates to:
  /// **'App Store açılamadı.'**
  String get storeOpenFailedIos;

  /// iOS SSS cevabı: satın alımı geri yükleme.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar’daki plan kartında “Satın Alımı Geri Yükle”ye dokun. Premium’u aldığın Apple hesabıyla App Store’a giriş yapmış olman gerekir. Satın alım tek seferliktir; yeniden ödeme yapmazsın.'**
  String get helpRestoreAnswerIos;

  /// iOS SSS cevabı: Wi‑Fi'ye bağlanma.
  ///
  /// In tr, this message translates to:
  /// **'Wi‑Fi QR kodunu tara; sonuç sayfasında ağ adı ve güvenlik türü görünür (parola gösterilmez). “Wi‑Fi’ye Bağlan”a dokun ve iPhone’un gösterdiği “Katıl” isteğini onayla. Bağlanılamazsa ağa Ayarlar › Wi‑Fi’den bağlan.'**
  String get helpWifiAnswerIos;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
