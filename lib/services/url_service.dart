import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../utils/qr_content.dart';
import '../utils/safe_url.dart';

class UrlService {
  /// Yalnızca http/https bağlantıları açar (bkz. [SafeUrl]); diğer şemalar
  /// için false döner.
  Future<bool> openExternal(String url) async {
    final uri = SafeUrl.parse(url);
    if (uri == null) return false;
    if (!await canLaunchUrl(uri)) return false;
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (ok) return true;
    // Fallback: let platform decide best handler.
    return launchUrl(uri, mode: LaunchMode.platformDefault);
  }

  /// Çeviriciyi numara yazılı olarak açar; aramayı kullanıcı başlatır
  /// (CALL_PHONE izni gerekmez).
  Future<bool> dial(QrPhone phone) => _openSystemApp(phone.dialUri);

  /// E-posta uygulamasında yeni ileti açar; göndermeyi kullanıcı yapar.
  Future<bool> composeEmail(QrEmail email) => _openSystemApp(email.composeUri);

  /// Mesajlaşma uygulamasında yeni ileti açar; göndermeyi kullanıcı yapar
  /// (SEND_SMS izni gerekmez).
  Future<bool> composeSms(QrSms sms) => _openSystemApp(sms.composeUri);

  /// Hazır bir mailto adresini e-posta uygulamasında açar (ör. geri
  /// bildirim, bkz. `FeedbackService.mailUri`). Uygulama yoksa false.
  Future<bool> openMailto(Uri uri) =>
      uri.scheme == 'mailto' ? _openSystemApp(uri) : Future.value(false);

  static const _systemAppSchemes = {'tel', 'mailto', 'sms'};

  /// Adresler [QrContent]'in doğrulanmış alanlarından kurulur; yine de
  /// yalnızca bu üç şema açılır.
  Future<bool> _openSystemApp(Uri uri) async {
    if (!_systemAppSchemes.contains(uri.scheme)) return false;
    try {
      if (!await canLaunchUrl(uri)) return false;
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}

final urlServiceProvider = Provider<UrlService>((ref) {
  return UrlService();
});
