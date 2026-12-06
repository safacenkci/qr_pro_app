import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../l10n/app_localizations.dart';

/// Geri bildirim e-postası: konu ve gövde sürüm bilgisiyle önceden doldurulur;
/// göndermeyi kullanıcı yapar.
class FeedbackService {
  /// Cihazın Android sürümü (ör. "14 (API 34)"). Android değilse ya da
  /// okunamazsa null.
  Future<String?> androidVersion() async {
    try {
      if (!Platform.isAndroid) return null;
      final info = await DeviceInfoPlugin().androidInfo;
      return '${info.version.release} (API ${info.version.sdkInt})';
    } catch (_) {
      return null;
    }
  }

  /// [version]: "1.2.0" (konuda), [buildNumber]: "6" (gövdede).
  /// Gövdenin başı kullanıcının yazacağı yer için boş; sürüm satırları altta.
  static Uri mailUri({
    required AppLocalizations l10n,
    required String version,
    String? buildNumber,
    String? androidVersion,
  }) {
    final subject = l10n.feedbackSubject(version);
    final appVersion = buildNumber == null || buildNumber.isEmpty
        ? version
        : '$version ($buildNumber)';
    final body = [
      '',
      '',
      '—',
      l10n.feedbackBodyAppVersion(appVersion),
      l10n.feedbackBodyAndroidVersion(androidVersion ?? '?'),
    ].join('\n');
    // queryParameters boşlukları "+" yapar; e-posta uygulamaları bunu olduğu
    // gibi gösterir. Bu yüzden alanlar %20 ile kodlanır.
    return Uri(
      scheme: 'mailto',
      path: AppConfig.supportEmail,
      query: 'subject=${Uri.encodeComponent(subject)}'
          '&body=${Uri.encodeComponent(body)}',
    );
  }
}

final feedbackServiceProvider = Provider<FeedbackService>((ref) {
  return FeedbackService();
});
