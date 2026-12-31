import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/profile/domain/profile_catalog.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(ref.watch(sharedPreferencesProvider));
});

/// 선택된 프로필 조각 + 합성 PNG 경로 보관.
class ProfileRepository {
  ProfileRepository(this._prefs);

  final SharedPreferences _prefs;

  static const composedFileName = 'lobby_profile.png';

  bool get isSetupComplete =>
      _prefs.getBool(StorageKeys.profileSetupComplete) ?? false;

  String? get characterId => _prefs.getString(StorageKeys.profileCharacterId);
  String? get backgroundId =>
      _prefs.getString(StorageKeys.profileBackgroundId);
  String? get frameId => _prefs.getString(StorageKeys.profileFrameId);
  String? get composedPath =>
      _prefs.getString(StorageKeys.profileComposedPath);

  String get effectiveCharacterId =>
      characterId ?? ProfileCatalog.defaultCharacterId;

  /// 로비에 그릴 캐릭터. 저장된 id가 카탈로그에 있을 때만 돌려준다.
  /// 기본 캐릭터로 대신 그리지 않아, 불러오기 전에 기본·이전 얼굴이 반짝이지 않게 한다.
  String? get resolvedCharacterId {
    final id = characterId;
    if (id == null || id.isEmpty) return null;
    if (ProfileCatalog.characterById(id) == null) return null;
    return id;
  }
  String get effectiveBackgroundId =>
      backgroundId ?? ProfileCatalog.defaultBackgroundId;
  String get effectiveFrameId => frameId ?? ProfileCatalog.defaultFrameId;

  /// 기존 사용자 마이그레이션: 구글+닉네임 있으면 기본 아바타로 완료 처리.
  Future<void> migrateIfNeeded() async {
    if (isSetupComplete || !FamilyAccessPolicy.onlineAllowed) return;

    final googleId = _prefs.getString(StorageKeys.googleUserId);
    final hasGoogle = googleId != null && googleId.isNotEmpty;
    final custom = _prefs.getString(StorageKeys.customDisplayName)?.trim();
    final googleName =
        _prefs.getString(StorageKeys.googleUserDisplayName)?.trim();
    final hasName = (custom != null && custom.isNotEmpty) ||
        (googleName != null && googleName.isNotEmpty);

    if (hasGoogle && hasName) {
      await _prefs.setString(
        StorageKeys.profileCharacterId,
        characterId ?? ProfileCatalog.defaultCharacterId,
      );
      await _prefs.setString(
        StorageKeys.profileBackgroundId,
        backgroundId ?? ProfileCatalog.defaultBackgroundId,
      );
      await _prefs.setString(
        StorageKeys.profileFrameId,
        frameId ?? ProfileCatalog.defaultFrameId,
      );
      await _prefs.setBool(StorageKeys.profileSetupComplete, true);
    }
  }

  /// 앱 업데이트·재설치·prefs 유실로 로컬 완료 플래그가 사라져도,
  /// 로그인된 계정(users/{uid})에 닉네임이 있으면 온보딩을 다시 띄우지 않는다.
  /// FirebaseAuth 세션 복원(authStateChanges)을 잠시 기다린 뒤 서버를 확인한다.
  /// 완료로 판단하면 로컬 닉네임·기본 아바타·완료 플래그를 다시 기록한다.
  Future<bool> restoreFromCloudIfNeeded({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    Duration authWait = const Duration(seconds: 3),
  }) async {
    if (isSetupComplete) return true;
    try {
      final a = auth ?? FirebaseAuth.instance;
      var user = a.currentUser;
      user ??= await a
          .authStateChanges()
          .firstWhere((u) => u != null, orElse: () => null)
          .timeout(authWait, onTimeout: () => null);
      if (user == null) return false;
      if (FamilyAccessPolicy.isRestrictedAge &&
          !FamilyAccessPolicy.onlineDataAllowedFor(user.uid)) {
        return false;
      }

      final localNick =
          _prefs.getString(StorageKeys.customDisplayName)?.trim() ?? '';
      // 오프라인 첫 실행: 서버를 못 읽어도 기기에 남은 로그인 계정(currentUser)이
      // 있으면 그 계정으로 계속 쓰게 한다(온보딩을 다시 띄우지 않는다).
      var serverNick = '';
      var serverRead = false;
      Map<String, dynamic>? serverData;
      try {
        final snap = await (firestore ?? FirebaseFirestore.instance)
            .collection('users')
            .doc(user.uid)
            .get()
            .timeout(const Duration(seconds: 4));
        serverData = snap.data();
        serverNick = '${serverData?['nickname'] ?? ''}'.trim();
        serverRead = true;
      } catch (e) {
        debugPrint('ProfileRepository.restoreFromCloudIfNeeded offline: $e');
      }
      // 구글 이름·이메일 아이디는 닉네임으로 저장하지 않는다(나중에 공개 닉네임으로
      // 올라갈 수 있음). 닉네임이 없어도 로그인 계정이 있으면 아래에서 계속 쓰게 한다.
      if (serverNick.isEmpty && localNick.isEmpty) {
        if (serverRead) return false;
        if ((_prefs.getString(StorageKeys.googleUserId) ?? '').isEmpty) {
          await _prefs.setString(StorageKeys.googleUserId, user.uid);
        }
        await _applyLook(serverData, preferServer: false);
        await markSetupComplete();
        return true;
      }

      if (localNick.isEmpty) {
        await _prefs.setString(StorageKeys.customDisplayName, serverNick);
      }
      if ((_prefs.getString(StorageKeys.googleUserId) ?? '').isEmpty) {
        await _prefs.setString(StorageKeys.googleUserId, user.uid);
      }
      await _applyLook(serverData, preferServer: false);
      await markSetupComplete();
      return true;
    } catch (e, st) {
      debugPrint('ProfileRepository.restoreFromCloudIfNeeded: $e\n$st');
      return false;
    }
  }

  /// users/{uid} 문서에 저장하는 프로필 모양 필드 이름(기존 문서에 필드만 더한다).
  static const serverCharacterField = 'profileCharacterId';
  static const serverBackgroundField = 'profileBackgroundId';
  static const serverFrameField = 'profileFrameId';

  /// 서버에 올릴 프로필 모양. 기기에 저장돼 있고 목록에 있는 값만 담아,
  /// 비어 있거나 모르는 값으로 서버 값을 덮어쓰지 않는다.
  Map<String, String> serverLookFields() {
    final c = characterId;
    final b = backgroundId;
    final f = frameId;
    return <String, String>{
      if (c != null && ProfileCatalog.characterById(c) != null)
        serverCharacterField: c,
      if (b != null && ProfileCatalog.backgroundById(b) != null)
        serverBackgroundField: b,
      if (f != null && ProfileCatalog.frameById(f) != null)
        serverFrameField: f,
    };
  }

  /// 캐릭터·배경·액자를 정한다. 서버 값이 목록에 있으면 [preferServer]이거나
  /// 기기에 값이 없을 때 서버 값을 쓰고, 아니면 기기 값(없으면 기본값)을 유지한다.
  Future<void> _applyLook(
    Map<String, dynamic>? server, {
    required bool preferServer,
  }) async {
    Future<void> one({
      required String key,
      required String field,
      required String? local,
      required bool Function(String) known,
      required String fallback,
    }) async {
      final raw = '${server?[field] ?? ''}'.trim();
      final useServer =
          raw.isNotEmpty && known(raw) && (preferServer || local == null);
      await _prefs.setString(key, useServer ? raw : (local ?? fallback));
    }

    await one(
      key: StorageKeys.profileCharacterId,
      field: serverCharacterField,
      local: characterId,
      known: (id) => ProfileCatalog.characterById(id) != null,
      fallback: ProfileCatalog.defaultCharacterId,
    );
    await one(
      key: StorageKeys.profileBackgroundId,
      field: serverBackgroundField,
      local: backgroundId,
      known: (id) => ProfileCatalog.backgroundById(id) != null,
      fallback: ProfileCatalog.defaultBackgroundId,
    );
    await one(
      key: StorageKeys.profileFrameId,
      field: serverFrameField,
      local: frameId,
      known: (id) => ProfileCatalog.frameById(id) != null,
      fallback: ProfileCatalog.defaultFrameId,
    );
  }

  /// 서버 문서의 닉네임·프로필 모양을 기기에 적용한다. 서버에 닉네임이 있으면
  /// 온보딩을 마친 것으로 처리하고 true. 서버 값이 비어 있으면 아무것도 바꾸지 않는다.
  Future<bool> applyServerProfile(
    Map<String, dynamic>? data, {
    required String uid,
    bool preferServer = false,
  }) async {
    final serverNick = '${data?['nickname'] ?? ''}'.trim();
    final localNick =
        _prefs.getString(StorageKeys.customDisplayName)?.trim() ?? '';
    final nick = (preferServer && serverNick.isNotEmpty)
        ? serverNick
        : (localNick.isNotEmpty ? localNick : serverNick);
    if (nick.isEmpty) return false;
    if (nick != localNick) {
      await _prefs.setString(StorageKeys.customDisplayName, nick);
    }
    if ((_prefs.getString(StorageKeys.googleUserId) ?? '').isEmpty) {
      await _prefs.setString(StorageKeys.googleUserId, uid);
    }
    await _applyLook(data, preferServer: preferServer);
    await markSetupComplete();
    return true;
  }

  /// 구글 로그인 직후: 이 계정의 서버 닉네임·프로필 모양을 가져와 온보딩을 건너뛴다.
  /// 서버에 닉네임이 없거나 오프라인이면 false(지금 흐름 그대로). 이미 마친 기기는 true.
  Future<bool> restoreAfterSignIn({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    Duration timeout = const Duration(seconds: 8),
  }) async {
    if (isSetupComplete) return true;
    try {
      final user = (auth ?? FirebaseAuth.instance).currentUser;
      if (user == null) return false;
      if (FamilyAccessPolicy.isRestrictedAge &&
          !FamilyAccessPolicy.onlineDataAllowedFor(user.uid)) {
        return false;
      }
      final snap = await (firestore ?? FirebaseFirestore.instance)
          .collection('users')
          .doc(user.uid)
          .get()
          .timeout(timeout);
      return await applyServerProfile(
        snap.data(),
        uid: user.uid,
        preferServer: true,
      );
    } catch (e) {
      debugPrint('ProfileRepository.restoreAfterSignIn: $e');
      return false;
    }
  }

  Future<void> saveCharacterId(String id) async {
    await _prefs.setString(StorageKeys.profileCharacterId, id);
  }

  Future<void> saveBackgroundId(String id) async {
    await _prefs.setString(StorageKeys.profileBackgroundId, id);
  }

  Future<void> saveFrameId(String id) async {
    await _prefs.setString(StorageKeys.profileFrameId, id);
  }

  Future<void> saveComposedPath(String path) async {
    await _prefs.setString(StorageKeys.profileComposedPath, path);
  }

  Future<void> markSetupComplete() async {
    await _prefs.setBool(StorageKeys.profileSetupComplete, true);
  }

  Future<File> composedFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$composedFileName');
  }

  /// 합성 PNG 바이트를 앱 문서 폴더에 저장하고 prefs에 경로 기록.
  Future<String?> saveComposedBytes(Uint8List bytes) async {
    try {
      final file = await composedFile();
      await file.writeAsBytes(bytes, flush: true);
      await saveComposedPath(file.path);
      return file.path;
    } catch (e, st) {
      debugPrint('profile compose save failed: $e\n$st');
      return null;
    }
  }
}
