import 'validators.dart';

/// Taranan QR'daki iletişim içerikleri: telefon (`tel:`), e-posta (`mailto:`,
/// `MATMSG:`), SMS (`sms:`, `SMSTO:`) ve kişi kartı (vCard, `MECARD:`).
///
/// QR içeriği güvenilmez girdidir. Bu ayrıştırıcı bilerek dardır: yalnızca bu
/// biçimleri tanır, alanları doğrular ve uzunlukları sınırlar; başka her şey
/// (`intent:`, `javascript:`, `file:` ...) null döner. Açılacak adresler ham
/// metinden değil doğrulanmış alanlardan yeniden kurulur (bkz.
/// [QrPhone.dialUri], [QrEmail.composeUri], [QrSms.composeUri]); böylece
/// cc/bcc ya da başka parametreler sistem uygulamasına geçmez.
///
/// http/https bağlantıları SafeUrl, Wi‑Fi ağları WifiQr ile ayrıştırılır;
/// bu sınıf onlara dokunmaz.
sealed class QrContent {
  const QrContent();

  /// Bu biçimler için fazlasıyla yeterli; daha uzun girdi hiç işlenmez.
  static const maxRawLength = 4096;

  /// Kişi kartında tutulan en çok telefon / e-posta sayısı.
  static const maxContactEntries = 5;

  /// Okunur alanlar (geçmişte arama için).
  List<String> get fields;

  /// Tanınan bir iletişim içeriğiyse ayrıştırır; değilse ya da alanlar
  /// geçersizse null.
  static QrContent? parse(String raw) {
    final v = raw.trim();
    if (v.isEmpty || v.length > maxRawLength) return null;
    final head = (v.length > 12 ? v.substring(0, 12) : v).toUpperCase();
    if (head.startsWith('TEL:')) return _parseTel(v.substring(4));
    if (head.startsWith('MAILTO:')) return _parseMailto(v.substring(7));
    if (head.startsWith('SMSTO:')) return _parseSmsto(v.substring(6));
    if (head.startsWith('SMS:')) return _parseSmsUri(v.substring(4));
    if (head.startsWith('MATMSG:')) return _parseMatmsg(v.substring(7));
    if (head.startsWith('MECARD:')) return _parseMecard(v.substring(7));
    if (head.startsWith('BEGIN:VCARD')) return _parseVcard(v);
    return null;
  }

  // --- tel: -----------------------------------------------------------------

  static QrPhone? _parseTel(String body) {
    // "tel:+90...;ext=1" gibi parametreler ve "*#06#" gibi kodlar
    // isValidPhone'dan geçmez.
    final number = _percentDecode(body)?.trim();
    if (number == null || !Validators.isValidPhone(number)) return null;
    return QrPhone(number);
  }

  // --- e-posta --------------------------------------------------------------

  static QrEmail? _parseMailto(String rest) {
    final q = rest.indexOf('?');
    final address = _percentDecode(q < 0 ? rest : rest.substring(0, q))?.trim();
    // Birden çok alıcı ("a@x.com,b@y.com") isValidEmail'den geçmez.
    if (address == null || !Validators.isValidEmail(address)) return null;
    final params = _queryParams(q < 0 ? '' : rest.substring(q + 1));
    if (params == null) return null;
    return _buildEmail(address, params['subject'] ?? '', params['body'] ?? '');
  }

  /// `MATMSG:TO:adres;SUB:konu;BODY:metin;;` (ters eğik çizgiyle kaçışlı).
  static QrEmail? _parseMatmsg(String rest) {
    var to = '';
    var subject = '';
    var body = '';
    for (final part in _splitUnescaped(rest, ';')) {
      final c = part.indexOf(':');
      if (c <= 0) continue;
      final value = _unescape(part.substring(c + 1));
      switch (part.substring(0, c).trim().toUpperCase()) {
        case 'TO':
          to = value.trim();
        case 'SUB':
          subject = value;
        case 'BODY':
          body = value;
      }
    }
    if (!Validators.isValidEmail(to)) return null;
    return _buildEmail(to, subject, body);
  }

  static QrEmail? _buildEmail(String address, String subject, String body) {
    final s = _singleLine(subject);
    final b = _multiLine(body);
    if (s.length > Validators.maxSubjectLength) return null;
    if (b.length > Validators.maxMessageLength) return null;
    return QrEmail(address: address, subject: s, body: b);
  }

  // --- SMS ------------------------------------------------------------------

  /// `SMSTO:numara:mesaj` (mesajda ":" olabilir; ilk ":" ayırır).
  static QrSms? _parseSmsto(String rest) {
    final c = rest.indexOf(':');
    final number = (c < 0 ? rest : rest.substring(0, c)).trim();
    final message = c < 0 ? '' : rest.substring(c + 1);
    return _buildSms(number, message);
  }

  /// `sms:numara?body=mesaj`
  static QrSms? _parseSmsUri(String rest) {
    final q = rest.indexOf('?');
    final number = _percentDecode(q < 0 ? rest : rest.substring(0, q))?.trim();
    if (number == null) return null;
    final params = _queryParams(q < 0 ? '' : rest.substring(q + 1));
    if (params == null) return null;
    return _buildSms(number, params['body'] ?? '');
  }

  static QrSms? _buildSms(String number, String message) {
    // Birden çok alıcı ("123,456") isValidPhone'dan geçmez.
    if (!Validators.isValidPhone(number)) return null;
    final m = _multiLine(message);
    if (m.length > Validators.maxMessageLength) return null;
    return QrSms(number: number, message: m);
  }

  // --- kişi kartı -----------------------------------------------------------

  /// `MECARD:N:Soyad,Ad;TEL:...;EMAIL:...;ORG:...;;`
  static QrContact? _parseMecard(String rest) {
    final builder = _ContactBuilder();
    for (final part in _splitUnescaped(rest, ';')) {
      final c = part.indexOf(':');
      if (c <= 0) continue;
      final raw = part.substring(c + 1);
      switch (part.substring(0, c).trim().toUpperCase()) {
        case 'N':
          // "Soyad,Ad" → "Ad Soyad"
          final names = _splitUnescaped(raw, ',').map(_unescape).toList();
          builder.name = names.length >= 2
              ? '${names.sublist(1).join(' ')} ${names.first}'
              : names.first;
        case 'TEL':
          builder.addPhone(_unescape(raw));
        case 'EMAIL':
          builder.addEmail(_unescape(raw));
        case 'ORG':
          builder.organization = _unescape(raw);
      }
    }
    return builder.build();
  }

  /// vCard 2.1 / 3.0 / 4.0: FN, N, ORG, TEL, EMAIL okunur; gerisi atlanır.
  static QrContact? _parseVcard(String v) {
    final lines = _unfoldVcard(v);
    if (lines.isEmpty || lines.first.trim().toUpperCase() != 'BEGIN:VCARD') {
      return null;
    }
    final builder = _ContactBuilder();
    var formattedName = '';
    var structuredName = '';
    for (final line in lines.skip(1)) {
      final c = line.indexOf(':');
      if (c <= 0) continue;
      final params = line.substring(0, c).toUpperCase().split(';');
      var property = params.first.trim();
      // "item1.TEL" gibi grup önekleri.
      final dot = property.lastIndexOf('.');
      if (dot >= 0) property = property.substring(dot + 1);
      if (property == 'END') break;
      // Kodlanmış değerler (2.1 QUOTED-PRINTABLE, BASE64 fotoğraf) atlanır.
      if (params.skip(1).any((p) =>
          p.startsWith('ENCODING') || p == 'QUOTED-PRINTABLE' || p == 'BASE64')) {
        continue;
      }
      final value = line.substring(c + 1);
      switch (property) {
        case 'FN':
          formattedName = _vcardUnescape(value);
        case 'N':
          // Soyad;Ad;İkinci ad;Önek;Sonek → "Önek Ad İkinci ad Soyad Sonek"
          final n = _splitUnescaped(value, ';').map(_vcardUnescape).toList();
          String at(int i) => i < n.length ? n[i].trim() : '';
          structuredName = [at(3), at(1), at(2), at(0), at(4)]
              .where((e) => e.isNotEmpty)
              .join(' ');
        case 'ORG':
          builder.organization = _splitUnescaped(value, ';')
              .map(_vcardUnescape)
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .join(', ');
        case 'TEL':
          var tel = _vcardUnescape(value).trim();
          // vCard 4.0: "TEL;VALUE=uri:tel:+90..."
          if (tel.toLowerCase().startsWith('tel:')) tel = tel.substring(4);
          builder.addPhone(tel);
        case 'EMAIL':
          builder.addEmail(_vcardUnescape(value));
      }
    }
    builder.name =
        _singleLine(formattedName).isNotEmpty ? formattedName : structuredName;
    return builder.build();
  }

  static List<String> _unfoldVcard(String v) {
    final out = <String>[];
    final raw = v.replaceAll('\r\n', '\n').replaceAll('\r', '\n').split('\n');
    for (final line in raw) {
      // Katlanmış satır: boşluk ya da sekmeyle başlayan satır öncekinin devamı.
      if (out.isNotEmpty && (line.startsWith(' ') || line.startsWith('\t'))) {
        out[out.length - 1] = out.last + line.substring(1);
      } else {
        out.add(line);
      }
    }
    return out;
  }

  // --- yardımcılar ----------------------------------------------------------

  /// Denetim karakterleri (satır sonu ve sekme hariç), DEL, C1 ve yön
  /// değiştirme (bidi) karakterleri: görünen metni ters çevirip kullanıcıyı
  /// yanıltabilir.
  static final _unsafeChars = RegExp(
    r'[\x00-\x08\x0B-\x1F\x7F-\x9F\u200E\u200F\u202A-\u202E\u2066-\u2069]',
  );
  static final _lineBreaks = RegExp(r'\s*\n\s*');

  static String _multiLine(String s) => s.replaceAll(_unsafeChars, '').trim();

  static String _singleLine(String s) =>
      _multiLine(s).replaceAll(_lineBreaks, ' ');

  static String? _percentDecode(String s) {
    try {
      // decodeComponent "+"yı boşluğa çevirmez (mailto: RFC 6068'e uygun).
      return Uri.decodeComponent(s);
    } catch (_) {
      return null;
    }
  }

  /// Yalnızca `subject` ve `body` okunur (cc, bcc, to vb. yok sayılır).
  /// Bozuk yüzde kodlamasında null.
  static Map<String, String>? _queryParams(String query) {
    final out = <String, String>{};
    if (query.isEmpty) return out;
    for (final pair in query.split('&')) {
      final eq = pair.indexOf('=');
      if (eq <= 0) continue;
      final key = pair.substring(0, eq).toLowerCase();
      if (key != 'subject' && key != 'body') continue;
      final value = _percentDecode(pair.substring(eq + 1));
      if (value == null) return null;
      out[key] = value;
    }
    return out;
  }

  /// [sep] ile böler; ters eğik çizgiyle kaçırılmış ayırıcıları atlar.
  /// Kaçışlar korunur, değer sonra bir kez çözülür (bkz. WifiQr).
  static List<String> _splitUnescaped(String input, String sep) {
    final out = <String>[];
    final buf = StringBuffer();
    var escaping = false;
    for (var i = 0; i < input.length; i++) {
      final ch = input[i];
      if (escaping) {
        buf
          ..write(r'\')
          ..write(ch);
        escaping = false;
      } else if (ch == r'\') {
        escaping = true;
      } else if (ch == sep) {
        out.add(buf.toString());
        buf.clear();
      } else {
        buf.write(ch);
      }
    }
    out.add(buf.toString());
    return out;
  }

  /// MECARD / MATMSG kaçışı: "\x" → "x".
  static String _unescape(String input) => _unescapeWith(input, (ch) => ch);

  /// vCard kaçışı: "\n" / "\N" satır sonu, diğer "\x" → "x".
  static String _vcardUnescape(String input) =>
      _unescapeWith(input, (ch) => ch == 'n' || ch == 'N' ? '\n' : ch);

  static String _unescapeWith(String input, String Function(String) map) {
    final buf = StringBuffer();
    var escaping = false;
    for (var i = 0; i < input.length; i++) {
      final ch = input[i];
      if (escaping) {
        buf.write(map(ch));
        escaping = false;
      } else if (ch == r'\') {
        escaping = true;
      } else {
        buf.write(ch);
      }
    }
    return buf.toString();
  }
}

/// Telefon numarası (`tel:`).
class QrPhone extends QrContent {
  const QrPhone(this.number);

  /// Doğrulanmış, QR'da yazıldığı biçimde numara (ör. "+90 555 123 45 67").
  final String number;

  /// Çeviriciyi açan adres; yalnızca "+" ve rakamlar.
  Uri get dialUri =>
      Uri(scheme: 'tel', path: Validators.normalizePhone(number));

  @override
  List<String> get fields => [number];
}

/// E-posta (`mailto:` ya da `MATMSG:`).
class QrEmail extends QrContent {
  const QrEmail({required this.address, this.subject = '', this.body = ''});

  final String address;
  final String subject;
  final String body;

  /// E-posta uygulamasında yeni ileti açan adres (RFC 6068). Konu ve gövde
  /// yüzde kodlanır; boşluk "+" değil "%20", satır sonu "%0D%0A" olur.
  Uri get composeUri {
    final params = [
      if (subject.isNotEmpty) 'subject=${Uri.encodeComponent(subject)}',
      if (body.isNotEmpty)
        'body=${Uri.encodeComponent(body.replaceAll('\r\n', '\n').replaceAll('\n', '\r\n'))}',
    ];
    return Uri(
      scheme: 'mailto',
      path: address,
      query: params.isEmpty ? null : params.join('&'),
    );
  }

  @override
  List<String> get fields => [address, subject, body];
}

/// SMS (`SMSTO:` ya da `sms:`).
class QrSms extends QrContent {
  const QrSms({required this.number, this.message = ''});

  final String number;
  final String message;

  /// Mesajlaşma uygulamasında yeni ileti açan adres.
  Uri get composeUri => Uri(
        scheme: 'sms',
        path: Validators.normalizePhone(number),
        query: message.isEmpty ? null : 'body=${Uri.encodeComponent(message)}',
      );

  /// Aynı numara için çevirici.
  QrPhone get phone => QrPhone(number);

  @override
  List<String> get fields => [number, message];
}

/// Kişi kartı (vCard ya da `MECARD:`). Geçersiz ya da çok uzun alanlar atlanır.
class QrContact extends QrContent {
  const QrContact({
    this.name = '',
    this.organization = '',
    this.phones = const [],
    this.emails = const [],
  });

  final String name;
  final String organization;
  final List<String> phones;
  final List<String> emails;

  @override
  List<String> get fields => [name, organization, ...phones, ...emails];
}

class _ContactBuilder {
  String name = '';
  String organization = '';
  final phones = <String>[];
  final emails = <String>[];

  void addPhone(String value) {
    final v = value.trim();
    if (!Validators.isValidPhone(v)) return;
    if (phones.length >= QrContent.maxContactEntries || phones.contains(v)) {
      return;
    }
    phones.add(v);
  }

  void addEmail(String value) {
    final v = value.trim();
    if (!Validators.isValidEmail(v)) return;
    if (emails.length >= QrContent.maxContactEntries || emails.contains(v)) {
      return;
    }
    emails.add(v);
  }

  QrContact? build() {
    var n = QrContent._singleLine(name);
    if (n.length > Validators.maxNameLength) n = '';
    var o = QrContent._singleLine(organization);
    if (o.length > Validators.maxNameLength) o = '';
    if (n.isEmpty && o.isEmpty && phones.isEmpty && emails.isEmpty) return null;
    return QrContact(
      name: n,
      organization: o,
      phones: List.unmodifiable(phones),
      emails: List.unmodifiable(emails),
    );
  }
}

/// Oluşturma ekranının QR içerikleri. Girdiler önceden doğrulanmış olmalı
/// (bkz. [Validators]); bu sınıf yalnızca biçimler ve kaçırır.
class QrPayload {
  QrPayload._();

  /// E-posta için `mailto:` (RFC 6068) seçildi, MATMSG değil: standart bir
  /// adres olduğundan MATMSG'yi tanımayan okuyucular (ör. yerleşik kamera
  /// uygulamaları) da e-posta uygulamasını açar.
  static String email({
    required String address,
    String subject = '',
    String body = '',
  }) {
    return QrEmail(
      address: address.trim(),
      subject: subject.trim(),
      body: body.trim(),
    ).composeUri.toString();
  }

  static String phone(String number) =>
      'tel:${Validators.normalizePhone(number)}';

  /// `SMSTO:numara:mesaj`. Mesajın kaçış kuralı yok: ilk ":" numarayı ayırır,
  /// sonrası olduğu gibi mesajdır.
  static String sms(String number, String message) {
    final m = message.trim().replaceAll('\r\n', '\n');
    return 'SMSTO:${Validators.normalizePhone(number)}:$m';
  }

  /// vCard 3.0 (RFC 2426). Satır sonu CRLF; metin alanları [escapeVcard] ile
  /// kaçırılır. Ad "Ad Soyad" biçiminde verilir; son sözcük soyad sayılır.
  static String vcard({
    required String name,
    String phone = '',
    String email = '',
    String organization = '',
  }) {
    final n = name.trim();
    final space = n.lastIndexOf(' ');
    final family = space < 0 ? '' : n.substring(space + 1);
    final given = space < 0 ? n : n.substring(0, space).trim();
    final org = organization.trim();
    final tel = phone.trim();
    final mail = email.trim();
    return [
      'BEGIN:VCARD',
      'VERSION:3.0',
      'N:${escapeVcard(family)};${escapeVcard(given)};;;',
      'FN:${escapeVcard(n)}',
      if (org.isNotEmpty) 'ORG:${escapeVcard(org)}',
      if (tel.isNotEmpty) 'TEL;TYPE=CELL:${escapeVcard(tel)}',
      if (mail.isNotEmpty) 'EMAIL:${escapeVcard(mail)}',
      'END:VCARD',
    ].join('\r\n');
  }

  /// vCard metin kaçışı: "\" → "\\", ";" → "\;", "," → "\,", satır sonu → "\n".
  static String escapeVcard(String value) {
    return value
        .replaceAll(r'\', r'\\')
        .replaceAll(';', r'\;')
        .replaceAll(',', r'\,')
        .replaceAll('\r\n', r'\n')
        .replaceAll('\n', r'\n')
        .replaceAll('\r', r'\n');
  }
}
