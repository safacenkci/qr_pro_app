// material_ui'ye geçiş ayrı iş (bkz. test/widget_test.dart).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../utils/app_theme.dart';
import '../viewmodels/theme_viewmodel.dart';

/// Ayarlar → Tema. Yan yana üç küçük telefon çizimi (Açık / Koyu / Sistem) ve
/// altlarında seçim düğmeleri. Dokunulan tema hemen uygulanır; sayfanın
/// arkasındaki uygulama canlı önizleme olur.
Future<void> showThemePickerSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const ThemePickerSheet(),
  );
}

/// Seçenek sırası: Açık, Koyu, Sistem.
String themeModeLabel(AppLocalizations l10n, AppThemeMode mode) {
  return switch (mode) {
    AppThemeMode.light => l10n.themeLight,
    AppThemeMode.dark => l10n.themeDark,
    AppThemeMode.system => l10n.themeSystem,
  };
}

class ThemePickerSheet extends ConsumerWidget {
  const ThemePickerSheet({super.key});

  static const _order = [
    AppThemeMode.light,
    AppThemeMode.dark,
    AppThemeMode.system,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final current = ref.watch(themeViewModelProvider);
    void select(AppThemeMode? mode) {
      if (mode == null) return;
      ref.read(themeViewModelProvider.notifier).setMode(mode);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.themeTitle,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.close,
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          Text(
            l10n.themeSheetHint,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          RadioGroup<AppThemeMode>(
            groupValue: current,
            onChanged: select,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, mode) in _order.indexed) ...[
                  if (i > 0) const SizedBox(width: 12),
                  Expanded(
                    child: _ThemeOption(
                      mode: mode,
                      label: themeModeLabel(l10n, mode),
                      selected: mode == current,
                      onTap: () => select(mode),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Bir tema seçeneği: telefon çizimi, adı ve seçim düğmesi. Bütünü dokunulabilir.
class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.mode,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final AppThemeMode mode;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final light = AppTheme.colorScheme(Brightness.light);
    final dark = AppTheme.colorScheme(Brightness.dark);

    final mockup = switch (mode) {
      AppThemeMode.light => PhoneMockup(scheme: light),
      AppThemeMode.dark => PhoneMockup(scheme: dark),
      // Sistem: sol yarı açık, sağ yarı koyu.
      AppThemeMode.system => Stack(
        fit: StackFit.expand,
        children: [
          PhoneMockup(scheme: light),
          ClipRect(
            clipper: const _EndHalfClipper(),
            child: PhoneMockup(scheme: dark),
          ),
        ],
      ),
    };

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        key: ValueKey('theme_option_${mode.code}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  // Kalınlık sabit: seçim değişince çizim ve etiket kaymasın.
                  border: Border.all(
                    color: selected ? cs.primary : cs.outlineVariant,
                    width: 2.5,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: AspectRatio(aspectRatio: 0.52, child: mockup),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
              Radio<AppThemeMode>(value: mode),
            ],
          ),
        ),
      ),
    );
  }
}

/// Çizimin sağ yarısını bırakır (Sistem seçeneğinin koyu yarısı).
class _EndHalfClipper extends CustomClipper<Rect> {
  const _EndHalfClipper();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(size.width / 2, 0, size.width, size.height);

  @override
  bool shouldReclip(_EndHalfClipper oldClipper) => false;
}

/// Verilen renk şemasıyla çizilmiş küçük uygulama ekranı: üst çubuk, birkaç
/// liste satırı, bir düğme ve alt gezinme çubuğu. Ölçüler genişliğe göre.
class PhoneMockup extends StatelessWidget {
  const PhoneMockup({super.key, required this.scheme});

  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final u = w / 100; // 1 birim = genişliğin %1'i
        Widget bar(double width, Color color, {double height = 4}) {
          return Container(
            width: width * u,
            height: height * u,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(height * u),
            ),
          );
        }

        Widget row(Color avatar) {
          return Container(
            margin: EdgeInsets.only(bottom: 5 * u),
            padding: EdgeInsets.all(5 * u),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(8 * u),
            ),
            child: Row(
              children: [
                Container(
                  width: 14 * u,
                  height: 14 * u,
                  decoration: BoxDecoration(
                    color: avatar,
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: 5 * u),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      bar(42, scheme.onSurface.withValues(alpha: 0.75)),
                      SizedBox(height: 3 * u),
                      bar(
                        28,
                        scheme.onSurfaceVariant.withValues(alpha: 0.5),
                        height: 3,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        return ColoredBox(
          color: scheme.surface,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Durum çubuğu ve uygulama çubuğu başlığı.
              Padding(
                padding: EdgeInsets.fromLTRB(8 * u, 6 * u, 8 * u, 0),
                child: Row(
                  children: [
                    bar(14, scheme.onSurface.withValues(alpha: 0.5), height: 3),
                    const Spacer(),
                    bar(8, scheme.onSurface.withValues(alpha: 0.5), height: 3),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(8 * u, 9 * u, 8 * u, 8 * u),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: bar(48, scheme.onSurface, height: 6),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 6 * u),
                child: Column(
                  children: [
                    row(scheme.primaryContainer),
                    row(scheme.tertiaryContainer),
                    row(scheme.secondaryContainer),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(6 * u, 2 * u, 6 * u, 0),
                child: Container(
                  height: 12 * u,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(6 * u),
                  ),
                  alignment: Alignment.center,
                  child: bar(30, scheme.onPrimary, height: 3),
                ),
              ),
              const Spacer(),
              // Alt gezinme çubuğu; ilk sekme seçili.
              Container(
                color: scheme.surfaceContainerLow,
                padding: EdgeInsets.symmetric(vertical: 5 * u),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    for (var i = 0; i < 4; i++)
                      Container(
                        width: 16 * u,
                        height: 8 * u,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: i == 0 ? scheme.primaryContainer : null,
                          borderRadius: BorderRadius.circular(4 * u),
                        ),
                        child: Container(
                          width: 5 * u,
                          height: 5 * u,
                          decoration: BoxDecoration(
                            color: i == 0
                                ? scheme.onPrimaryContainer
                                : scheme.onSurfaceVariant,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
