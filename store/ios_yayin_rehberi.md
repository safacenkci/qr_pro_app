# iOS (App Store) Yayın Rehberi

Mac gerekmez: uygulama **Codemagic** ile bulutta derlenir, imzalanır ve
**TestFlight**'a yüklenir. Kod tarafı hazır (bundle ID, iOS satın alma,
App Store metinleri, `codemagic.yaml`).

Sabit bilgiler:

| Alan | Değer |
|---|---|
| Bundle ID | `com.safarahmancenkci.qrpro` |
| Uygulama içi ürün kimliği | `qr_pro_lifetime` (Android ile aynı) |
| Gizlilik politikası | `https://qrpro.safarahmancenkci.com/privacy` |
| Codemagic entegrasyon adı | `QR Pro ASC` (birebir böyle yazılmalı) |
| App Store adı | `QR Pro: QR Kod Okuyucu` ("QR Kod Okuyucu" başkasında) |
| App Store Apple ID | `6845983081` (koda eklendi) |

---

## 0. Hesabın onaylanmasını bekleyin

developer.apple.com → Account'ta adınızın yanında **(Pending)** yazıyorsa
ödeme işleniyor (48 saate kadar). "Welcome to the Apple Developer Program"
maili gelince devam edin.

## 1. Apple Developer: Bundle ID'yi kaydedin

developer.apple.com → **Certificates, Identifiers & Profiles** → **Identifiers** → **+**

1. **App IDs** → **App** → Continue.
2. Description: `QR Kod Okuyucu`
3. Bundle ID: **Explicit** → `com.safarahmancenkci.qrpro`
4. Capabilities listesinde şunları işaretleyin:
   - **Access Wi-Fi Information**
   - **Hotspot**
   - (In-App Purchase zaten açıktır.)
5. Continue → Register.

> Bu iki Wi-Fi yetkisi işaretlenmezse derleme imzalama aşamasında hata verir.

## 2. App Store Connect: Sözleşme, vergi ve banka

appstoreconnect.apple.com → **Business** (veya "Agreements, Tax, and Banking")

1. **Paid Apps** (Ücretli Uygulamalar) sözleşmesini kabul edin.
2. Banka hesabı (IBAN) ve vergi formunu (W-8BEN) doldurun.

> Bu bitmeden uygulama içi satın alma (Premium) çalışmaz. Onayı birkaç gün
> sürebilir; erken başlayın.

## 3. App Store Connect: Uygulamayı oluşturun

**Apps** → **+** → **New App**

- Platform: **iOS**
- Name: `QR Kod Okuyucu` (App Store'da başka uygulama bu adı kullanıyorsa
  kabul edilmez; o zaman örn. `QR Kod Okuyucu – QR Pro`)
- Primary Language: **Turkish**
- Bundle ID: `com.safarahmancenkci.qrpro`
- SKU: `qrpro-ios`
- User Access: Full Access

Oluşturulduktan sonra:

- **Sürüm numarası:** iOS App → *1.0 Prepare for Submission* → **Version**
  alanını `1.2.1` yapın (pubspec.yaml'daki sürümle aynı olmalı; yoksa
  derleme bu sürüme seçilemez) → Save.
- **Pricing and Availability:** **China mainland** işaretini kaldırın (Çin
  için ayrı AIGC beyanı ve güvenlik değerlendirmesi gerekiyor).
- **AB:** Business bölümünde "trader status" beyanı gerekir. Trader
  seçilirse adres, telefon ve e-posta AB App Store'unda herkese açık
  görünür; istenmiyorsa AB ülkeleri listeden çıkarılır.

## 4. App Store Connect: Premium ürününü tanımlayın

Uygulamanın sayfası → **Monetization** → **In-App Purchases** → **+**

- Type: **Non-Consumable** (tüketilmeyen, tek seferlik)
- Reference Name: `Premium (Lifetime)`
- Product ID: `qr_pro_lifetime` (**birebir** böyle; uygulama bu kimliği arar)
- Price: Android'deki fiyatın karşılığı
- Localization (Türkçe ve İngilizce): görünen ad ve kısa açıklama
- Review Information: Premium ekranının bir ekran görüntüsü

> İlk ürün, uygulamanın ilk sürümüyle **birlikte** incelemeye gönderilir
> (5. adımda sürüm sayfasından eklenir).

## 5. App Store Connect: API anahtarı (Codemagic için)

**Users and Access** → **Integrations** → **App Store Connect API** → **Team Keys** → **+**

- Name: `Codemagic`
- Access: **App Manager**
- **.p8 dosyasını indirin**. Yalnızca bir kez indirilebilir, saklayın.
- Sayfadaki **Issuer ID** ve anahtarın **Key ID** değerini not edin.

## 6. Codemagic: Kurulum (codemagic.io)

1. GitHub hesabınızla kaydolun → **Add application** → `safacenkci/qr_pro_app`
   → proje türü **Flutter App** → yapılandırma olarak **codemagic.yaml** seçin.
2. **Team settings** → **Integrations** → **Developer Portal** → **Connect**:
   - API key name: `QR Pro ASC`
   - Issuer ID, Key ID ve .p8 dosyası (5. adımdan)
3. **Team settings** → **Code signing identities**:
   - **iOS certificates** → **Generate certificate** (tür: Apple Distribution).
     Codemagic sertifikayı Apple'da sizin adınıza oluşturur.
   - **iOS provisioning profiles** → **Fetch profiles** →
     `com.safarahmancenkci.qrpro` için **App Store** profilini seçin.
     Listede yoksa: developer.apple.com → **Profiles** → **+** →
     **App Store Connect** → App ID olarak `com.safarahmancenkci.qrpro` →
     az önce oluşturulan sertifika → kaydedin, sonra tekrar Fetch.

## 7. Codemagic: Derleyin ve TestFlight'a yükleyin

Uygulama sayfası → **Start new build** → branch **main** → workflow
**iOS → TestFlight** → Start.

- Derleme yaklaşık 15–25 dakika sürer. Ücretsiz planda ayda 500 dakika var.
- Başarılı olursa derleme App Store Connect → **TestFlight**'ta görünür
  (Apple'ın işlemesi 10–30 dakika).
- Hata olursa derleme günlüğünü Claude'a yapıştırın.

## 8. Test (iPhone'u olan biri)

App Store Connect → **TestFlight** → **External Testing** → yeni grup →
derlemeyi ekleyin → **Public Link**'i açın. İlk dış test için Apple kısa bir
beta incelemesi yapar (genelde 1 gün). Bağlantıyı iPhone'u olan birine
gönderin; TestFlight uygulamasıyla kurar.

Kontrol listesi: QR tarama (kamera), galeriden tarama, QR oluşturma ve
kaydetme, Wi-Fi QR ile bağlanma, Premium satın alma (TestFlight'ta ücret
alınmaz), Ayarlar → Satın Alımı Geri Yükle.

## 9. Mağaza sayfası ve incelemeye gönderme

App Store Connect → uygulama → **iOS App** → **1.2.1** sürümü:

1. **Screenshots**: iPhone 6.9" (1320 × 2868). Android ekran görüntüleri
   kullanılamaz (Android durum çubuğu görünüyor); iOS görüntüleri
   Claude'dan isteyin.
2. **Description**, **Keywords**, **Support URL** (iletişim bilgisi olan bir
   sayfa; gizlilik sayfası e-posta adresini içeriyor), **Promotional Text**.
3. **Build**: TestFlight'taki derlemeyi seçin.
4. **In-App Purchases**: `qr_pro_lifetime` ürününü ekleyin.
5. **App Privacy** (sol menü): Gizlilik politikası adresi. iOS sürümü
   sunucuya veri göndermiyor; reklam ve analiz yok →
   **"Data Not Collected"** (Veri toplanmıyor).
6. **Age Rating**: anketi doldurun (QR uygulaması → 4+).
7. **App Review Information**: iletişim bilgileriniz. Not örneği:
   "Premium tek seferlik bir satın almadır (qr_pro_lifetime); logo ekleme ve
   renk seçimini açar. Giriş/hesap yoktur."
8. **Add for Review** → **Submit to App Review**.

İnceleme genelde 24–48 saat sürer. Ret gelirse mesajı Claude'a yapıştırın.
