import 'package:flutter_test/flutter_test.dart';
import 'package:mutual_aid_swap_app/core/models/application_model.dart';
import 'package:mutual_aid_swap_app/core/models/message_model.dart';
import 'package:mutual_aid_swap_app/core/models/request_model.dart';
import 'package:mutual_aid_swap_app/core/models/user_model.dart';

void main() {
  group('RequestModel', () {
    test('toJson/fromJson roundtrip', () {
      final r = RequestModel(
        id: 'r1',
        ownerId: 'u1',
        ownerName: 'Ayşe',
        title: 'Çorba',
        description: 'Sıcak çorba lazım',
        offerCategory: 'Yemek',
        locationLabel: 'Kadıköy',
        rewardNote: 'Kurabiye',
        expiresAt: DateTime(2026, 1, 1),
      );
      final parsed = RequestModel.fromJson(r.toJson(), id: 'r1');
      expect(parsed.id, 'r1');
      expect(parsed.title, 'Çorba');
      expect(parsed.offerCategory, 'food'); // legacy name normalized to code
      expect(parsed.locationLabel, 'Kadıköy');
      expect(parsed.rewardNote, 'Kurabiye');
      expect(parsed.status, 'open');
      expect(parsed.isOpen, isTrue);
    });

    test('copyWith updates status', () {
      final r = RequestModel(
        id: 'r1',
        ownerId: 'u1',
        title: 'T',
        description: 'D',
        offerCategory: 'Diğer',
        expiresAt: DateTime.now().add(const Duration(days: 2)),
      );
      final closed = r.copyWith(status: 'closed');
      expect(closed.status, 'closed');
      expect(closed.isOpen, isFalse);
      expect(closed.title, 'T');
    });
  });

  group('UserModel', () {
    test('json + copyWith', () {
      final u = UserModel(
        uid: 'u1',
        name: 'Ali',
        email: 'ali@x.com',
        skills: const ['Tamir'],
        locationLabel: 'Şişli',
      );
      final parsed = UserModel.fromJson(u.toJson(), uid: 'u1');
      expect(parsed.name, 'Ali');
      expect(parsed.skills, ['home_repair']); // legacy skill normalized to new category
      final updated = parsed.copyWith(rating: 4.5);
      expect(updated.rating, 4.5);
    });
  });

  group('MessageModel & ApplicationModel', () {
    test('roundtrip', () {
      final m = MessageModel(id: 'm1', senderId: 'u1', text: 'Merhaba');
      expect(MessageModel.fromJson(m.toJson(), id: 'm1').text, 'Merhaba');
      final a = ApplicationModel(
        id: 'a1',
        requestId: 'r1',
        ownerId: 'o1',
        applicantId: 'u1',
        status: 'active',
      );
      expect(ApplicationModel.fromJson(a.toJson(), id: 'a1').status, 'active');
      expect(a.copyWith(status: 'completed').status, 'completed');
    });
  });
}