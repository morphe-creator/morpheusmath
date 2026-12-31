/// 초등 과정용 호롱·학생 아바타와, 끄기 쉬운 호롱 포인트.
///
/// 호롱 그림은 1층 로비에 실제로 있는 부엉이 자산을 잘라 쓴다.
/// 은설·흑설 자산은 쓰지 않는다.
library;

import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_math_text.dart';
import 'package:morpheusmath/features/profile/data/profile_repository.dart';
import 'package:morpheusmath/features/profile/domain/profile_catalog.dart';
import 'package:morpheusmath/features/profile/widgets/profile_composer.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 초등 호롱 아바타·포인트 상수.
abstract final class ElemHollong {
  /// 과정 첫 화면의 오늘의 수수께끼, 다음 유형 물음표 옆 힌트, 단원 완료 축하.
  /// 끄려면 이 값만 false 로 두면 된다. 개념정리 메신저 말풍선은 유지한다.
  static const bool points = true;

  /// 1층 로비 배경. 호롱(하얀 부엉이)이 그려져 있는 파일.
  static const String lobbyAsset = 'assets/image/intro/lobby_hallway_v3.webp';

  /// 로비 그림에서 호롱 얼굴·조끼를 담는 영역(픽셀 148,252 ~ 300,470, 원본 1536×1024).
  static const Rect bustNorm = Rect.fromLTRB(
    148 / 1536,
    252 / 1024,
    300 / 1536,
    470 / 1024,
  );
}

/// 로비 자른 그림 대신 쓸 얼굴 그림(과학 단원 호롱이 등). 없으면 로비 그림을 자른다.
class ElemHollongFaceScope extends InheritedWidget {
  const ElemHollongFaceScope({super.key, required this.asset, required super.child});

  final String asset;

  static String? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ElemHollongFaceScope>()?.asset;

  @override
  bool updateShouldNotify(ElemHollongFaceScope old) => old.asset != asset;
}

/// 로비 호롱을 동그랗게 잘라 보여 준다.
class ElemHollongAvatar extends StatelessWidget {
  const ElemHollongAvatar({super.key, this.size = 48});

  final double size;

  @override
  Widget build(BuildContext context) {
    final face = ElemHollongFaceScope.maybeOf(context);
    if (face != null) {
      return Semantics(
        label: '호롱',
        child: SizedBox(
          width: size,
          height: size,
          child: ClipOval(
            child: ColoredBox(
              color: const Color(0xFFE8F0F4),
              child: Image.asset(
                face,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.medium,
                errorBuilder: (_, _, _) => const ColoredBox(
                  color: Color(0xFFE8F0F4),
                  child: Center(child: Icon(Icons.nightlight_round, color: EyChrome.ink, size: 28)),
                ),
              ),
            ),
          ),
        ),
      );
    }
    final crop = ElemHollong.bustNorm;
    final imgW = size / crop.width;
    final imgH = size / crop.height;
    return Semantics(
      label: '호롱',
      child: SizedBox(
        width: size,
        height: size,
        child: ClipOval(
          child: ColoredBox(
            color: const Color(0xFFE8F0F4),
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned(
                  left: -crop.left * imgW,
                  top: -crop.top * imgH,
                  width: imgW,
                  height: imgH,
                  child: Image.asset(
                    ElemHollong.lobbyAsset,
                    fit: BoxFit.fill,
                    filterQuality: FilterQuality.medium,
                    errorBuilder: (_, _, _) => const ColoredBox(
                      color: Color(0xFFE8F0F4),
                      child: Center(
                        child: Icon(Icons.nightlight_round, color: EyChrome.ink, size: 28),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 앱에 저장된 학생 프로필 사진/아바타. 없으면 기본 아바타.
class ElemStudentAvatar extends StatefulWidget {
  const ElemStudentAvatar({super.key, this.size = 48});

  final double size;

  @override
  State<ElemStudentAvatar> createState() => _ElemStudentAvatarState();
}

class _ElemStudentAvatarState extends State<ElemStudentAvatar> {
  ProfileRepository? _repo;
  File? _composed;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      final repo = ProfileRepository(prefs);
      File? file;
      final path = repo.composedPath;
      if (path != null && path.isNotEmpty) {
        final f = File(path);
        if (f.existsSync()) file = f;
      }
      setState(() {
        _repo = repo;
        _composed = file;
      });
    } catch (_) {
      if (mounted) setState(() => _repo = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    Widget face;
    final composed = _composed;
    if (composed != null) {
      face = Image.file(composed, fit: BoxFit.cover, errorBuilder: (_, _, _) => _defaultFace());
    } else if (_repo != null) {
      face = FittedBox(
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: size,
          height: size * 3 / 2,
          child: ProfileComposer.fromIds(
            characterId: _repo!.effectiveCharacterId,
            backgroundId: _repo!.effectiveBackgroundId,
            frameId: _repo!.effectiveFrameId,
            showCharacter: true,
            borderRadius: BorderRadius.zero,
          ),
        ),
      );
    } else {
      face = _defaultFace();
    }
    return Semantics(
      label: '학생',
      child: SizedBox(
        width: size,
        height: size,
        child: ClipOval(
          child: ColoredBox(color: const Color(0xFFE8E4D8), child: face),
        ),
      ),
    );
  }

  Widget _defaultFace() {
    return ProfileComposer.fromIds(
      characterId: ProfileCatalog.defaultCharacterId,
      backgroundId: ProfileCatalog.defaultBackgroundId,
      frameId: ProfileCatalog.defaultFrameId,
      showCharacter: true,
      borderRadius: BorderRadius.zero,
    );
  }
}

/// 저장된 닉네임이 있으면 쓰고, 없으면 '학생'.
Future<String> elemStudentLabel() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final custom = prefs.getString(StorageKeys.customDisplayName)?.trim();
    if (custom != null && custom.isNotEmpty) return custom;
    if (!FamilyAccessPolicy.onlineAllowed) return '학생';
    final google = prefs.getString(StorageKeys.googleUserDisplayName)?.trim();
    if (google != null && google.isNotEmpty) return google;
  } catch (_) {}
  return '학생';
}

/// 오늘의 수수께끼: 기존 유형 단계에서 문항 하나를 꺼낸다.
class ElemRiddlePick {
  const ElemRiddlePick({
    required this.unit,
    required this.tree,
    required this.stageIndex,
    required this.problem,
  });

  final ElemUnit unit;
  final ElemTree tree;
  final int stageIndex;
  final ElemProblem problem;

  ElemStage get stage => tree.stages[stageIndex];
}

ElemRiddlePick? elemTodaysRiddle(
  ElemGradeCourse course, {
  bool Function(String stageId)? passed,
  DateTime? now,
  int preferUnitIndex = 0,
}) {
  if (course.units.isEmpty) return null;
  final day = now ?? DateTime.now();
  final seed = day.year * 10000 + day.month * 100 + day.day + course.grade * 17;
  final rnd = Random(seed);
  bool done(ElemStage s) => passed?.call(s.id) ?? false;

  List<({ElemUnit unit, ElemTree tree, int index})> collect(bool Function(ElemStage) ok) {
    final out = <({ElemUnit unit, ElemTree tree, int index})>[];
    for (final u in course.units) {
      for (final t in u.allTrees) {
        for (var i = 0; i < t.stages.length; i++) {
          if (ok(t.stages[i])) out.add((unit: u, tree: t, index: i));
        }
      }
    }
    return out;
  }

  final preferId = course.units[preferUnitIndex.clamp(0, course.units.length - 1)].id;
  var pool = collect((s) => !done(s));
  final inUnit = pool.where((e) => e.unit.id == preferId).toList();
  if (inUnit.isNotEmpty) pool = inUnit;
  if (pool.isEmpty) {
    pool = collect((_) => true);
    final again = pool.where((e) => e.unit.id == preferId).toList();
    if (again.isNotEmpty) pool = again;
  }
  if (pool.isEmpty) return null;
  final pick = pool[rnd.nextInt(pool.length)];
  final problem = pick.tree.stages[pick.index].gen(Random(seed + pick.index * 13), 1);
  return ElemRiddlePick(unit: pick.unit, tree: pick.tree, stageIndex: pick.index, problem: problem);
}

/// 오늘의 수수께끼 한 줄 카드.
class ElemRiddleBanner extends StatelessWidget {
  const ElemRiddleBanner({super.key, required this.pick, required this.onStart});

  final ElemRiddlePick pick;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Material(
      key: const ValueKey('elem-riddle'),
      color: EyChrome.paperDeep,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
        child: Row(
          children: [
            const ElemHollongAvatar(size: 44),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '오늘의 수수께끼',
                    style: TextStyle(color: EyChrome.ink, fontSize: 14, fontWeight: FontWeight.w900),
                  ),
                  // 문제 글의 지수 · 근호 · 분수는 수식으로 그린다(날것 ^{ · √{ 가 보이지 않게).
                  elemMathText(
                    pick.problem.prompt.replaceAll('\n', ' '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: EyChrome.inkSoft, fontSize: 15, fontWeight: FontWeight.w700, height: 1.3),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              key: const ValueKey('elem-riddle-go'),
              onPressed: onStart,
              child: const Text('풀어 보기'),
            ),
          ],
        ),
      ),
    );
  }
}

/// 잠긴/다음 유형 옆의 호롱 힌트 한 줄.
class ElemHollongHint extends StatelessWidget {
  const ElemHollongHint({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      key: const ValueKey('elem-hollong-hint'),
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          const ElemHollongAvatar(size: 32),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: EyChrome.inkSoft, fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

/// 단원을 모두 마쳤을 때 호롱 축하.
class ElemHollongCelebrate extends StatelessWidget {
  const ElemHollongCelebrate({super.key, required this.unitTitle});

  final String unitTitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      key: const ValueKey('elem-hollong-celebrate'),
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          const ElemHollongAvatar(size: 40),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '「$unitTitle」을 모두 해냈어요. 정말 잘했어요!',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: EyChrome.ink, fontSize: 16, fontWeight: FontWeight.w800, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }
}
