import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_review/in_app_review.dart';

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

  /// Play Store'da uygulamanın sayfasını açar. Açılamazsa false; çağıran
  /// web adresine düşer.
  Future<bool> openStoreListing() async {
    try {
      await InAppReview.instance.openStoreListing();
      return true;
    } catch (_) {
      return false;
    }
  }
}

final reviewServiceProvider = Provider<ReviewService>((ref) {
  return ReviewService();
});
