import 'dart:io';

// material_ui'ye geçiş ayrı iş (bkz. test/widget_test.dart).
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../utils/qr_content.dart';
import '../utils/validators.dart';
import '../viewmodels/history_viewmodel.dart';

enum GenerateType { text, url, wifi, email, phone, sms, contact }

enum WifiAuth { wpa, wpa3, wep, nopass }

class GenerateState {
  const GenerateState({
    required this.type,
    required this.qrColor,
    required this.text,
    required this.url,
    required this.wifiSsid,
    required this.wifiPassword,
    required this.wifiAuth,
    this.logoPath,
    this.emailAddress = '',
    this.emailSubject = '',
    this.emailBody = '',
    this.phone = '',
    this.smsNumber = '',
    this.smsMessage = '',
    this.contactName = '',
    this.contactPhone = '',
    this.contactEmail = '',
    this.contactOrganization = '',
  });

  final GenerateType type;
  final Color qrColor;
  final String text;
  final String url;
  final String wifiSsid;
  final String wifiPassword;
  final WifiAuth wifiAuth;
  final String? logoPath;
  final String emailAddress;
  final String emailSubject;
  final String emailBody;
  final String phone;
  final String smsNumber;
  final String smsMessage;
  final String contactName;
  final String contactPhone;
  final String contactEmail;
  final String contactOrganization;

  /// Doldurulmuşsa geçerli olmalı; boş isteğe bağlı alan geçerli sayılır.
  static bool _optionalPhoneOk(String v) =>
      v.trim().isEmpty || Validators.isValidPhone(v);
  static bool _optionalEmailOk(String v) =>
      v.trim().isEmpty || Validators.isValidEmail(v);

  /// QR içeriği. Form geçersizse (ör. hatalı numara) boş döner; önizleme ve
  /// kaydet/paylaş düğmeleri buna göre kapanır.
  String get data {
    switch (type) {
      case GenerateType.text:
        return text.trim();
      case GenerateType.url:
        return url.trim();
      case GenerateType.wifi:
        final auth = switch (wifiAuth) {
          WifiAuth.wpa => 'WPA',
          WifiAuth.wpa3 => 'WPA3',
          WifiAuth.wep => 'WEP',
          WifiAuth.nopass => 'nopass',
        };
        final ssid = _escapeWifiField(wifiSsid);
        final pass = _escapeWifiField(wifiPassword);
        return 'WIFI:T:$auth;S:$ssid;P:$pass;H:false;;';
      case GenerateType.email:
        if (!Validators.isValidEmail(emailAddress)) return '';
        return QrPayload.email(
          address: emailAddress,
          subject: emailSubject,
          body: emailBody,
        );
      case GenerateType.phone:
        if (!Validators.isValidPhone(phone)) return '';
        return QrPayload.phone(phone);
      case GenerateType.sms:
        if (!Validators.isValidPhone(smsNumber)) return '';
        return QrPayload.sms(smsNumber, smsMessage);
      case GenerateType.contact:
        if (contactName.trim().isEmpty) return '';
        if (!_optionalPhoneOk(contactPhone)) return '';
        if (!_optionalEmailOk(contactEmail)) return '';
        return QrPayload.vcard(
          name: contactName,
          phone: contactPhone,
          email: contactEmail,
          organization: contactOrganization,
        );
    }
  }

  static String _escapeWifiField(String value) {
    // Many scanners expect escaping for: \ ; , : "
    // Order matters: escape backslash first.
    return value
        .replaceAll(r'\', r'\\')
        .replaceAll(';', r'\;')
        .replaceAll(',', r'\,')
        .replaceAll(':', r'\:')
        .replaceAll('"', r'\"');
  }

  static const _unset = Object();

  GenerateState copyWith({
    GenerateType? type,
    Color? qrColor,
    String? text,
    String? url,
    String? wifiSsid,
    String? wifiPassword,
    WifiAuth? wifiAuth,
    Object? logoPath = _unset,
    String? emailAddress,
    String? emailSubject,
    String? emailBody,
    String? phone,
    String? smsNumber,
    String? smsMessage,
    String? contactName,
    String? contactPhone,
    String? contactEmail,
    String? contactOrganization,
  }) {
    return GenerateState(
      type: type ?? this.type,
      qrColor: qrColor ?? this.qrColor,
      text: text ?? this.text,
      url: url ?? this.url,
      wifiSsid: wifiSsid ?? this.wifiSsid,
      wifiPassword: wifiPassword ?? this.wifiPassword,
      wifiAuth: wifiAuth ?? this.wifiAuth,
      logoPath: identical(logoPath, _unset) ? this.logoPath : logoPath as String?,
      emailAddress: emailAddress ?? this.emailAddress,
      emailSubject: emailSubject ?? this.emailSubject,
      emailBody: emailBody ?? this.emailBody,
      phone: phone ?? this.phone,
      smsNumber: smsNumber ?? this.smsNumber,
      smsMessage: smsMessage ?? this.smsMessage,
      contactName: contactName ?? this.contactName,
      contactPhone: contactPhone ?? this.contactPhone,
      contactEmail: contactEmail ?? this.contactEmail,
      contactOrganization: contactOrganization ?? this.contactOrganization,
    );
  }
}

class GenerateViewModel extends Notifier<GenerateState> {
  final _picker = ImagePicker();

  @override
  GenerateState build() => const GenerateState(
        type: GenerateType.text,
        qrColor: Colors.black,
        text: '',
        url: '',
        wifiSsid: '',
        wifiPassword: '',
        wifiAuth: WifiAuth.wpa,
      );

  void setType(GenerateType type) => state = state.copyWith(type: type);

  void setText(String v) => state = state.copyWith(text: v);
  void setUrl(String v) => state = state.copyWith(url: v);
  void setWifiSsid(String v) => state = state.copyWith(wifiSsid: v);
  void setWifiPassword(String v) => state = state.copyWith(wifiPassword: v);
  void setEmailAddress(String v) => state = state.copyWith(emailAddress: v);
  void setEmailSubject(String v) => state = state.copyWith(emailSubject: v);
  void setEmailBody(String v) => state = state.copyWith(emailBody: v);
  void setPhone(String v) => state = state.copyWith(phone: v);
  void setSmsNumber(String v) => state = state.copyWith(smsNumber: v);
  void setSmsMessage(String v) => state = state.copyWith(smsMessage: v);
  void setContactName(String v) => state = state.copyWith(contactName: v);
  void setContactPhone(String v) => state = state.copyWith(contactPhone: v);
  void setContactEmail(String v) => state = state.copyWith(contactEmail: v);
  void setContactOrganization(String v) =>
      state = state.copyWith(contactOrganization: v);
  void setWifiAuth(WifiAuth v) {
    // If user selects "no password", clear any previously entered password.
    if (v == WifiAuth.nopass) {
      state = state.copyWith(wifiAuth: v, wifiPassword: '');
      return;
    }
    state = state.copyWith(wifiAuth: v);
  }

  void setQrColor(Color c) => state = state.copyWith(qrColor: c);

  Future<File?> pickLogoFromGallery() async {
    // Logo QR üzerinde küçük gösterilir: tam çözünürlüklü kamera fotoğrafını
    // (12-50 MP, onlarca MB bitmap) belleğe açmamak için seçimde küçültülür.
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 90,
    );
    if (file == null) return null;
    state = state.copyWith(logoPath: file.path);
    return File(file.path);
  }

  void removeLogo() => state = state.copyWith(logoPath: null);

  /// Resets premium customizations to the simplest QR: black modules, no logo.
  void resetCustomization() {
    state = state.copyWith(qrColor: Colors.black, logoPath: null);
  }

  Future<void> saveToHistoryIfValid() async {
    final data = state.data;
    if (data.trim().isEmpty) return;
    await ref.read(historyViewModelProvider.notifier).addGenerated(data);
  }
}

final generateViewModelProvider =
    NotifierProvider<GenerateViewModel, GenerateState>(GenerateViewModel.new);


