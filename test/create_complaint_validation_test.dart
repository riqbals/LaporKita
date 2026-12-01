import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laporkita/core/theme/app_theme.dart';
import 'package:laporkita/screens/user/complaint/create_complaint_screen.dart';

Future<void> pumpCreateComplaint(
  WidgetTester tester, {
  String? initialCategoryTitle,
}) async {
  // Layar tinggi supaya seluruh form (termasuk tombol Kirim) tampil tanpa scroll.
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.lightTheme,
      home: CreateComplaintScreen(initialCategoryTitle: initialCategoryTitle),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> tapKirim(WidgetTester tester) async {
  // Lepas fokus agar field yang aktif tidak menggulirkan layar kembali.
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();

  final button = find.text('Kirim Pengaduan');
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pump();
}

/// Urutan field teks: 0 judul, 1 deskripsi, 2 lokasi.
Finder textField(int index) => find.byType(TextFormField).at(index);

void main() {
  group('CreateComplaintScreen - validasi form', () {
    testWidgets('submit kosong menampilkan error semua field wajib',
        (tester) async {
      await pumpCreateComplaint(tester);

      await tapKirim(tester);

      expect(find.text('Judul pengaduan wajib diisi'), findsOneWidget);
      expect(find.text('Silakan pilih kategori.'), findsOneWidget);
      expect(find.text('Deskripsi pengaduan wajib diisi'), findsOneWidget);
      expect(find.text('Lokasi kejadian wajib diisi'), findsOneWidget);
    });

    testWidgets('input hanya spasi dianggap kosong', (tester) async {
      await pumpCreateComplaint(tester);

      await tester.enterText(textField(0), '   ');
      await tester.enterText(textField(1), '   ');
      await tester.enterText(textField(2), '   ');
      await tapKirim(tester);

      expect(find.text('Judul pengaduan wajib diisi'), findsOneWidget);
      expect(find.text('Deskripsi pengaduan wajib diisi'), findsOneWidget);
      expect(find.text('Lokasi kejadian wajib diisi'), findsOneWidget);
    });

    testWidgets('field yang sudah diisi tidak menampilkan error',
        (tester) async {
      await pumpCreateComplaint(tester);

      await tester.enterText(textField(0), 'Jalan berlubang');
      await tapKirim(tester);

      expect(find.text('Judul pengaduan wajib diisi'), findsNothing);
      expect(find.text('Silakan pilih kategori.'), findsOneWidget);
      expect(find.text('Deskripsi pengaduan wajib diisi'), findsOneWidget);
      expect(find.text('Lokasi kejadian wajib diisi'), findsOneWidget);
    });

    testWidgets('semua teks terisi tetapi kategori belum dipilih',
        (tester) async {
      await pumpCreateComplaint(tester);

      await tester.enterText(textField(0), 'Jalan berlubang');
      await tester.enterText(textField(1), 'Lubang besar di depan sekolah');
      await tester.enterText(textField(2), 'Jl. Merdeka No. 1');
      await tapKirim(tester);

      expect(find.text('Silakan pilih kategori.'), findsOneWidget);
      expect(find.text('Judul pengaduan wajib diisi'), findsNothing);
      expect(find.text('Deskripsi pengaduan wajib diisi'), findsNothing);
      expect(find.text('Lokasi kejadian wajib diisi'), findsNothing);
    });

    testWidgets('kategori terpilih dari Beranda tidak memicu error kategori',
        (tester) async {
      await pumpCreateComplaint(
        tester,
        initialCategoryTitle: 'Penerangan Jalan',
      );

      await tapKirim(tester);

      expect(find.text('Silakan pilih kategori.'), findsNothing);
      expect(find.text('Judul pengaduan wajib diisi'), findsOneWidget);
    });
  });

  group('CreateComplaintScreen - tampilan awal', () {
    testWidgets('menampilkan judul layar, tombol foto, dan tombol kirim',
        (tester) async {
      await pumpCreateComplaint(tester);

      expect(find.text('Buat Pengaduan'), findsOneWidget);
      expect(find.text('Pilih Foto'), findsOneWidget);
      expect(find.text('Kirim Pengaduan'), findsOneWidget);
      expect(find.text('Anda sudah menambahkan 0/5 foto'), findsOneWidget);
    });
  });
}
