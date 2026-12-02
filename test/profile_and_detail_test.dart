import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laporkita/core/constants/app_routes.dart';
import 'package:laporkita/core/theme/app_theme.dart';
import 'package:laporkita/models/complaint_model.dart';
import 'package:laporkita/screens/user/complaint/detail_complaint_screen.dart';
import 'package:laporkita/widgets/status_badge.dart';
import 'package:laporkita/screens/auth/onboarding_screen.dart';
import 'package:laporkita/screens/profile/faq_screen.dart';
import 'package:laporkita/screens/profile/profile_screen.dart';

void main() {
  group('OnboardingScreen', () {
    Future<void> pumpOnboarding(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const OnboardingScreen(),
          routes: {
            AppRoutes.login: (_) =>
                const Scaffold(body: Center(child: Text('HALAMAN_LOGIN'))),
          },
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('menampilkan slide pertama, tombol Lewati, dan tombol Lanjut',
        (tester) async {
      await pumpOnboarding(tester);

      expect(find.text('Laporkan Masalah Sekitar'), findsOneWidget);
      expect(find.text('Lewati'), findsOneWidget);
      expect(find.text('Lanjut'), findsOneWidget);
      expect(find.text('Mulai Sekarang'), findsNothing);
    });

    testWidgets('tombol Lanjut berpindah ke slide berikutnya', (tester) async {
      await pumpOnboarding(tester);

      await tester.tap(find.text('Lanjut'));
      await tester.pumpAndSettle();
      expect(find.text('Lampirkan Foto & Lokasi'), findsOneWidget);

      await tester.tap(find.text('Lanjut'));
      await tester.pumpAndSettle();
      expect(find.text('Pantau Status Real-Time'), findsOneWidget);
    });

    testWidgets('geser layar berpindah slide', (tester) async {
      await pumpOnboarding(tester);

      await tester.drag(find.byType(PageView), const Offset(-500, 0));
      await tester.pumpAndSettle();

      expect(find.text('Lampirkan Foto & Lokasi'), findsOneWidget);
    });

    testWidgets('slide terakhir menampilkan tombol Mulai Sekarang',
        (tester) async {
      await pumpOnboarding(tester);

      await tester.tap(find.text('Lanjut'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lanjut'));
      await tester.pumpAndSettle();

      expect(find.text('Mulai Sekarang'), findsOneWidget);
      expect(find.text('Lanjut'), findsNothing);
    });

    testWidgets('Lewati langsung menuju halaman login', (tester) async {
      await pumpOnboarding(tester);

      await tester.tap(find.text('Lewati'));
      await tester.pumpAndSettle();

      expect(find.text('HALAMAN_LOGIN'), findsOneWidget);
      expect(find.byType(OnboardingScreen), findsNothing);
    });

    testWidgets('Mulai Sekarang di slide terakhir menuju halaman login',
        (tester) async {
      await pumpOnboarding(tester);

      await tester.tap(find.text('Lanjut'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lanjut'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mulai Sekarang'));
      await tester.pumpAndSettle();

      expect(find.text('HALAMAN_LOGIN'), findsOneWidget);
    });
  });

  group('FaqScreen', () {
    Future<void> pumpFaq(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.lightTheme, home: const FaqScreen()),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('menampilkan judul dan empat pertanyaan', (tester) async {
      await pumpFaq(tester);

      expect(find.text('FAQ & Bantuan'), findsOneWidget);
      expect(find.byType(ExpansionTile), findsNWidgets(4));
      expect(
        find.text('Bagaimana cara membuat pengaduan baru?'),
        findsOneWidget,
      );
      expect(
        find.text('Apa arti status Menunggu, Diproses, Selesai, dan Ditolak?'),
        findsOneWidget,
      );
      expect(find.text('Apakah pengaduan bisa dibatalkan?'), findsOneWidget);
      expect(
        find.text('Apa ketentuan foto bukti pengaduan?'),
        findsOneWidget,
      );
    });

    testWidgets('mengetuk pertanyaan menampilkan jawabannya', (tester) async {
      await pumpFaq(tester);

      await tester.tap(find.text('Apakah pengaduan bisa dibatalkan?'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('selama statusnya masih "Menunggu"'),
        findsOneWidget,
      );
    });

    testWidgets('jawaban ketentuan foto menyebut batas 5 MB', (tester) async {
      await pumpFaq(tester);

      await tester.tap(find.text('Apa ketentuan foto bukti pengaduan?'));
      await tester.pumpAndSettle();

      expect(find.textContaining('maksimal 5 MB'), findsOneWidget);
    });
  });

  // Catatan: tanpa Firebase, ProfileScreen tidak memuat data pengguna
  // (Firebase.apps kosong), sehingga yang dites adalah tampilan dasar dan
  // navigasi menu. Tombol Keluar tidak dites karena memanggil FirebaseAuth.
  group('ProfileScreen', () {
    Future<void> pumpProfile(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const ProfileScreen(),
          routes: {
            AppRoutes.faq: (_) => const FaqScreen(),
            AppRoutes.editProfile: (_) => const Scaffold(
                  body: Center(child: Text('HALAMAN_EDIT_PROFIL')),
                ),
          },
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('menampilkan judul, menu, dan tombol Keluar', (tester) async {
      await pumpProfile(tester);

      expect(find.text('Profil'), findsOneWidget);
      expect(find.text('Edit Profil'), findsOneWidget);
      expect(find.text('FAQ / Panduan'), findsOneWidget);
      expect(find.text('Keluar'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('tanpa data pengguna: email "-" dan peran Masyarakat',
        (tester) async {
      await pumpProfile(tester);

      expect(find.text('-'), findsOneWidget);
      expect(find.text('Masyarakat'), findsOneWidget);
      expect(find.text('Admin / Petugas'), findsNothing);
      expect(find.byIcon(Icons.person_outline), findsOneWidget);
    });

    testWidgets('menu FAQ / Panduan membuka halaman FAQ', (tester) async {
      await pumpProfile(tester);

      await tester.tap(find.text('FAQ / Panduan'));
      await tester.pumpAndSettle();

      expect(find.text('FAQ & Bantuan'), findsOneWidget);
    });

    testWidgets('menu Edit Profil membuka halaman edit profil',
        (tester) async {
      await pumpProfile(tester);

      await tester.tap(find.text('Edit Profil'));
      await tester.pumpAndSettle();

      expect(find.text('HALAMAN_EDIT_PROFIL'), findsOneWidget);
    });
  });

  // Catatan: konfirmasi "Ya, Batalkan" tidak ditekan di test karena memanggil
  // ComplaintService (Firestore). Yang dites sampai dialog konfirmasi muncul.
  group('DetailComplaintScreen', () {
    ComplaintModel buildComplaint({
      String status = ComplaintModel.statusMenunggu,
      String adminResponse = '',
      DateTime? createdAt,
    }) {
      return ComplaintModel(
        complaintId: 'c1',
        userId: 'u1',
        userName: 'Budi',
        title: 'Jalan berlubang',
        categoryId: 'infrastruktur',
        categoryName: 'Infrastruktur & Fasilitas Umum',
        description: 'Lubang besar di depan sekolah',
        locationAddress: 'Jl. Merdeka No. 1',
        status: status,
        adminResponse: adminResponse,
        createdAt: createdAt,
      );
    }

    Future<void> pumpDetail(
      WidgetTester tester,
      ComplaintModel complaint,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: DetailComplaintScreen(complaint: complaint),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('menampilkan informasi aduan dan badge status',
        (tester) async {
      await pumpDetail(tester, buildComplaint());

      expect(find.text('Detail Pengaduan'), findsOneWidget);
      expect(find.text('Jalan berlubang'), findsOneWidget);
      expect(find.byType(StatusBadge), findsOneWidget);
      expect(find.text('Lokasi'), findsOneWidget);
      expect(find.text('Jl. Merdeka No. 1'), findsOneWidget);
      expect(find.text('Deskripsi'), findsOneWidget);
      expect(find.text('Lubang besar di depan sekolah'), findsOneWidget);
    });

    testWidgets('tanggal kosong ditampilkan sebagai Baru saja',
        (tester) async {
      await pumpDetail(tester, buildComplaint());

      expect(
        find.text('Infrastruktur & Fasilitas Umum • Baru saja'),
        findsOneWidget,
      );
    });

    testWidgets('tanggal diformat singkat dalam bahasa Indonesia',
        (tester) async {
      await pumpDetail(
        tester,
        buildComplaint(createdAt: DateTime(2026, 3, 5)),
      );

      expect(
        find.text('Infrastruktur & Fasilitas Umum • 5 Mar 2026'),
        findsOneWidget,
      );
    });

    testWidgets('status Menunggu: ada tombol batal dan belum ada tanggapan',
        (tester) async {
      await pumpDetail(tester, buildComplaint());

      expect(find.text('Batalkan / Hapus Pengaduan'), findsOneWidget);
      expect(find.text('Tanggapan Petugas'), findsNothing);
    });

    testWidgets('status Diproses: tidak ada tombol batal', (tester) async {
      await pumpDetail(
        tester,
        buildComplaint(status: ComplaintModel.statusDiproses),
      );

      expect(find.text('Batalkan / Hapus Pengaduan'), findsNothing);
    });

    testWidgets('status Selesai: tanggapan petugas tampil tanpa tombol batal',
        (tester) async {
      await pumpDetail(
        tester,
        buildComplaint(
          status: ComplaintModel.statusSelesai,
          adminResponse: 'Sudah diperbaiki',
        ),
      );

      expect(find.text('Tanggapan Petugas'), findsOneWidget);
      expect(find.text('Sudah diperbaiki'), findsOneWidget);
      expect(find.text('Batalkan / Hapus Pengaduan'), findsNothing);
    });

    testWidgets('status Ditolak: alasan penolakan tampil tanpa tombol batal',
        (tester) async {
      await pumpDetail(
        tester,
        buildComplaint(
          status: ComplaintModel.statusDitolak,
          adminResponse: 'Lokasi di luar wilayah',
        ),
      );

      expect(find.text('Tanggapan Petugas'), findsOneWidget);
      expect(find.text('Lokasi di luar wilayah'), findsOneWidget);
      expect(find.text('Batalkan / Hapus Pengaduan'), findsNothing);
    });

    testWidgets('tombol batal membuka dialog konfirmasi, Tidak menutupnya',
        (tester) async {
      await pumpDetail(tester, buildComplaint());

      await tester.tap(find.text('Batalkan / Hapus Pengaduan'));
      await tester.pumpAndSettle();

      expect(find.text('Batalkan Pengaduan?'), findsOneWidget);
      expect(
        find.text('Pengaduan berstatus Menunggu akan dihapus secara permanen.'),
        findsOneWidget,
      );
      expect(find.text('Tidak'), findsOneWidget);
      expect(find.text('Ya, Batalkan'), findsOneWidget);

      await tester.tap(find.text('Tidak'));
      await tester.pumpAndSettle();

      expect(find.text('Batalkan Pengaduan?'), findsNothing);
      expect(find.text('Detail Pengaduan'), findsOneWidget);
    });
  });
}
