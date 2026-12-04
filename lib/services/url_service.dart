import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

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
}

final urlServiceProvider = Provider<UrlService>((ref) {
  return UrlService();
});
