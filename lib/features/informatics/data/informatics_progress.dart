import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:morpheusmath/features/informatics/domain/informatics_practice_txt.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef InformaticsScore = ({int correct, int total});

class InformaticsProgress {
  InformaticsProgress(this.prefs)
    : _owner = Uri.encodeComponent(
        !FamilyAccessPolicy.onlineAllowed ? '' : (prefs.getString(StorageKeys.progressOwnerUid)?.trim() ??
            prefs
                .getString(StorageKeys.googleUserEmail)
                ?.trim()
                .toLowerCase() ??
            ''),
      );

  final SharedPreferences prefs;
  final String _owner;
  String _key(String unit, String part) =>
      'informatics_progress_v1/$_owner/$unit/$part';

  bool conceptDone(String unit) =>
      prefs.getBool(_key(unit, 'concept')) ?? false;

  Future<void> finishConcept(String unit) async {
    if (!await prefs.setBool(_key(unit, 'concept'), true)) {
      throw StateError('개념 진도를 저장하지 못했어요.');
    }
  }

  InformaticsScore? best(String unit, InformaticsPracticeStage stage) {
    final raw = prefs.getString(_key(unit, stage.name));
    if (raw == null) return null;
    final pair = raw.split('/');
    if (pair.length != 2) return null;
    final correct = int.tryParse(pair.first);
    final total = int.tryParse(pair.last);
    if (correct == null ||
        total == null ||
        total <= 0 ||
        correct < 0 ||
        correct > total) {
      return null;
    }
    return (correct: correct, total: total);
  }

  Future<void> submit(
    String unit,
    InformaticsPracticeStage stage,
    InformaticsScore score,
  ) async {
    if (score.total <= 0 || score.correct < 0 || score.correct > score.total) {
      throw ArgumentError.value(score, 'score');
    }
    final old = best(unit, stage);
    if (old != null && old.correct * score.total >= score.correct * old.total) {
      return;
    }
    if (!await prefs.setString(
      _key(unit, stage.name),
      '${score.correct}/${score.total}',
    )) {
      throw StateError('문제 풀이 기록을 저장하지 못했어요.');
    }
  }

  static bool earnsOrb(
    InformaticsPracticeStage stage,
    InformaticsScore score,
  ) =>
      stage == InformaticsPracticeStage.practicalTwo &&
      score.total >= 5 &&
      score.correct == score.total;

  /// Keep a long-lived marker in addition to the wallet's bounded claim history.
  Future<bool> claimOrb(
    String unit,
    Future<bool> Function(String key) earn,
  ) async {
    final marker = _key(unit, 'practicalTwo-orb');
    if (prefs.getBool(marker) ?? false) return false;
    final awarded = await earn(orbKey(unit));
    if (!await prefs.setBool(marker, true)) {
      throw StateError('구슬 수령 기록을 저장하지 못했어요.');
    }
    return awarded;
  }

  static String orbKey(String unit) => 'informatics:practice2:perfect:$unit';
}
