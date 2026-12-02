import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laporkita/core/constants/app_enums.dart';
import 'package:laporkita/core/theme/app_theme.dart';
import 'package:laporkita/screens/auth/login_screen.dart';
import 'package:laporkita/screens/auth/register_screen.dart';

Future<void> pumpLogin(
  WidgetTester tester, {
  UserRole role = UserRole.user,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightTheme,
      home: LoginScreen(role: role),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> tapMasuk(WidgetTester tester) async {
  final button = find.text('Masuk');
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pump();
}

Future<void> pumpRegister(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightTheme,
      home: const RegisterScreen(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> tapDaftar(WidgetTester tester) async {
  final button = find.text('Daftar');
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pump();
}

/// Urutan field Register: 0 nama, 1 email, 2 kata sandi, 3 konfirmasi.
Future<void> fillRegister(
  WidgetTester tester, {
  String name = '',
  String email = '',
  String password = '',
  String confirm = '',
}) async {
  final fields = find.byType(TextFormField);
  await tester.enterText(fields.at(0), name);
  await tester.enterText(fields.at(1), email);
  await tester.enterText(fields.at(2), password);
  await tester.enterText(fields.at(3), confirm);
}

void main() {
  group('LoginScreen - tampilan per peran', () {
    testWidgets('Warga: ada label peran dan tautan Daftar', (tester) async {
      await pumpLogin(tester);

      expect(find.text('Masuk sebagai Warga'), findsOneWidget);
      expect(find.text('Daftar di sini'), findsOneWidget);
    });

    testWidgets('Petugas: tanpa tautan Daftar, ada catatan administrator',
        (tester) async {
      await pumpLogin(tester, role: UserRole.admin);

      expect(find.text('Masuk sebagai Petugas / Admin'), findsOneWidget);
      expect(find.text('Daftar di sini'), findsNothing);
      expect(
        find.text('Akun petugas dikelola oleh administrator sistem.'),
        findsOneWidget,
      );
    });
  });

  group('LoginScreen - validasi form', () {
    testWidgets('submit kosong menampilkan error email dan kata sandi',
        (tester) async {
      await pumpLogin(tester);

      await tapMasuk(tester);

      expect(find.text('Email wajib diisi'), findsOneWidget);
      expect(find.text('Kata sandi wajib diisi'), findsOneWidget);
    });

    testWidgets('format email salah menampilkan pesan format tidak valid',
        (tester) async {
      await pumpLogin(tester);

      await tester.enterText(find.byType(TextFormField).at(0), 'abc');
      await tester.enterText(find.byType(TextFormField).at(1), '123456');
      await tapMasuk(tester);

      expect(find.text('Format email tidak valid'), findsOneWidget);
      expect(find.text('Kata sandi wajib diisi'), findsNothing);
    });

    testWidgets('kata sandi kurang dari 6 karakter ditolak', (tester) async {
      await pumpLogin(tester);

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'warga@mail.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), '12345');
      await tapMasuk(tester);

      expect(find.text('Kata sandi minimal 6 karakter'), findsOneWidget);
      expect(find.text('Email wajib diisi'), findsNothing);
      expect(find.text('Format email tidak valid'), findsNothing);
    });
  });

  group('RegisterScreen - tampilan', () {
    testWidgets('menampilkan judul, empat field, dan tombol Daftar',
        (tester) async {
      await pumpRegister(tester);

      expect(find.text('Daftar Akun'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(4));
      expect(find.text('Daftar'), findsOneWidget);
    });
  });

  group('RegisterScreen - validasi form', () {
    testWidgets('submit kosong menampilkan error semua field',
        (tester) async {
      await pumpRegister(tester);

      await tapDaftar(tester);

      expect(find.text('Nama lengkap wajib diisi'), findsOneWidget);
      expect(find.text('Email wajib diisi'), findsOneWidget);
      expect(find.text('Kata sandi wajib diisi'), findsOneWidget);
      expect(find.text('Konfirmasi kata sandi wajib diisi'), findsOneWidget);
    });

    testWidgets('format email salah ditolak', (tester) async {
      await pumpRegister(tester);

      await fillRegister(
        tester,
        name: 'Budi',
        email: 'abc',
        password: '123456',
        confirm: '123456',
      );
      await tapDaftar(tester);

      expect(find.text('Format email tidak valid'), findsOneWidget);
      expect(find.text('Nama lengkap wajib diisi'), findsNothing);
    });

    testWidgets('kata sandi kurang dari 6 karakter ditolak', (tester) async {
      await pumpRegister(tester);

      await fillRegister(
        tester,
        name: 'Budi',
        email: 'budi@mail.com',
        password: '12345',
        confirm: '12345',
      );
      await tapDaftar(tester);

      expect(find.text('Kata sandi minimal 6 karakter'), findsOneWidget);
      expect(find.text('Konfirmasi kata sandi tidak cocok'), findsNothing);
    });

    testWidgets('konfirmasi sandi tidak cocok menampilkan pesan error',
        (tester) async {
      await pumpRegister(tester);

      await fillRegister(
        tester,
        name: 'Budi',
        email: 'budi@mail.com',
        password: '123456',
        confirm: '654321',
      );
      await tapDaftar(tester);

      expect(find.text('Konfirmasi kata sandi tidak cocok'), findsOneWidget);
      expect(find.text('Kata sandi minimal 6 karakter'), findsNothing);
      expect(find.text('Email wajib diisi'), findsNothing);
    });
  });
}
