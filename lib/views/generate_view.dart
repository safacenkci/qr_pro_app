import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

// material_ui'ye geçiş ayrı iş (bkz. test/widget_test.dart).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:screenshot/screenshot.dart';

import '../l10n/app_localizations.dart';
import '../services/gallery_service.dart';
import '../services/premium_service.dart';
import '../services/share_service.dart';
import '../utils/validators.dart';
import '../viewmodels/generate_viewmodel.dart';
import '../viewmodels/review_prompt_viewmodel.dart';
import '../widgets/premium_upsell_sheet.dart';

class GenerateView extends ConsumerStatefulWidget {
  const GenerateView({super.key});

  @override
  ConsumerState<GenerateView> createState() => _GenerateViewState();
}

class _GenerateViewState extends ConsumerState<GenerateView> {
  final _screenshot = ScreenshotController();
  final _controllers = _FormControllers();

  @override
  void dispose() {
    _controllers.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(generateViewModelProvider);
    final vm = ref.read(generateViewModelProvider.notifier);
    final isPremium = ref.watch(isPremiumProvider);
    final data = state.data;
    final l10n = AppLocalizations.of(context);

    _controllers.sync(state);

    final theme = Theme.of(context);
    final hasData = data.trim().isNotEmpty;
    final customized =
        state.logoPath != null || state.qrColor != Colors.black;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.generateTitle)),
      body: ListView(
        // Klavye açıkken liste kayar, odaktaki alan görünür kalır; sürükleyince
        // klavye kapanır.
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          // Önizleme en üstte: beyaz, yuvarlak köşeli, hafif gölgeli kart.
          // Koyu temada da beyaz kalır: QR her zaman beyaz üstüne koyu
          // çizilir (okutulabilirlik; kaydedilen görsel de böyle).
          Container(
            key: const ValueKey('generate_preview_card'),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: theme.colorScheme.shadow.withValues(alpha: 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                // _QrPreview'ün kendi iç boşluğu 2 × 12.
                final size = (constraints.maxWidth - 24).clamp(160.0, 260.0);
                return Center(
                  child: Screenshot(
                    controller: _screenshot,
                    child: _QrPreview(
                      data: data.isEmpty ? ' ' : data,
                      color: state.qrColor,
                      logoPath: state.logoPath,
                      size: size,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  key: const ValueKey('generate_share'),
                  style: _compactPill,
                  onPressed: hasData ? _shareQrAsImage : null,
                  icon: const Icon(Icons.share_outlined),
                  label: Text(
                    l10n.share,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  key: const ValueKey('generate_save'),
                  style: _compactPill,
                  onPressed: hasData ? _saveQrToGallery : null,
                  icon: const Icon(Icons.download),
                  label: Text(
                    l10n.saveToGallery,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          Center(
            child: TextButton.icon(
              key: const ValueKey('generate_add_history'),
              onPressed: () async {
                await vm.saveToHistoryIfValid();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.addedToHistory)),
                );
              },
              icon: const Icon(Icons.history),
              label: Text(l10n.addToHistory),
            ),
          ),
          const SizedBox(height: 8),
          _SectionTitle(l10n.generateType),
          const SizedBox(height: 8),
          _TypeSelector(selected: state.type, onSelected: vm.setType),
          const SizedBox(height: 16),
          _Form(state: state, vm: vm, controllers: _controllers),
          const SizedBox(height: 24),
          _SectionTitle(
            l10n.generateCustomization,
            trailing: customized
                ? TextButton.icon(
                    onPressed: vm.resetCustomization,
                    icon: const Icon(Icons.restart_alt, size: 18),
                    label: Text(l10n.generateResetCustomization),
                  )
                : null,
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                _CustomizationTile(
                  key: const ValueKey('generate_color'),
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: state.qrColor,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: theme.colorScheme.outlineVariant,
                        width: 2,
                      ),
                    ),
                  ),
                  title: l10n.color,
                  locked: !isPremium,
                  onTap: () {
                    if (!isPremium) {
                      _showPremiumDialog(
                        title: l10n.colorPremiumTitle,
                        description: l10n.colorPremiumDescription,
                      );
                      return;
                    }
                    _pickColor();
                  },
                ),
                const Divider(height: 1, indent: 72),
                _CustomizationTile(
                  key: const ValueKey('generate_logo'),
                  leading: state.logoPath == null
                      ? Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.secondaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.image_outlined,
                            size: 20,
                            color: theme.colorScheme.onSecondaryContainer,
                          ),
                        )
                      : ClipOval(
                          child: Image.file(
                            File(state.logoPath!),
                            width: 40,
                            height: 40,
                            fit: BoxFit.cover,
                          ),
                        ),
                  title: l10n.addLogo,
                  locked: !isPremium,
                  onTap: () async {
                    if (!isPremium) {
                      _showPremiumDialog(
                        title: l10n.logoPremiumTitle,
                        description: l10n.logoPremiumDescription,
                      );
                      return;
                    }
                    await vm.pickLogoFromGallery();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showPremiumDialog({required String title, required String description}) {
    showPremiumUpsell(
      context,
      title: title,
      description: description,
    );
  }

  Future<void> _pickColor() async {
    final vm = ref.read(generateViewModelProvider.notifier);
    final colors = [
      Colors.black,
      const Color(0xFF111827),
      const Color(0xFF4F46E5),
      const Color(0xFF059669),
      const Color(0xFFDC2626),
      const Color(0xFFEA580C),
    ];

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context).pickQrColor),
          content: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final c in colors)
                InkWell(
                  onTap: () {
                    vm.setQrColor(c);
                    Navigator.of(context).pop();
                  },
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: c,
                      shape: BoxShape.circle,
                      // Açık ve koyu iletişim kutusunda da seçilebilir
                      // renklerin kenarı görünsün.
                      border: Border.all(
                        color: Theme.of(context).colorScheme.outlineVariant,
                        width: 2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<Uint8List?> _captureQrPng() async {
    try {
      return await _screenshot.capture();
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveQrToGallery() async {
    try {
      final bytes = await _captureQrPng();
      if (bytes == null) return;

      final ok = await ref.read(galleryServiceProvider).savePngToGallery(bytes);
      if (ok) unawaited(ref.read(reviewPromptProvider).recordSuccess());
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ok ? l10n.savedToGallery : l10n.saveToGalleryFailed),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).saveFailed)),
      );
    }
  }

  Future<void> _shareQrAsImage() async {
    final shareText = AppLocalizations.of(context).qrShareText;
    try {
      final bytes = await _captureQrPng();
      if (bytes == null) return;

      final file = await ref.read(galleryServiceProvider).writeTempPng(bytes);
      await ref.read(shareServiceProvider).shareFile(
            file,
            text: shareText,
          );
      unawaited(ref.read(reviewPromptProvider).recordSuccess());
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).shareFailed)),
      );
    }
  }
}

/// Form alanlarının denetleyicileri. Durum programla değişirse (ör. Wi‑Fi'de
/// "parolasız" seçilince parolanın silinmesi) [sync] alanları günceller.
class _FormControllers {
  final text = TextEditingController();
  final url = TextEditingController();
  final ssid = TextEditingController();
  final password = TextEditingController();
  final emailAddress = TextEditingController();
  final emailSubject = TextEditingController();
  final emailBody = TextEditingController();
  final phone = TextEditingController();
  final smsNumber = TextEditingController();
  final smsMessage = TextEditingController();
  final contactName = TextEditingController();
  final contactPhone = TextEditingController();
  final contactEmail = TextEditingController();
  final contactOrganization = TextEditingController();

  List<TextEditingController> get _all => [
        text,
        url,
        ssid,
        password,
        emailAddress,
        emailSubject,
        emailBody,
        phone,
        smsNumber,
        smsMessage,
        contactName,
        contactPhone,
        contactEmail,
        contactOrganization,
      ];

  void sync(GenerateState s) {
    // (We avoid over-optimizing cursor behavior for now; this is good enough.)
    void set(TextEditingController c, String v) {
      if (c.text != v) c.text = v;
    }

    set(text, s.text);
    set(url, s.url);
    set(ssid, s.wifiSsid);
    set(password, s.wifiPassword);
    set(emailAddress, s.emailAddress);
    set(emailSubject, s.emailSubject);
    set(emailBody, s.emailBody);
    set(phone, s.phone);
    set(smsNumber, s.smsNumber);
    set(smsMessage, s.smsMessage);
    set(contactName, s.contactName);
    set(contactPhone, s.contactPhone);
    set(contactEmail, s.contactEmail);
    set(contactOrganization, s.contactOrganization);
  }

  void dispose() {
    for (final c in _all) {
      c.dispose();
    }
  }
}

/// İçerik türü seçimi: yedi tür dar ekranda taşmasın diye yatay kaydırılan
/// ChoiceChip satırı.
class _TypeSelector extends StatelessWidget {
  const _TypeSelector({required this.selected, required this.onSelected});

  final GenerateType selected;
  final ValueChanged<GenerateType> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final types = <(GenerateType, String, IconData)>[
      (GenerateType.text, l10n.generateTypeText, Icons.text_fields),
      (GenerateType.url, l10n.generateTypeUrl, Icons.link),
      (GenerateType.wifi, l10n.generateTypeWifi, Icons.wifi),
      (GenerateType.email, l10n.generateTypeEmail, Icons.email_outlined),
      (GenerateType.phone, l10n.generateTypePhone, Icons.phone_outlined),
      (GenerateType.sms, l10n.generateTypeSms, Icons.sms_outlined),
      (GenerateType.contact, l10n.generateTypeContact, Icons.contact_page_outlined),
    ];
    final cs = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final (type, label, icon) in types)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: ChoiceChip(
                key: ValueKey('generate_type_${type.name}'),
                avatar: Icon(
                  icon,
                  size: 18,
                  color: selected == type ? cs.onPrimary : cs.primary,
                ),
                label: Text(label),
                selected: selected == type,
                showCheckmark: false,
                onSelected: (_) => onSelected(type),
              ),
            ),
        ],
      ),
    );
  }
}

class _Form extends StatelessWidget {
  const _Form({
    required this.state,
    required this.vm,
    required this.controllers,
  });

  final GenerateState state;
  final GenerateViewModel vm;
  final _FormControllers controllers;

  /// Doldurulmuş ama geçersiz alan için hata metni; boşken hata gösterilmez.
  static String? _error(String value, bool Function(String) isValid,
      String message) {
    if (value.trim().isEmpty || isValid(value)) return null;
    return message;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = controllers;
    final textController = c.text;
    final urlController = c.url;
    final ssidController = c.ssid;
    final passwordController = c.password;
    const gap = SizedBox(height: 10);
    switch (state.type) {
      case GenerateType.text:
        return TextField(
          key: const ValueKey('generate_text'),
          controller: textController,
          onChanged: vm.setText,
          decoration: InputDecoration(
            labelText: l10n.generateTextLabel,
            hintText: l10n.generateTextHint,
          ),
          maxLines: 3,
        );
      case GenerateType.url:
        return TextField(
          key: const ValueKey('generate_url'),
          controller: urlController,
          onChanged: vm.setUrl,
          decoration: InputDecoration(
            labelText: l10n.generateUrlLabel,
            hintText: 'https://',
          ),
          keyboardType: TextInputType.url,
        );
      case GenerateType.wifi:
        return Column(
          children: [
            TextField(
              key: const ValueKey('generate_wifi_ssid'),
              controller: ssidController,
              onChanged: vm.setWifiSsid,
              decoration: InputDecoration(labelText: l10n.wifiSsidLabel),
            ),
            const SizedBox(height: 10),
            if (state.wifiAuth != WifiAuth.nopass) ...[
              TextField(
                key: const ValueKey('generate_wifi_password'),
                controller: passwordController,
                onChanged: vm.setWifiPassword,
                decoration: InputDecoration(labelText: l10n.wifiPasswordLabel),
                obscureText: true,
              ),
              const SizedBox(height: 10),
            ],
            DropdownButtonFormField<WifiAuth>(
              // Dar ekranda uzun seçenek (WPA3‑Kişisel) taşmasın.
              isExpanded: true,
              initialValue: state.wifiAuth,
              items: [
                // WPA/WPA2 ve WEP teknik adlar; her dilde aynı kalır.
                const DropdownMenuItem(
                  value: WifiAuth.wpa,
                  child: Text('WPA/WPA2'),
                ),
                DropdownMenuItem(
                  value: WifiAuth.wpa3,
                  child: Text(l10n.wifiAuthWpa3),
                ),
                const DropdownMenuItem(value: WifiAuth.wep, child: Text('WEP')),
                DropdownMenuItem(
                  value: WifiAuth.nopass,
                  child: Text(l10n.wifiAuthNone),
                ),
              ],
              onChanged: (v) {
                if (v == null) return;
                vm.setWifiAuth(v);
              },
              decoration: InputDecoration(labelText: l10n.wifiSecurityLabel),
            ),
          ],
        );
      case GenerateType.email:
        return Column(
          children: [
            TextField(
              key: const ValueKey('generate_email_address'),
              controller: c.emailAddress,
              onChanged: vm.setEmailAddress,
              decoration: InputDecoration(
                labelText: l10n.fieldEmail,
                hintText: l10n.emailHint,
                errorText: _error(state.emailAddress, Validators.isValidEmail,
                    l10n.invalidEmail),
              ),
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              maxLength: Validators.maxEmailLength,
              buildCounter: _noCounter,
            ),
            gap,
            TextField(
              key: const ValueKey('generate_email_subject'),
              controller: c.emailSubject,
              onChanged: vm.setEmailSubject,
              decoration: InputDecoration(labelText: l10n.fieldSubject),
              maxLength: Validators.maxSubjectLength,
              buildCounter: _noCounter,
            ),
            gap,
            TextField(
              key: const ValueKey('generate_email_body'),
              controller: c.emailBody,
              onChanged: vm.setEmailBody,
              decoration: InputDecoration(labelText: l10n.fieldMessage),
              maxLines: 4,
              minLines: 2,
              maxLength: Validators.maxMessageLength,
            ),
          ],
        );
      case GenerateType.phone:
        return TextField(
          key: const ValueKey('generate_phone'),
          controller: c.phone,
          onChanged: vm.setPhone,
          decoration: InputDecoration(
            labelText: l10n.fieldPhone,
            hintText: l10n.phoneHint,
            errorText:
                _error(state.phone, Validators.isValidPhone, l10n.invalidPhone),
          ),
          keyboardType: TextInputType.phone,
          maxLength: Validators.maxPhoneLength,
          buildCounter: _noCounter,
        );
      case GenerateType.sms:
        return Column(
          children: [
            TextField(
              key: const ValueKey('generate_sms_number'),
              controller: c.smsNumber,
              onChanged: vm.setSmsNumber,
              decoration: InputDecoration(
                labelText: l10n.fieldPhone,
                hintText: l10n.phoneHint,
                errorText: _error(state.smsNumber, Validators.isValidPhone,
                    l10n.invalidPhone),
              ),
              keyboardType: TextInputType.phone,
              maxLength: Validators.maxPhoneLength,
              buildCounter: _noCounter,
            ),
            gap,
            TextField(
              key: const ValueKey('generate_sms_message'),
              controller: c.smsMessage,
              onChanged: vm.setSmsMessage,
              decoration: InputDecoration(labelText: l10n.fieldMessage),
              maxLines: 4,
              minLines: 2,
              maxLength: Validators.maxMessageLength,
            ),
          ],
        );
      case GenerateType.contact:
        return Column(
          children: [
            TextField(
              key: const ValueKey('generate_contact_name'),
              controller: c.contactName,
              onChanged: vm.setContactName,
              decoration: InputDecoration(labelText: l10n.fieldName),
              textCapitalization: TextCapitalization.words,
              maxLength: Validators.maxNameLength,
              buildCounter: _noCounter,
            ),
            gap,
            TextField(
              key: const ValueKey('generate_contact_phone'),
              controller: c.contactPhone,
              onChanged: vm.setContactPhone,
              decoration: InputDecoration(
                labelText: l10n.fieldPhone,
                hintText: l10n.phoneHint,
                errorText: _error(state.contactPhone, Validators.isValidPhone,
                    l10n.invalidPhone),
              ),
              keyboardType: TextInputType.phone,
              maxLength: Validators.maxPhoneLength,
              buildCounter: _noCounter,
            ),
            gap,
            TextField(
              key: const ValueKey('generate_contact_email'),
              controller: c.contactEmail,
              onChanged: vm.setContactEmail,
              decoration: InputDecoration(
                labelText: l10n.fieldEmail,
                hintText: l10n.emailHint,
                errorText: _error(state.contactEmail, Validators.isValidEmail,
                    l10n.invalidEmail),
              ),
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              maxLength: Validators.maxEmailLength,
              buildCounter: _noCounter,
            ),
            gap,
            TextField(
              key: const ValueKey('generate_contact_org'),
              controller: c.contactOrganization,
              onChanged: vm.setContactOrganization,
              decoration: InputDecoration(labelText: l10n.fieldOrganization),
              maxLength: Validators.maxNameLength,
              buildCounter: _noCounter,
            ),
          ],
        );
    }
  }

  /// Kısa alanlarda karakter sayacı gizlenir (sınır yine uygulanır).
  static Widget? _noCounter(
    BuildContext context, {
    required int currentLength,
    required bool isFocused,
    required int? maxLength,
  }) =>
      null;
}

/// Bölüm başlığı (Tür, Özelleştirme); sağda isteğe bağlı düğme.
/// Yan yana iki düğmede uzun etiket ("Galeriye kaydet") sığsın diye daha
/// dar yatay iç boşluk.
final _compactPill = FilledButton.styleFrom(
  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
);

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, {this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: 40,
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Premium özelleştirme satırı; Premium değilse sağda "Premium" rozeti.
class _CustomizationTile extends StatelessWidget {
  const _CustomizationTile({
    super.key,
    required this.leading,
    required this.title,
    required this.locked,
    required this.onTap,
  });

  final Widget leading;
  final String title;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cs = Theme.of(context).colorScheme;
    return ListTile(
      minTileHeight: 64,
      leading: leading,
      title: Text(title),
      onTap: onTap,
      trailing: locked
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.lock_outline,
                    size: 14,
                    color: cs.onPrimaryContainer,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    l10n.premiumTitle,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: cs.onPrimaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
            )
          : const Icon(Icons.chevron_right),
    );
  }
}

class _QrPreview extends StatelessWidget {
  const _QrPreview({
    required this.data,
    required this.color,
    required this.logoPath,
    this.size = 260,
  });

  final String data;
  final Color color;
  final String? logoPath;
  final double size;

  @override
  Widget build(BuildContext context) {
    // QR readability rules:
    // - Keep high contrast (dark modules on light background)
    // - Use high error correction when a logo is present
    // - Keep logo small and surrounded by a white "quiet" area
    final moduleColor = _ensureReadableQrColor(color);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          QrImageView(
            data: data,
            version: QrVersions.auto,
            size: size,
            errorCorrectionLevel: QrErrorCorrectLevel.H,
            backgroundColor: Colors.white,
            eyeStyle: QrEyeStyle(
              eyeShape: QrEyeShape.square,
              color: moduleColor,
            ),
            dataModuleStyle: QrDataModuleStyle(
              dataModuleShape: QrDataModuleShape.square,
              color: moduleColor,
            ),
          ),
          if (logoPath != null)
            Container(
              // Keep the logo relatively small compared to QR size.
              width: 48,
              height: 48,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0x11000000),
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(File(logoPath!), fit: BoxFit.cover),
              ),
            ),
        ],
      ),
    );
  }

  Color _ensureReadableQrColor(Color c) {
    // If a user picked a very light color, QR becomes unreadable on white.
    // Clamp to a dark color while keeping the hue close.
    final lum = c.computeLuminance();
    if (lum <= 0.55) return c;
    // Mix towards a dark neutral.
    return Color.lerp(c, const Color(0xFF111827), 0.75)!;
  }
}


