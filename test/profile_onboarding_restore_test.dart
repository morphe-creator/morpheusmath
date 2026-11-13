import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/profile/data/profile_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late FakeFirebaseFirestore db;

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    db = FakeFirebaseFirestore();
  });

  test('signed-in user with server nickname skips onboarding after update',
      () async {
    final prefs = await SharedPreferences.getInstance();
    final auth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: 'u1', email: 'a@b.c'),
    );
    await db.collection('users').doc('u1').set({'nickname': '모피어스'});
    final repo = ProfileRepository(prefs);

    expect(repo.isSetupComplete, isFalse);
    final ok = await repo.restoreFromCloudIfNeeded(auth: auth, firestore: db);

    expect(ok, isTrue);
    expect(repo.isSetupComplete, isTrue);
    expect(prefs.getString(StorageKeys.customDisplayName), '모피어스');
    expect(prefs.getString(StorageKeys.googleUserId), 'u1');
  });

  test('signed-in user without nickname still needs onboarding', () async {
    final prefs = await SharedPreferences.getInstance();
    final auth = MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: 'u2'));
    final repo = ProfileRepository(prefs);

    final ok = await repo.restoreFromCloudIfNeeded(auth: auth, firestore: db);
    expect(ok, isFalse);
    expect(repo.isSetupComplete, isFalse);
  });

  test('signed-out user needs onboarding', () async {
    final prefs = await SharedPreferences.getInstance();
    final repo = ProfileRepository(prefs);
    final ok = await repo.restoreFromCloudIfNeeded(
      auth: MockFirebaseAuth(),
      firestore: db,
      authWait: const Duration(milliseconds: 50),
    );
    expect(ok, isFalse);
    expect(repo.isSetupComplete, isFalse);
  });
}