import 'safe_url.dart';

class Validators {
  /// "Aç" düğmesinin gösterileceği, açılması güvenli (http/https) bağlantı mı.
  /// Şemasız "www.example.com" / "example.com/path" biçimleri de kabul edilir.
  static bool looksLikeUrl(String value) {
    final v = value.trim();
    if (v.isEmpty) return false;
    if (v.toUpperCase().startsWith('WIFI:')) return false;
    return SafeUrl.parse(v) != null;
  }

  // Alan uzunluk sınırları: hem oluşturma formunda (TextField.maxLength) hem
  // taranan QR'ın ayrıştırılmasında (bkz. QrContent) kullanılır.
  static const maxPhoneLength = 32;
  static const maxEmailLength = 254;
  static const maxNameLength = 200;
  static const maxSubjectLength = 200;
  static const maxMessageLength = 1000;

  static final _phoneChars = RegExp(r'^\+?[0-9 ()\-]+$');
  static final _nonDigit = RegExp(r'[^0-9]');

  /// Telefon numarası: yalnızca rakam, boşluk, "-", "(", ")" ve baştaki "+".
  /// 3–20 rakam. "*" ve "#" bilerek yok: tel: bağlantısındaki USSD kodları
  /// (ör. "*#06#") çevirici açılır açılmaz işlem başlatabilir.
  static bool isValidPhone(String value) {
    final v = value.trim();
    if (v.isEmpty || v.length > maxPhoneLength) return false;
    if (!_phoneChars.hasMatch(v)) return false;
    final digits = v.replaceAll(_nonDigit, '').length;
    return digits >= 3 && digits <= 20;
  }

  /// Geçerli bir numarayı çevrilecek biçime indirger: baştaki "+" ve rakamlar.
  static String normalizePhone(String value) {
    final v = value.trim();
    final digits = v.replaceAll(_nonDigit, '');
    return v.startsWith('+') ? '+$digits' : digits;
  }

  // Basit biçim: yerel@alan.uzantı, yalnızca ASCII. "%" yerel kısımda yok:
  // mailto: adresinde yüzde kodlaması gibi yorumlanırdı.
  static final _email = RegExp(
    r'^[A-Za-z0-9._+\-]+@[A-Za-z0-9](?:[A-Za-z0-9\-]*[A-Za-z0-9])?'
    r'(?:\.[A-Za-z0-9](?:[A-Za-z0-9\-]*[A-Za-z0-9])?)+$',
  );

  static bool isValidEmail(String value) {
    final v = value.trim();
    if (v.isEmpty || v.length > maxEmailLength) return false;
    final at = v.indexOf('@');
    if (at <= 0 || at > 64) return false;
    return _email.hasMatch(v);
  }
}
