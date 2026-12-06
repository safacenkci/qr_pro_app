import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tanıtım daha önce bitirildi mi (ya da atlandı mı)? `main()` önceden okuyup
/// bu sağlayıcıyı ezer; böylece tanıtım gerekmiyorsa ilk karede ana ekran
/// açılır. Ezilmezse tanıtım gösterilir (ilk açılış).
final initialOnboardingDoneProvider = Provider<bool>((ref) => false);

class OnboardingViewModel extends Notifier<bool> {
  static const _prefsKey = 'onboarding_done_v1';

  @override
  bool build() => ref.read(initialOnboardingDoneProvider);

  /// Saklanan bayrağı okur. Eklenti yoksa (test ortamı) false.
  static Future<bool> loadSaved() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_prefsKey) ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Tanıtım bitti ya da atlandı: bir daha kendiliğinden gösterilmez.
  Future<void> complete() async {
    state = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefsKey, true);
    } catch (_) {
      // Test ortamı veya eklenti yok: yalnızca bu oturumda geçerli.
    }
  }
}

final onboardingViewModelProvider =
    NotifierProvider<OnboardingViewModel, bool>(OnboardingViewModel.new);
