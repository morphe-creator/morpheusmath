/// 앱 공용 자원과 잇는 어댑터 두 가지(게임 코드는 앱 지갑·인벤토리를 import하지 않아요).
///
/// 1) [SailWalletAdapter] — 호롱의 구슬 지갑. 앱의 `HorongOrbController`
///    (`int get balance`, `Future<bool> spend(int, {required String reason, String contentId})`)와 같은 모양이라
///    한 줄짜리 브리지로 연결해요. 연결 전에는 [SailLocalWallet](이 게임 전용 저장, 처음 10개)으로 혼자 돌아가요.
/// 2) [SailSharedItemAdapter] — 항해 아이템(항해 보호막 · 순풍 부스트 · 행운의 나침반).
///    현재 앱은 [SailLocalItems](처음 각 2개)의 항해 전용 보관함을 그대로 사용해요.
///
/// 저장 키는 모두 `social_sim_sail_v1:` 접두사(다른 학습 진도 키는 건드리지 않아요).
library;

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/sail_corp.dart';
import '../domain/sail_types.dart';

/// 호롱의 구슬 지갑.
abstract interface class SailWalletAdapter {
  /// 화면에 보일 이름.
  String get currencyLabel;

  Future<int> balance();

  /// 썼으면 true, 모자라면 false(지갑은 그대로).
  Future<bool> spend(int amount, {required String reason});
}

/// 항해 아이템 보관함. 기존 구현과의 호환을 위해 타입 이름은 유지해요.
abstract interface class SailSharedItemAdapter {
  Future<int> count(SailItemKind item);

  /// 한 개 썼으면 true, 없으면 false.
  Future<bool> consume(SailItemKind item, {required String reason});

  /// Restore exactly the items consumed by a departure that did not commit.
  Future<void> restoreDepartureItems(Set<SailItemKind> items);
}

/// 독립 실행용 기본 지갑(게임 전용 저장). [prefs]가 없으면 메모리에만 둬요(테스트·미리보기).
class SailLocalWallet implements SailWalletAdapter {
  SailLocalWallet({this.prefs, this.starter = 10});

  final SharedPreferences? prefs;
  final int starter;
  int? _mem;

  static const String key = '${kSailKeyPrefix}orbs';

  @override
  String get currencyLabel => '항해 전용 구슬';

  int get _value => _mem ?? prefs?.getInt(key) ?? starter;

  @override
  Future<int> balance() async => _value;

  @override
  Future<bool> spend(int amount, {required String reason}) async {
    if (amount < 0 || _value < amount) return false;
    _mem = _value - amount;
    await prefs?.setInt(key, _mem!);
    return true;
  }

  /// (개발자·테스트) 구슬 넣기.
  Future<void> add(int n) async {
    _mem = _value + n;
    await prefs?.setInt(key, _mem!);
  }
}

/// 독립 실행용 기본 아이템 보관함(게임 전용 저장, 처음 각 [starter]개).
class SailLocalItems implements SailSharedItemAdapter {
  SailLocalItems({this.prefs, this.starter = 2, Map<SailItemKind, int>? initial}) {
    if (initial != null) _mem = Map.of(initial);
  }

  final SharedPreferences? prefs;
  final int starter;
  Map<SailItemKind, int>? _mem;

  static const String key = '${kSailKeyPrefix}items';

  Map<SailItemKind, int> get _all {
    if (_mem != null) return _mem!;
    final raw = prefs?.getString(key);
    final out = {for (final k in SailItemKind.values) k: starter};
    if (raw != null) {
      try {
        final m = jsonDecode(raw) as Map<String, dynamic>;
        for (final e in m.entries) {
          final k = SailItemKindText.fromId(e.key);
          if (k != null) out[k] = (e.value as num).toInt();
        }
      } catch (_) {}
    }
    return _mem = out;
  }

  Future<void> _save() async => prefs?.setString(key, jsonEncode({for (final e in _all.entries) e.key.name: e.value}));

  @override
  Future<int> count(SailItemKind item) async => _all[item] ?? 0;

  @override
  Future<bool> consume(SailItemKind item, {required String reason}) async {
    final n = _all[item] ?? 0;
    if (n <= 0) return false;
    _all[item] = n - 1;
    await _save();
    return true;
  }

  @override
  Future<void> restoreDepartureItems(Set<SailItemKind> items) async {
    if (items.isEmpty) return;
    for (final item in items) {
      _all[item] = (_all[item] ?? 0) + 1;
    }
    await _save();
  }

  Future<void> add(SailItemKind item, int n) async {
    _all[item] = (_all[item] ?? 0) + n;
    await _save();
  }
}
