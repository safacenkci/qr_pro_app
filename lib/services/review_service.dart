import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_review/in_app_review.dart';

import '../config/app_config.dart';

/// Google Play değerlendirme akışı (in_app_review). Testlerde sahtesiyle
/// değiştirilir (bkz. [reviewServiceProvider]).
class ReviewService {
  /// Uygulama içi değerlendirme penceresi gösterilebilir mi (Play Store
  /// kurulu mu)? Hata olursa false.
  Future<bool> isAvailable() async {
    try {
      return await InAppReview.instance.isAvailable();
    } catch (_) {
      return false;
    }
  }

  /// Uygulama içi değerlendirme penceresini ister. Pencerenin gerçekten
  /// gösterilip gösterilmeyeceğine Google Play karar verir (kota).
  Future<void> requestReview() => InAppReview.instance.requestReview();

  /// Mağazada uygulamanın sayfasını açar. Açılamazsa false; çağıran
  /// web adresine düşer. iOS'ta App Store kimliği gerekir.
  Future<bool> openStoreListing() async {
    try {
      final appStoreId = AppConfig.appStoreId;
      await InAppReview.instance.openStoreListing(
        appStoreId: appStoreId.isEmpty ? null : appStoreId,
      );
      return true;
    } catch (_) {
      return false;
    }
  }
}

final reviewServiceProvider = Provider<ReviewService>((ref) {
  return ReviewService();
});
