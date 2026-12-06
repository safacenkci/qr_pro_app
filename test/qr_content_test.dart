import 'dart:ui' show Color;

import 'package:flutter_test/flutter_test.dart';

import 'package:qr_pro_app/utils/qr_content.dart';
import 'package:qr_pro_app/utils/validators.dart';
import 'package:qr_pro_app/viewmodels/generate_viewmodel.dart';

GenerateState _state(
  GenerateType type, {
  String emailAddress = '',
  String emailSubject = '',
  String emailBody = '',
  String phone = '',
  String smsNumber = '',
  String smsMessage = '',
  String contactName = '',
  String contactPhone = '',
  String contactEmail = '',
  String contactOrganization = '',
}) {
  return GenerateState(
    type: type,
    qrColor: const Color(0xFF000000),
    text: '',
    url: '',
    wifiSsid: '',
    wifiPassword: '',
    wifiAuth: WifiAuth.wpa,
    emailAddress: emailAddress,
    emailSubject: emailSubject,
    emailBody: emailBody,
    phone: phone,
    smsNumber: smsNumber,
    smsMessage: smsMessage,
    contactName: contactName,
    contactPhone: contactPhone,
    contactEmail: contactEmail,
    contactOrganization: contactOrganization,
  );
}

void main() {
  group('Validators', () {
    test('telefon', () {
      for (final ok in ['+90 555 123 45 67', '(0212) 555-12-12', '112', '+1-800-555-0199']) {
        expect(Validators.isValidPhone(ok), isTrue, reason: ok);
      }
      for (final bad in [
        '',
        '12',
        '*#06#',
        '+90 555 123 45 67#',
        '555;ext=1',
        '90+555',
        'abc123',
        '123,456',
        '1' * 21,
        '1 ' * 17,
      ]) {
        expect(Validators.isValidPhone(bad), isFalse, reason: bad);
      }
      expect(Validators.normalizePhone(' +90 (555) 123-45 67 '), '+905551234567');
    });

    test('e-posta', () {
      for (final ok in ['a@b.co', 'ad.soyad+etiket@alt.alan-adi.com.tr']) {
        expect(Validators.isValidEmail(ok), isTrue, reason: ok);
      }
      for (final bad in [
        '',
        'a@b',
        '@b.com',
        'a@@b.com',
        'a b@c.com',
        'a@b.com,c@d.com',
        'a%40@b.com',
        'ağ@b.com',
        'a@-b.com',
        'a@b.com?cc=x@y.com',
        '${'a' * 65}@b.com',
        'a@${'b' * 250}.com',
      ]) {
        expect(Validators.isValidEmail(bad), isFalse, reason: bad);
      }
    });
  });

  group('QR içeriği üretimi', () {
    test('telefon: tel: ve yalnızca rakamlar', () {
      expect(_state(GenerateType.phone, phone: '+90 555 123 45 67').data,
          'tel:+905551234567');
      expect(_state(GenerateType.phone, phone: '*#06#').data, '');
      expect(_state(GenerateType.phone).data, '');
    });

    test('SMS: SMSTO:numara:mesaj, mesajdaki ":" korunur', () {
      expect(
        _state(GenerateType.sms,
                smsNumber: '0555 123 45 67', smsMessage: ' Saat: 10:30 ')
            .data,
        'SMSTO:05551234567:Saat: 10:30',
      );
      expect(_state(GenerateType.sms, smsNumber: '0555').data, 'SMSTO:0555:');
      expect(_state(GenerateType.sms, smsNumber: 'x', smsMessage: 'a').data, '');
    });

    test('e-posta: mailto, konu ve gövde yüzde kodlu', () {
      final data = _state(
        GenerateType.email,
        emailAddress: ' ali@example.com ',
        emailSubject: 'Merhaba dünya & ?',
        emailBody: 'Satır 1\nSatır 2 + %',
      ).data;
      expect(
        data,
        'mailto:ali@example.com'
        '?subject=Merhaba%20d%C3%BCnya%20%26%20%3F'
        '&body=Sat%C4%B1r%201%0D%0ASat%C4%B1r%202%20%2B%20%25',
      );
      expect(_state(GenerateType.email, emailAddress: 'ali@example.com').data,
          'mailto:ali@example.com');
      expect(_state(GenerateType.email, emailAddress: 'gecersiz').data, '');
    });

    test('vCard 3.0: alanlar ve kaçış', () {
      final data = _state(
        GenerateType.contact,
        contactName: r'Ali; Veli, \Can',
        contactPhone: '+90 555 123 45 67',
        contactEmail: 'ali@example.com',
        contactOrganization: 'Şirket; A.Ş.,\nİstanbul',
      ).data;
      expect(
        data,
        [
          'BEGIN:VCARD',
          'VERSION:3.0',
          r'N:\\Can;Ali\; Veli\,;;;',
          r'FN:Ali\; Veli\, \\Can',
          r'ORG:Şirket\; A.Ş.\,\nİstanbul',
          'TEL;TYPE=CELL:+90 555 123 45 67',
          'EMAIL:ali@example.com',
          'END:VCARD',
        ].join('\r\n'),
      );
    });

    test('vCard: ad zorunlu, isteğe bağlı alanlar doluysa geçerli olmalı', () {
      expect(_state(GenerateType.contact, contactPhone: '112').data, '');
      expect(
          _state(GenerateType.contact, contactName: 'Ali', contactPhone: '1#')
              .data,
          '');
      expect(
          _state(GenerateType.contact, contactName: 'Ali', contactEmail: 'x@')
              .data,
          '');
      final only = _state(GenerateType.contact, contactName: 'Ali').data;
      expect(only, contains('N:;Ali;;;'));
      expect(only, isNot(contains('TEL')));
      expect(only, isNot(contains('EMAIL')));
      expect(only, isNot(contains('ORG')));
    });

    test('üretilen içerik ayrıştırınca aynı değerleri verir', () {
      final phone = QrContent.parse(
          _state(GenerateType.phone, phone: '+90 555 123 45 67').data);
      expect((phone! as QrPhone).number, '+905551234567');

      final sms = QrContent.parse(_state(GenerateType.sms,
              smsNumber: '05551234567', smsMessage: 'a:b\nc')
          .data)! as QrSms;
      expect(sms.number, '05551234567');
      expect(sms.message, 'a:b\nc');

      final email = QrContent.parse(_state(GenerateType.email,
              emailAddress: 'ali@example.com',
              emailSubject: 'Konu & ?=',
              emailBody: 'Satır 1\nSatır 2 + %')
          .data)! as QrEmail;
      expect(email.address, 'ali@example.com');
      expect(email.subject, 'Konu & ?=');
      expect(email.body, 'Satır 1\nSatır 2 + %');

      final contact = QrContent.parse(_state(GenerateType.contact,
              contactName: r'Ali; Veli, \Can',
              contactPhone: '+90 555 123 45 67',
              contactEmail: 'ali@example.com',
              contactOrganization: 'Şirket; A.Ş.')
          .data)! as QrContact;
      expect(contact.name, r'Ali; Veli, \Can');
      expect(contact.organization, 'Şirket; A.Ş.');
      expect(contact.phones, ['+90 555 123 45 67']);
      expect(contact.emails, ['ali@example.com']);
    });
  });

  group('QrContent.parse', () {
    test('tel:', () {
      final p = QrContent.parse('TEL:+90%20555%20123%2045%2067')! as QrPhone;
      expect(p.number, '+90 555 123 45 67');
      expect(p.dialUri.toString(), 'tel:+905551234567');
    });

    test('mailto: yalnızca konu ve gövde alınır, cc/bcc atılır', () {
      final e = QrContent.parse(
        'mailto:ali@example.com?cc=kotu@x.com&subject=Merhaba%20d%C3%BCnya'
        '&bcc=b@x.com&body=a+b%0D%0Ac',
      )! as QrEmail;
      expect(e.address, 'ali@example.com');
      expect(e.subject, 'Merhaba dünya');
      expect(e.body, 'a+b\nc');
      expect(e.composeUri.toString(),
          'mailto:ali@example.com?subject=Merhaba%20d%C3%BCnya&body=a%2Bb%0D%0Ac');
    });

    test('MATMSG', () {
      final e = QrContent.parse(
        r'MATMSG:TO:ali@example.com;SUB:Toplantı\; saat 10\:30;BODY:Selam\\;;',
      )! as QrEmail;
      expect(e.address, 'ali@example.com');
      expect(e.subject, 'Toplantı; saat 10:30');
      expect(e.body, r'Selam\');
    });

    test('SMSTO ve sms:', () {
      final a = QrContent.parse('smsto:+905551234567:Merhaba: dünya')! as QrSms;
      expect(a.number, '+905551234567');
      expect(a.message, 'Merhaba: dünya');
      expect(a.composeUri.toString(),
          'sms:+905551234567?body=Merhaba%3A%20d%C3%BCnya');

      final b = QrContent.parse('sms:0555 123 45 67?body=Selam%21')! as QrSms;
      expect(b.number, '0555 123 45 67');
      expect(b.message, 'Selam!');
      expect(b.composeUri.toString(), 'sms:05551234567?body=Selam!');

      final c = QrContent.parse('SMSTO:112')! as QrSms;
      expect(c.message, '');
      expect(c.composeUri.toString(), 'sms:112');
    });

    test('vCard: katlanmış satır, grup öneki, birden çok alan', () {
      final c = QrContent.parse(
        'BEGIN:VCARD\r\n'
        'VERSION:3.0\r\n'
        r'N:Yılmaz;Ayşe;Nur;Dr.;' '\r\n'
        r'ORG:Örnek A\, Ş.;Ar-Ge' '\r\n'
        'item1.TEL;TYPE=CELL:+90 555 111 22 33\r\n'
        'TEL;TYPE=WORK:(0212) 555-12-12\r\n'
        'TEL:*#06#\r\n'
        'EMAIL;TYPE=INTERNET:ayse@exa\r\n'
        ' mple.com\r\n'
        'EMAIL:gecersiz\r\n'
        'PHOTO;ENCODING=b;TYPE=JPEG:AAAA\r\n'
        'END:VCARD',
      )! as QrContact;
      expect(c.name, 'Dr. Ayşe Nur Yılmaz');
      expect(c.organization, 'Örnek A, Ş., Ar-Ge');
      expect(c.phones, ['+90 555 111 22 33', '(0212) 555-12-12']);
      expect(c.emails, ['ayse@example.com']);
    });

    test('vCard 4.0 tel: değeri ve FN önceliği', () {
      final c = QrContent.parse(
        'BEGIN:VCARD\nVERSION:4.0\nFN:Ali Veli\nN:Veli;Ali;;;\n'
        'TEL;VALUE=uri:tel:+905551234567\nEND:VCARD',
      )! as QrContact;
      expect(c.name, 'Ali Veli');
      expect(c.phones, ['+905551234567']);
    });

    test('MECARD', () {
      final c = QrContent.parse(
        r'MECARD:N:Yılmaz,Ayşe;TEL:+905551112233;EMAIL:ayse@example.com;'
        r'ORG:Örnek\; Ltd;ADR:x;;',
      )! as QrContact;
      expect(c.name, 'Ayşe Yılmaz');
      expect(c.phones, ['+905551112233']);
      expect(c.emails, ['ayse@example.com']);
      expect(c.organization, 'Örnek; Ltd');
    });

    test('kişi kartında çok uzun ya da fazla alanlar atlanır', () {
      final tels = List.generate(8, (i) => 'TEL:+90555000000$i').join('\n');
      final c = QrContent.parse(
        'BEGIN:VCARD\nFN:${'a' * 201}\nORG:Kurum\n$tels\nEND:VCARD',
      )! as QrContact;
      expect(c.name, '');
      expect(c.organization, 'Kurum');
      expect(c.phones.length, QrContent.maxContactEntries);
    });

    test('görünen metinden denetim ve yön karakterleri temizlenir', () {
      final rlo = String.fromCharCode(0x202E);
      final nul = String.fromCharCode(0);
      final c = QrContent.parse(
        'BEGIN:VCARD\nFN:Ali${rlo}moc.knab$nul\nTEL:112\nEND:VCARD',
      )! as QrContact;
      expect(c.name, 'Alimoc.knab');
      final s = QrContent.parse('SMSTO:112:a$rlo\r\nb')! as QrSms;
      expect(s.message, 'a\nb');
    });

    test('tanınmayan, tehlikeli ya da bozuk girdiler null', () {
      for (final raw in [
        '',
        'düz metin',
        'https://example.com',
        'WIFI:T:WPA;S:ag;P:parola;;',
        'intent://scan/#Intent;scheme=zxing;package=com.x;end',
        'intent:tel:112#Intent;end',
        'javascript:alert(1)',
        'javascript:location="tel:112"',
        'file:///sdcard/x',
        'content://com.android.contacts/contacts',
        'market://details?id=com.x',
        'tel:',
        'tel:*#06#',
        'tel:%2A%2306%23',
        'tel:+90555;ext=1',
        'tel:112?x=1',
        'tel:javascript:alert(1)',
        'tel:%E0%A4%A',
        'tel:${'1' * 21}',
        'mailto:',
        'mailto:gecersiz',
        'mailto:a@b.com,c@d.com',
        'mailto:a@b.com%2Cc@d.com',
        'mailto:?to=a@b.com',
        'mailto:a@b.com?subject=%E0%A4%A',
        'mailto:a@b.com?subject=${'x' * (Validators.maxSubjectLength + 1)}',
        'mailto:a@b.com?body=${'x' * (Validators.maxMessageLength + 1)}',
        'MATMSG:TO:gecersiz;SUB:x;;',
        'MATMSG:SUB:x;BODY:y;;',
        'SMSTO:',
        'SMSTO:abc:mesaj',
        'SMSTO:123,456:mesaj',
        'SMSTO:112:${'x' * (Validators.maxMessageLength + 1)}',
        'sms:',
        'sms:*100#',
        'smsto:intent://x',
        'MECARD:;;',
        'MECARD:N:;TEL:abc;EMAIL:x;;',
        'BEGIN:VCARD\nEND:VCARD',
        'BEGIN:VCARDX\nFN:Ali\nEND:VCARD',
        'BEGIN:VCARD\nFN:${'a' * QrContent.maxRawLength}\nEND:VCARD',
        'TEL:+90555${' ' * QrContent.maxRawLength}1',
      ]) {
        expect(QrContent.parse(raw), isNull, reason: raw);
      }
    });

    test('açılacak adresler yalnızca tel/mailto/sms', () {
      for (final raw in [
        'tel:112',
        'mailto:a@b.com?subject=x',
        'SMSTO:112:x',
        'sms:112?body=x',
      ]) {
        final c = QrContent.parse(raw)!;
        final uri = switch (c) {
          QrPhone() => c.dialUri,
          QrEmail() => c.composeUri,
          QrSms() => c.composeUri,
          QrContact() => throw StateError('beklenmedik'),
        };
        expect({'tel', 'mailto', 'sms'}, contains(uri.scheme), reason: raw);
      }
    });
  });
}
