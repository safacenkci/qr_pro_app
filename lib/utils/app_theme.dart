// material_ui'ye geçiş ayrı iş (bkz. test/widget_test.dart).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class AppTheme {
  /// Uygulamanın ana rengi (çivit). Tema bu tohumdan türetilir.
  static const seedColor = Color(0xFF4F46E5);

  /// Ortak köşe yarıçapları: kartlar ve alt sayfa kartları 20, metin alanları
  /// 14. Düğmeler ve chip'ler hap biçimli (StadiumBorder).
  static const cardRadius = 20.0;
  static const fieldRadius = 14.0;
  static const sheetRadius = 28.0;

  static ThemeData light() => build(Brightness.light);

  static ThemeData dark() => build(Brightness.dark);

  /// Açık ya da koyu renk şeması. Tema seçim sayfasındaki küçük telefon
  /// çizimleri de bunu kullanır; böylece önizleme gerçek renklerle çizilir.
  static ColorScheme colorScheme(Brightness brightness) {
    // fidelity: birincil renk tohuma (marka rengi) yakın kalır; varsayılan
    // tonalSpot onu soluk mora çeviriyordu. fidelity'nin kap (container)
    // renkleri ise çok doygun; yumuşak yüzeyler için çivit / camgöbeği
    // tonlarıyla değiştirilir (birincil: taranan, üçüncül: oluşturulan).
    final base = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
    );
    if (brightness == Brightness.light) {
      return base.copyWith(
        primary: seedColor,
        onPrimary: Colors.white,
        primaryContainer: const Color(0xFFE0E7FF),
        onPrimaryContainer: const Color(0xFF312E81),
        secondaryContainer: const Color(0xFFEEF0FF),
        onSecondaryContainer: const Color(0xFF3730A3),
        tertiary: const Color(0xFF0F766E),
        tertiaryContainer: const Color(0xFFCCFBF1),
        onTertiaryContainer: const Color(0xFF134E4A),
      );
    }
    // Koyu: koyu zeminde #4F46E5 düşük karşıtlık verir; aynı çividin açık
    // tonu birincil olur (üstünde koyu yazı). Kaplar koyu çivit / camgöbeği,
    // üstlerindeki yazı ve simgeler açık tonlarda.
    return base.copyWith(
      primary: const Color(0xFF818CF8),
      onPrimary: const Color(0xFF1E1B4B),
      primaryContainer: const Color(0xFF312E81),
      onPrimaryContainer: const Color(0xFFE0E7FF),
      secondaryContainer: const Color(0xFF2A2C52),
      onSecondaryContainer: const Color(0xFFC7D2FE),
      tertiary: const Color(0xFF5EEAD4),
      onTertiary: const Color(0xFF042F2E),
      tertiaryContainer: const Color(0xFF134E4A),
      onTertiaryContainer: const Color(0xFFCCFBF1),
    );
  }

  /// Açık ve koyu tema aynı bileşen ayarlarını paylaşır; yalnızca renk şeması
  /// değişir.
  static ThemeData build(Brightness brightness) {
    final scheme = colorScheme(brightness);
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    // ThemeData.textTheme yalnızca renk taşır; boyutlar sonradan eklenir.
    // Temada kullanılan stillerin boyutu olsun diye geometriyle birleştir.
    final text = Typography.englishLike2021.merge(base.textTheme);

    const pill = StadiumBorder();
    const buttonPadding = EdgeInsets.symmetric(horizontal: 20, vertical: 14);
    const buttonMinSize = Size(64, 48);
    final buttonText = text.labelLarge?.copyWith(fontWeight: FontWeight.w600);

    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: text.titleLarge?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(fieldRadius),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(fieldRadius),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(fieldRadius),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(fieldRadius),
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(fieldRadius),
          borderSide: BorderSide(color: scheme.error, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: pill,
          padding: buttonPadding,
          minimumSize: buttonMinSize,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: pill,
          padding: buttonPadding,
          minimumSize: buttonMinSize,
          textStyle: buttonText,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(shape: pill, textStyle: buttonText),
      ),
      // Seçili chip dolu birincil renk, beyaz yazı; seçili değilken ince
      // çerçeveli hap. (Avatar simgesinin rengini chip'i kuran verir.)
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: WidgetStateBorderSide.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? BorderSide.none
              : BorderSide(color: scheme.outlineVariant),
        ),
        backgroundColor: scheme.surface,
        selectedColor: scheme.primary,
        checkmarkColor: scheme.onPrimary,
        labelStyle: text.labelLarge?.copyWith(
          fontWeight: FontWeight.w600,
          color: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? scheme.onPrimary
                : scheme.onSurface,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        height: 68,
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(sheetRadius),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(sheetRadius),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(fieldRadius),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: scheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(fieldRadius),
        ),
      ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 16),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: 0.6),
        space: 1,
        thickness: 1,
      ),
    );
  }
}
