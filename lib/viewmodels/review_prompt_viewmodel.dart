import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/review_service.dart';
import 'scan_viewmodel.dart';

/// Başarılı işlemleri sayar ve eşik dolunca bir kez, tarafsız biçimde
/// (önce "memnun musun?" diye sormadan) Google Play değerlendirmesi ister.
///
/// Başarılı işlem: bir tarama sonucunun gösterilmesi (toplu tarama oturumu
/// bir kez sayılır) ya da oluşturulan QR'ın kaydedilmesi / paylaşılması.
class ReviewPromptController {
  ReviewPromptController(this._ref);

  final Ref _ref;

  /// Değerlendirme bu kadar başarılı işlemden sonra istenir.
  static const threshold = 5;

  static const countKey = 'review_success_count_v1';
  static const requestedKey = 'review_requested_v1';

  /// Aynı anda gelen iki başarı iki istek açmasın.
  bool _requesting = false;

  /// Başarılı bir işlemi sayar. Eşik dolduysa ve daha önce hiç istenmediyse
  /// değerlendirme ister; istendiyse true döner. Kameranın toplu tarama
  /// kipinde istenmez (sayaç korunur, sonraki başarıda yeniden denenir).
  Future<bool> recordSuccess() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(requestedKey) ?? false) return false;

      final count = (prefs.getInt(countKey) ?? 0) + 1;
      await prefs.setInt(countKey, count);
      if (count < threshold || _requesting) return false;
      if (_ref.read(scanViewModelProvider).isBatchMode) return false;

      _requesting = true;
      try {
        final service = _ref.read(reviewServiceProvider);
        // Play Store yoksa istenmez; bayrak da yazılmaz.
        if (!await service.isAvailable()) return false;
        // Önce kaydet: istek yarıda kalsa da bir daha sorulmaz.
        await prefs.setBool(requestedKey, true);
        await service.requestReview();
        return true;
      } finally {
        _requesting = false;
      }
    } catch (_) {
      // Eklenti yok ya da Play hatası: kullanıcı akışı etkilenmez.
      return false;
    }
  }
}

final reviewPromptProvider = Provider<ReviewPromptController>((ref) {
  return ReviewPromptController(ref);
});
