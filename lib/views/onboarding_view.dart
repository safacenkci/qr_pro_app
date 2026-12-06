// material_ui'ye geçiş ayrı iş (bkz. test/widget_test.dart).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

/// Yeni kullanıcı tanıtımı: dört sayfa (Tara, Oluştur, Geçmiş, Gizli ve
/// sade). Büyük yuvarlak çizim alanı, kalın başlık, kısa metin, sayfa
/// noktaları; sağ üstte "Atla", altta tam genişlik "İleri" / "Başla".
///
/// İlk açılışta ana ekrandan önce gösterilir (bkz. `main.dart`); Yardım
/// sayfasından da rota olarak açılır. Bitince ya da atlanınca [onFinished]
/// çağrılır: ilk açılışta bayrağı yazar, Yardım'dan açıldığında geri döner.
class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<_PageData> _pages(AppLocalizations l10n) => [
    _PageData(
      icon: Icons.qr_code_scanner,
      satellites: const [
        Icons.photo_camera_outlined,
        Icons.photo_library_outlined,
        Icons.playlist_add_check,
      ],
      title: l10n.onboardingScanTitle,
      body: l10n.onboardingScanBody,
    ),
    _PageData(
      icon: Icons.qr_code_2,
      satellites: const [
        Icons.wifi,
        Icons.contact_page_outlined,
        Icons.share_outlined,
      ],
      title: l10n.onboardingCreateTitle,
      body: l10n.onboardingCreateBody,
    ),
    _PageData(
      icon: Icons.history,
      satellites: const [
        Icons.search,
        Icons.filter_list,
        Icons.download_outlined,
      ],
      title: l10n.onboardingHistoryTitle,
      body: l10n.onboardingHistoryBody,
    ),
    _PageData(
      icon: Icons.verified_user_outlined,
      satellites: const [
        Icons.phone_android,
        Icons.no_accounts_outlined,
        Icons.lock_outline,
      ],
      title: l10n.onboardingPrivateTitle,
      body: l10n.onboardingPrivateBody,
    ),
  ];

  void _next(int count) {
    if (_page >= count - 1) {
      widget.onFinished();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    final pages = _pages(l10n);
    final isLast = _page == pages.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Atla: son sayfada "Başla" aynı işi yaptığından gizlenir; yeri
            // korunur ki sayfa içeriği kaymasın.
            SizedBox(
              height: 56,
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: Visibility(
                    visible: !isLast,
                    maintainSize: true,
                    maintainAnimation: true,
                    maintainState: true,
                    child: TextButton(
                      key: const ValueKey('onboarding_skip'),
                      onPressed: widget.onFinished,
                      child: Text(l10n.onboardingSkip),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                key: const ValueKey('onboarding_pages'),
                controller: _controller,
                itemCount: pages.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, i) => _OnboardingPage(data: pages[i]),
              ),
            ),
            const SizedBox(height: 12),
            Semantics(
              label: l10n.onboardingPageIndicator(_page + 1, pages.length),
              child: ExcludeSemantics(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < pages.length; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: i == _page ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i == _page ? cs.primary : cs.outlineVariant,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
              child: FilledButton(
                key: const ValueKey('onboarding_next'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                ),
                onPressed: () => _next(pages.length),
                child: Text(
                  isLast ? l10n.onboardingStart : l10n.onboardingNext,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PageData {
  const _PageData({
    required this.icon,
    required this.satellites,
    required this.title,
    required this.body,
  });

  final IconData icon;

  /// Ana simgenin çevresindeki üç küçük simge.
  final List<IconData> satellites;
  final String title;
  final String body;
}

/// Tek tanıtım sayfası. Küçük ekranda ve büyük yazı boyutunda kayar; çizim
/// boyutu kullanılabilir alana göre küçülür.
class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({required this.data});

  final _PageData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final art = [
          constraints.maxWidth - 48,
          constraints.maxHeight * 0.52,
          320.0,
        ].reduce((a, b) => a < b ? a : b).clamp(140.0, 320.0);
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ExcludeSemantics(
                  child: _Illustration(data: data, size: art),
                ),
                const SizedBox(height: 32),
                Text(
                  data.title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  data.body,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: cs.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Görsel varlık kullanmadan çizim: yuvarlak köşeli alanda ortada büyük
/// daire içinde ana simge, çevresinde üç küçük daire içinde ilgili simgeler.
class _Illustration extends StatelessWidget {
  const _Illustration({required this.data, required this.size});

  final _PageData data;
  final double size;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final satelliteColors = [
      (cs.tertiaryContainer, cs.onTertiaryContainer),
      (cs.surface, cs.primary),
      (cs.primaryContainer, cs.onPrimaryContainer),
    ];
    const positions = [
      Alignment(-0.78, -0.72),
      Alignment(0.80, -0.38),
      Alignment(0.62, 0.80),
    ];

    Widget circle(
      double d,
      Color bg,
      IconData icon,
      Color fg, {
      bool ring = false,
    }) {
      return Container(
        width: d,
        height: d,
        decoration: BoxDecoration(
          color: bg,
          shape: BoxShape.circle,
          // Ana daire zeminden yüzey renginde bir halkayla ayrılır.
          border: ring ? Border.all(color: cs.surface, width: d * 0.05) : null,
          boxShadow: [
            BoxShadow(
              color: cs.shadow.withValues(alpha: 0.08),
              blurRadius: d * 0.25,
              offset: Offset(0, d * 0.06),
            ),
          ],
        ),
        child: Icon(icon, size: d * 0.46, color: fg),
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: cs.secondaryContainer,
        borderRadius: BorderRadius.circular(size * 0.14),
      ),
      child: Stack(
        children: [
          Align(
            child: circle(
              size * 0.46,
              cs.primaryContainer,
              data.icon,
              cs.onPrimaryContainer,
              ring: true,
            ),
          ),
          for (var i = 0; i < data.satellites.length && i < 3; i++)
            Align(
              alignment: positions[i],
              child: circle(
                size * 0.22,
                satelliteColors[i].$1,
                data.satellites[i],
                satelliteColors[i].$2,
              ),
            ),
        ],
      ),
    );
  }
}
