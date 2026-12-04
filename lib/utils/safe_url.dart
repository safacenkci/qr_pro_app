/// Taranan QR içeriğinden açılacak bağlantıların güvenlik süzgeci.
///
/// QR içeriği güvenilmez girdidir: `javascript:`, `intent:`, `file:`,
/// `content:`, `data:` gibi şemalar başka uygulamaları tetikleyebilir ya da
/// yerel dosya açabilir. Yalnızca http/https adresleri açılır.
class SafeUrl {
  SafeUrl._();

  static const allowedSchemes = {'http', 'https'};

  static final _domainLike =
      RegExp(r'^[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+([:/?#].*)?$');

  /// Ham metni açılabilir bir http(s) adresine çevirir; güvenli değilse null.
  ///
  /// Şemasız "example.com/yol" biçimine https eklenir. Şema http/https değilse
  /// ya da adreste ana makine (host) yoksa null döner.
  static Uri? parse(String raw) {
    final v = raw.trim();
    if (v.isEmpty) return null;
    final parsed = Uri.tryParse(v);
    final String normalized;
    if (parsed != null && parsed.hasScheme) {
      normalized = v;
    } else if (_domainLike.hasMatch(v)) {
      // "example.com" ya da "www.example.com/yol" gibi şemasız adres.
      normalized = 'https://$v';
    } else {
      return null;
    }
    final uri = Uri.tryParse(normalized);
    if (uri == null) return null;
    if (!allowedSchemes.contains(uri.scheme.toLowerCase())) return null;
    if (uri.host.isEmpty) return null;
    return uri;
  }

  /// Bağlantıyı açmadan önce kullanıcıya gösterilecek hafif uyarılar.
  /// Açılamayan (güvenli olmayan) bağlantılar için null.
  static UrlWarnings? warningsFor(String raw) {
    final uri = parse(raw);
    if (uri == null) return null;
    return UrlWarnings(
      host: uri.host,
      insecure: uri.scheme.toLowerCase() == 'http',
      // "https://bank.com@kotu.site" gibi adreslerde gerçek hedef @'den sonraki
      // ana makinedir; kullanıcı ilk kısmı görüp yanılabilir.
      hasUserInfo: uri.userInfo.isNotEmpty,
    );
  }
}

class UrlWarnings {
  const UrlWarnings({
    required this.host,
    required this.insecure,
    required this.hasUserInfo,
  });

  /// Bağlantının gerçekten açacağı ana makine.
  final String host;

  /// Şifrelenmemiş http bağlantısı.
  final bool insecure;

  /// Adreste kullanıcı bilgisi (`kullanici@host`) var.
  final bool hasUserInfo;
}
