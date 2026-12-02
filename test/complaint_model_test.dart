import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:laporkita/models/complaint_model.dart';

ComplaintModel buildComplaint({
  String? complaintId,
  String imageUrl = '',
  List<String> imageUrls = const [],
}) {
  return ComplaintModel(
    complaintId: complaintId,
    userId: 'user-1',
    userName: 'Budi',
    title: 'Jalan berlubang',
    categoryId: 'cat-1',
    categoryName: 'Infrastruktur',
    description: 'Ada lubang besar di depan sekolah',
    locationAddress: 'Jl. Merdeka No. 1',
    imageUrl: imageUrl,
    imageUrls: imageUrls,
  );
}

void main() {
  group('ComplaintModel - konstanta & default', () {
    test('konstanta status sesuai PRD', () {
      expect(ComplaintModel.statusMenunggu, 'Menunggu');
      expect(ComplaintModel.statusDiproses, 'Diproses');
      expect(ComplaintModel.statusSelesai, 'Selesai');
      expect(ComplaintModel.statusDitolak, 'Ditolak');
    });

    test('nilai default konstruktor', () {
      final c = buildComplaint();
      expect(c.status, ComplaintModel.statusMenunggu);
      expect(c.adminResponse, '');
      expect(c.imageUrl, '');
      expect(c.imageUrls, isEmpty);
      expect(c.complaintId, isNull);
      expect(c.createdAt, isNull);
      expect(c.updatedAt, isNull);
    });
  });

  group('ComplaintModel.allImages (fallback imageUrl / imageUrls)', () {
    test('memakai imageUrls jika terisi', () {
      final c = buildComplaint(imageUrls: ['a.jpg', 'b.jpg']);
      expect(c.allImages, ['a.jpg', 'b.jpg']);
    });

    test('imageUrls diprioritaskan walau imageUrl juga terisi', () {
      final c = buildComplaint(imageUrl: 'lama.jpg', imageUrls: ['a.jpg']);
      expect(c.allImages, ['a.jpg']);
    });

    test('fallback ke imageUrl (format lama) jika imageUrls kosong', () {
      final c = buildComplaint(imageUrl: 'lama.jpg');
      expect(c.allImages, ['lama.jpg']);
    });

    test('kosong jika keduanya kosong', () {
      final c = buildComplaint();
      expect(c.allImages, isEmpty);
    });
  });

  group('ComplaintModel.fromMap', () {
    test('memetakan semua field dengan benar', () {
      final created = DateTime(2026, 1, 1, 10, 0);
      final updated = DateTime(2026, 1, 2, 11, 30);

      final c = ComplaintModel.fromMap({
        'userId': 'user-1',
        'userName': 'Budi',
        'title': 'Jalan berlubang',
        'categoryId': 'cat-1',
        'categoryName': 'Infrastruktur',
        'description': 'Ada lubang besar',
        'locationAddress': 'Jl. Merdeka No. 1',
        'imageUrl': 'a.jpg',
        'imageUrls': ['a.jpg', 'b.jpg'],
        'status': 'Diproses',
        'adminResponse': 'Sedang ditangani',
        'createdAt': Timestamp.fromDate(created),
        'updatedAt': Timestamp.fromDate(updated),
      }, 'doc-123');

      expect(c.complaintId, 'doc-123');
      expect(c.userId, 'user-1');
      expect(c.userName, 'Budi');
      expect(c.title, 'Jalan berlubang');
      expect(c.categoryId, 'cat-1');
      expect(c.categoryName, 'Infrastruktur');
      expect(c.description, 'Ada lubang besar');
      expect(c.locationAddress, 'Jl. Merdeka No. 1');
      expect(c.imageUrl, 'a.jpg');
      expect(c.imageUrls, ['a.jpg', 'b.jpg']);
      expect(c.status, 'Diproses');
      expect(c.adminResponse, 'Sedang ditangani');
      expect(c.createdAt, created);
      expect(c.updatedAt, updated);
    });

    test('map kosong memakai nilai default', () {
      final c = ComplaintModel.fromMap({}, 'doc-1');

      expect(c.complaintId, 'doc-1');
      expect(c.userId, '');
      expect(c.title, '');
      expect(c.status, ComplaintModel.statusMenunggu);
      expect(c.adminResponse, '');
      expect(c.imageUrl, '');
      expect(c.imageUrls, isEmpty);
      expect(c.createdAt, isNull);
      expect(c.updatedAt, isNull);
    });

    test('imageUrl kosong diisi dari elemen pertama imageUrls', () {
      final c = ComplaintModel.fromMap({
        'imageUrls': ['a.jpg', 'b.jpg'],
      }, 'doc-1');

      expect(c.imageUrl, 'a.jpg');
      expect(c.imageUrls, ['a.jpg', 'b.jpg']);
    });

    test('data format lama (hanya imageUrl) tetap terbaca via allImages', () {
      final c = ComplaintModel.fromMap({'imageUrl': 'lama.jpg'}, 'doc-1');

      expect(c.imageUrl, 'lama.jpg');
      expect(c.imageUrls, isEmpty);
      expect(c.allImages, ['lama.jpg']);
    });

    test('string kosong di imageUrls disaring', () {
      final c = ComplaintModel.fromMap({
        'imageUrls': ['a.jpg', '', 'b.jpg'],
      }, 'doc-1');

      expect(c.imageUrls, ['a.jpg', 'b.jpg']);
    });
  });

  group('ComplaintModel.toMap', () {
    test('memuat field utama', () {
      final map = buildComplaint(
        imageUrl: 'a.jpg',
        imageUrls: ['a.jpg', 'b.jpg'],
      ).toMap();

      expect(map['userId'], 'user-1');
      expect(map['userName'], 'Budi');
      expect(map['title'], 'Jalan berlubang');
      expect(map['categoryId'], 'cat-1');
      expect(map['categoryName'], 'Infrastruktur');
      expect(map['description'], 'Ada lubang besar di depan sekolah');
      expect(map['locationAddress'], 'Jl. Merdeka No. 1');
      expect(map['imageUrl'], 'a.jpg');
      expect(map['imageUrls'], ['a.jpg', 'b.jpg']);
      expect(map['status'], 'Menunggu');
      expect(map['adminResponse'], '');
    });

    test('complaintId tidak ikut jika null', () {
      final map = buildComplaint().toMap();
      expect(map.containsKey('complaintId'), isFalse);
    });

    test('complaintId ikut jika terisi', () {
      final map = buildComplaint(complaintId: 'doc-9').toMap();
      expect(map['complaintId'], 'doc-9');
    });

    test('createdAt dan updatedAt memakai server timestamp', () {
      final map = buildComplaint().toMap();
      expect(map['createdAt'], isA<FieldValue>());
      expect(map['updatedAt'], isA<FieldValue>());
    });
  });

  group('ComplaintModel.copyWith', () {
    test('tanpa argumen menghasilkan salinan dengan nilai sama', () {
      final original = buildComplaint(
        complaintId: 'doc-1',
        imageUrls: ['a.jpg'],
      );
      final copy = original.copyWith();

      expect(copy.complaintId, original.complaintId);
      expect(copy.userId, original.userId);
      expect(copy.title, original.title);
      expect(copy.status, original.status);
      expect(copy.imageUrls, original.imageUrls);
    });

    test('hanya field yang diberikan yang berubah', () {
      final original = buildComplaint(complaintId: 'doc-1');
      final updated = original.copyWith(
        status: ComplaintModel.statusSelesai,
        adminResponse: 'Sudah diperbaiki',
      );

      expect(updated.status, 'Selesai');
      expect(updated.adminResponse, 'Sudah diperbaiki');
      expect(updated.title, original.title);
      expect(updated.userId, original.userId);
      expect(updated.complaintId, 'doc-1');
    });

    test('objek asli tidak berubah', () {
      final original = buildComplaint();
      original.copyWith(status: ComplaintModel.statusDitolak);

      expect(original.status, ComplaintModel.statusMenunggu);
    });
  });
}
