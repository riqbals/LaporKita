import 'package:flutter_test/flutter_test.dart';

// TODO: sesuaikan nama package (lihat `name:` di pubspec.yaml) dan path file
// tempat FormValidators berada.
import 'package:laporkita/core/utils/form_validators.dart';

void main() {
  group('FormValidators.requiredField', () {
    test('mengembalikan null untuk input valid', () {
      expect(FormValidators.requiredField('Judul aduan', 'Judul'), isNull);
    });

    test('error untuk input null', () {
      expect(
        FormValidators.requiredField(null, 'Judul'),
        'Judul wajib diisi',
      );
    });

    test('error untuk string kosong', () {
      expect(
        FormValidators.requiredField('', 'Judul'),
        'Judul wajib diisi',
      );
    });

    test('error untuk string yang hanya berisi spasi', () {
      expect(
        FormValidators.requiredField('   ', 'Deskripsi'),
        'Deskripsi wajib diisi',
      );
    });

    test('nama field dipakai dalam pesan error', () {
      expect(
        FormValidators.requiredField('', 'Lokasi'),
        'Lokasi wajib diisi',
      );
    });
  });

  group('FormValidators.email', () {
    test('mengembalikan null untuk email valid', () {
      expect(FormValidators.email('warga@mail.com'), isNull);
    });

    test('spasi di awal/akhir di-trim sebelum divalidasi', () {
      expect(FormValidators.email('  warga@mail.com  '), isNull);
    });

    test('error untuk input null', () {
      expect(FormValidators.email(null), 'Email wajib diisi');
    });

    test('error untuk string kosong', () {
      expect(FormValidators.email(''), 'Email wajib diisi');
    });

    test('error untuk string yang hanya berisi spasi', () {
      expect(FormValidators.email('   '), 'Email wajib diisi');
    });

    test('error untuk email tanpa @', () {
      expect(FormValidators.email('wargamail.com'), 'Format email tidak valid');
    });

    test('error untuk email tanpa domain', () {
      expect(FormValidators.email('warga@'), 'Format email tidak valid');
    });

    test('error untuk email tanpa titik pada domain', () {
      expect(FormValidators.email('warga@mail'), 'Format email tidak valid');
    });

    test('error untuk email dengan spasi di tengah', () {
      expect(
        FormValidators.email('war ga@mail.com'),
        'Format email tidak valid',
      );
    });
  });

  group('FormValidators.password', () {
    test('mengembalikan null untuk password 6 karakter (batas minimum)', () {
      expect(FormValidators.password('abc123'), isNull);
    });

    test('mengembalikan null untuk password lebih dari 6 karakter', () {
      expect(FormValidators.password('rahasia123'), isNull);
    });

    test('error untuk input null', () {
      expect(FormValidators.password(null), 'Kata sandi wajib diisi');
    });

    test('error untuk string kosong', () {
      expect(FormValidators.password(''), 'Kata sandi wajib diisi');
    });

    test('error untuk password 5 karakter', () {
      expect(
        FormValidators.password('abc12'),
        'Kata sandi minimal 6 karakter',
      );
    });

    test('error untuk password 1 karakter', () {
      expect(
        FormValidators.password('a'),
        'Kata sandi minimal 6 karakter',
      );
    });
  });

  group('FormValidators.confirmPassword', () {
    test('mengembalikan null jika sama dengan password asli', () {
      expect(FormValidators.confirmPassword('abc123', 'abc123'), isNull);
    });

    test('error untuk input null', () {
      expect(
        FormValidators.confirmPassword(null, 'abc123'),
        'Konfirmasi kata sandi wajib diisi',
      );
    });

    test('error untuk string kosong', () {
      expect(
        FormValidators.confirmPassword('', 'abc123'),
        'Konfirmasi kata sandi wajib diisi',
      );
    });

    test('error jika tidak cocok dengan password asli', () {
      expect(
        FormValidators.confirmPassword('abc124', 'abc123'),
        'Konfirmasi kata sandi tidak cocok',
      );
    });

    test('case-sensitive: huruf besar/kecil dibedakan', () {
      expect(
        FormValidators.confirmPassword('ABC123', 'abc123'),
        'Konfirmasi kata sandi tidak cocok',
      );
    });
  });

  // TODO: group('UserModel') dan group('ComplaintModel') ditambahkan setelah
  // kode modelnya tersedia.
}
