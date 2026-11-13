import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/profile/data/profile_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late FakeFirebaseFirestore db;
  late MockFirebaseAuth auth;

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    db = FakeFirebaseFirestore();
    auth = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: 'u1', email: 'a@b.c'),
    );
  });

  test('구글 로그인 직후 서버 닉네임·캐릭터·배경·액자를 받아 온보딩을 건너뛴다', () async {
    final prefs = await SharedPreferences.getInstance();
    await db.collection('users').doc('u1').set({
      'nickname': '모피어스',
      'profileCharacterId': 'fox_student',
      'profileBackgroundId': 'library',
      'profileFrameId': 'classic_gold',
    });
    final repo = ProfileRepository(prefs);

    final ok = await repo.restoreAfterSignIn(auth: auth, firestore: db);

    expect(ok, isTrue);
    expect(repo.isSetupComplete, isTrue);
    expect(prefs.getString(StorageKeys.customDisplayName), '모피어스');
    expect(repo.characterId, 'fox_student');
    expect(repo.backgroundId, 'library');
    expect(repo.frameId, 'classic_gold');
  });

  test('서버에 모양이 없으면 기본 모양으로 채우고 닉네임은 받아 온다', () async {
    final prefs = await SharedPreferences.getInstance();
    await db.collection('users').doc('u1').set({'nickname': '별이'});
    final repo = ProfileRepository(prefs);

    expect(await repo.restoreAfterSignIn(auth: auth, firestore: db), isTrue);
    expect(repo.effectiveCharacterId, 'ordinary_boy');
    expect(repo.effectiveBackgroundId, 'campus_sky');
    expect(repo.effectiveFrameId, 'draft_23');
  });

  test('서버에 모르는 모양 id가 있으면 무시하고 기본값을 쓴다', () async {
    final prefs = await SharedPreferences.getInstance();
    await db.collection('users').doc('u1').set({
      'nickname': '별이',
      'profileCharacterId': 'no_such_character',
    });
    final repo = ProfileRepository(prefs);

    expect(await repo.restoreAfterSignIn(auth: auth, firestore: db), isTrue);
    expect(repo.characterId, 'ordinary_boy');
  });

  test('서버에 닉네임이 없으면 온보딩을 그대로 진행한다', () async {
    final prefs = await SharedPreferences.getInstance();
    await db.collection('users').doc('u1').set({
      'profileCharacterId': 'fox_student',
    });
    final repo = ProfileRepository(prefs);

    expect(await repo.restoreAfterSignIn(auth: auth, firestore: db), isFalse);
    expect(repo.isSetupComplete, isFalse);
    expect(repo.characterId, isNull);
  });

  test('로그인 정보가 없거나 서버를 못 읽으면 false (현재 흐름 유지)', () async {
    final prefs = await SharedPreferences.getInstance();
    final repo = ProfileRepository(prefs);

    expect(
      await repo.restoreAfterSignIn(auth: MockFirebaseAuth(), firestore: db),
      isFalse,
    );
    expect(repo.isSetupComplete, isFalse);
  });

  test('이미 설정을 마친 기기의 값은 서버 값으로 바꾸지 않고 시작 복원도 기기 값을 유지', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      StorageKeys.customDisplayName: '내닉',
      StorageKeys.profileCharacterId: 'hamster',
    });
    final prefs = await SharedPreferences.getInstance();
    await db.collection('users').doc('u1').set({
      'nickname': '서버닉',
      'profileCharacterId': 'fox_student',
      'profileFrameId': 'classic_gold',
    });
    final repo = ProfileRepository(prefs);

    expect(await repo.restoreFromCloudIfNeeded(auth: auth, firestore: db), isTrue);
    expect(prefs.getString(StorageKeys.customDisplayName), '내닉');
    expect(repo.characterId, 'hamster'); // 기기 값 유지
    expect(repo.frameId, 'classic_gold'); // 기기에 없던 값만 서버에서
  });

  test('serverLookFields 는 비어 있거나 모르는 값을 올리지 않는다', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      StorageKeys.profileCharacterId: 'hamster',
      StorageKeys.profileBackgroundId: 'bogus',
    });
    final prefs = await SharedPreferences.getInstance();
    final repo = ProfileRepository(prefs);

    expect(repo.serverLookFields(), {'profileCharacterId': 'hamster'});
  });
}
