import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

// TODO: sesuaikan path jika file UserModel tidak berada di lib/models/.
import 'package:laporkita/models/user_model.dart';

void main() {
  group('UserModel - konstanta & default', () {
    test('konstanta role', () {
      expect(UserModel.roleUser, 'user');
      expect(UserModel.roleAdmin, 'admin');
    });

    test('nilai default konstruktor', () {
      const u = UserModel(uid: 'u1', name: 'Budi', email: 'budi@mail.com');

      expect(u.phone, '');
      expect(u.role, UserModel.roleUser);
      expect(u.createdAt, isNull);
    });
  });

  group('UserModel.isAdmin', () {
    test('false untuk role user', () {
      const u = UserModel(uid: 'u1', name: 'Budi', email: 'budi@mail.com');
      expect(u.isAdmin, isFalse);
    });

    test('true untuk role admin', () {
      const u = UserModel(
        uid: 'a1',
        name: 'Petugas',
        email: 'admin@mail.com',
        role: UserModel.roleAdmin,
      );
      expect(u.isAdmin, isTrue);
    });
  });

  group('UserModel.fromMap', () {
    test('memetakan semua field dengan benar', () {
      final created = DateTime(2026, 1, 1, 10, 0);

      final u = UserModel.fromMap({
        'uid': 'u1',
        'name': 'Budi',
        'email': 'budi@mail.com',
        'phone': '08123456789',
        'role': 'admin',
        'createdAt': Timestamp.fromDate(created),
      });

      expect(u.uid, 'u1');
      expect(u.name, 'Budi');
      expect(u.email, 'budi@mail.com');
      expect(u.phone, '08123456789');
      expect(u.role, 'admin');
      expect(u.isAdmin, isTrue);
      expect(u.createdAt, created);
    });

    test('uid memakai documentId jika tidak ada di map', () {
      final u = UserModel.fromMap({'name': 'Budi'}, 'doc-1');
      expect(u.uid, 'doc-1');
    });

    test('uid di map diprioritaskan daripada documentId', () {
      final u = UserModel.fromMap({'uid': 'dari-map'}, 'doc-1');
      expect(u.uid, 'dari-map');
    });

    test('uid kosong jika map dan documentId sama-sama tidak ada', () {
      final u = UserModel.fromMap({});
      expect(u.uid, '');
    });

    test('map kosong memakai nilai default', () {
      final u = UserModel.fromMap({});

      expect(u.name, '');
      expect(u.email, '');
      expect(u.phone, '');
      expect(u.role, UserModel.roleUser);
      expect(u.isAdmin, isFalse);
      expect(u.createdAt, isNull);
    });
  });

  group('UserModel.toMap', () {
    test('memuat field utama', () {
      const u = UserModel(
        uid: 'u1',
        name: 'Budi',
        email: 'budi@mail.com',
        phone: '08123456789',
        role: UserModel.roleAdmin,
      );
      final map = u.toMap();

      expect(map['uid'], 'u1');
      expect(map['name'], 'Budi');
      expect(map['email'], 'budi@mail.com');
      expect(map['phone'], '08123456789');
      expect(map['role'], 'admin');
    });

    test('createdAt memakai server timestamp', () {
      const u = UserModel(uid: 'u1', name: 'Budi', email: 'budi@mail.com');
      expect(u.toMap()['createdAt'], isA<FieldValue>());
    });
  });

  group('UserModel.copyWith', () {
    test('tanpa argumen menghasilkan salinan dengan nilai sama', () {
      final created = DateTime(2026, 1, 1);
      final original = UserModel(
        uid: 'u1',
        name: 'Budi',
        email: 'budi@mail.com',
        phone: '0812',
        createdAt: created,
      );
      final copy = original.copyWith();

      expect(copy.uid, original.uid);
      expect(copy.name, original.name);
      expect(copy.email, original.email);
      expect(copy.phone, original.phone);
      expect(copy.role, original.role);
      expect(copy.createdAt, created);
    });

    test('hanya field yang diberikan yang berubah', () {
      const original = UserModel(
        uid: 'u1',
        name: 'Budi',
        email: 'budi@mail.com',
      );
      final updated = original.copyWith(name: 'Budi Santoso', phone: '0812');

      expect(updated.name, 'Budi Santoso');
      expect(updated.phone, '0812');
      expect(updated.uid, 'u1');
      expect(updated.email, 'budi@mail.com');
      expect(updated.role, UserModel.roleUser);
    });

    test('objek asli tidak berubah', () {
      const original = UserModel(
        uid: 'u1',
        name: 'Budi',
        email: 'budi@mail.com',
      );
      original.copyWith(role: UserModel.roleAdmin);

      expect(original.role, UserModel.roleUser);
    });
  });
}
