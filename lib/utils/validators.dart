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
}
