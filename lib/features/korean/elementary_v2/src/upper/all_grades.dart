/// 초1~6 국어 전체 — 학년군(1·2 / 3·4 / 5·6)을 바꾸며 고르는 통합 코스.
library;

import 'package:flutter/material.dart';
import '../course_flow.dart';
import '../data/chapter.dart';
import '../data/models.dart';
import '../widgets/common.dart';
import 'data/upper_units_3_4.dart';
import 'data/upper_units_5_6.dart';
import 'upper_models.dart';
import 'upper_select.dart';
import 'upper_unit_flow.dart';

/// 초3~4 또는 초5~6 코스: 단원 고르기 → 단원 공부 → 다시 고르기.
class UpperKoCourse extends StatefulWidget {
  const UpperKoCourse({
    super.key,
    required this.terms,
    required this.title,
    this.initialCompleted = const <String>{},
    this.unlockAll = false,
    this.onUnitCompleted,
    this.onRewardTap,
    this.selectTopBar,
    this.onAnswer,
    this.beforeOpen,
  });

  /// 단원을 열기 전 확인(학습 자유이용권). false면 열지 않는다.
  final Future<bool> Function(String unitId)? beforeOpen;
  final List<UpperKoTerm> terms;
  final String title;
  final Set<String> initialCompleted;
  final bool unlockAll;
  final void Function(UpperKoUnit unit, UpperResult result)? onUnitCompleted;
  final ValueChanged<RewardItem>? onRewardTap;
  final Widget? selectTopBar;
  final ValueChanged<bool>? onAnswer;

  @override
  State<UpperKoCourse> createState() => _UpperKoCourseState();
}

class _UpperKoCourseState extends State<UpperKoCourse> {
  late final Set<String> _completed = {...widget.initialCompleted};
  UpperKoUnit? _current;
  bool _review = false;
  int _term = 0;

  @override
  Widget build(BuildContext context) {
    final u = _current;
    if (u == null) {
      return UpperSelectScreen(
        terms: widget.terms,
        title: widget.title,
        completed: _completed,
        unlockAll: widget.unlockAll,
        initialTerm: _term,
        topBar: widget.selectTopBar,
        onTermChanged: (i) => _term = i,
        onOpen: (x) async {
          final gate = widget.beforeOpen;
          if (gate != null && (!await gate(x.id) || !mounted)) return;
          setState(() {
            _review = _completed.contains(x.id);
            _current = x;
          });
        },
      );
    }
    return UpperUnitFlow(
      key: ValueKey('uflow-${u.id}'),
      unit: u,
      reviewOnly: _review,
      onAnswer: widget.onAnswer,
      onRewardTap: widget.onRewardTap,
      onClose: () => setState(() => _current = null),
      onCompleted: (r) {
        setState(() => _completed.add(u.id));
        widget.onUnitCompleted?.call(u, r);
      },
    );
  }
}

/// 학년군 바꾸기 막대.
class GradeBandBar extends StatelessWidget {
  const GradeBandBar({super.key, required this.band, required this.onBand, this.onLeave});
  final int band;
  final ValueChanged<int> onBand;
  /// 국어학습실로 돌아갈 때. 있으면 학년군 막대 왼쪽에 돌아가기 버튼을 그린다.
  final VoidCallback? onLeave;
  static const labels = ['1·2학년', '3·4학년', '5·6학년'];
  static const keys = ['band-12', 'band-34', 'band-56'];

  @override
  Widget build(BuildContext context) {
    final b = ElemKoBreak.of(context);
    return Row(
      children: [
        if (onLeave != null) ...[
          Semantics(
            button: true,
            label: '국어학습실로 돌아가기',
            child: GestureDetector(
              key: const ValueKey('elem-ko-leave'),
              onTap: onLeave,
              child: PressScale(
                child: Padding(
                  padding: const EdgeInsets.only(right: 2),
                  child: Icon(Icons.arrow_back_rounded, size: b.isPhoneLandscape ? 20 : (b.isTablet ? 26 : 22), color: kSubText),
                ),
              ),
            ),
          ),
        ],
        Text('초등 국어', style: kStyle(b.isPhoneLandscape ? 13 : (b.isTablet ? 18 : 14), color: kSubText, height: 1.2)),
        SizedBox(width: b.spaceSm),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0) const SizedBox(width: 6),
                  Semantics(
                    button: true,
                    selected: i == band,
                    child: GestureDetector(
                      key: ValueKey(keys[i]),
                      onTap: () => onBand(i),
                      child: PressScale(
                        child: AnimatedContainer(
                          duration: Duration(milliseconds: fxReduced(context) ? 0 : 180),
                          curve: Curves.easeOut,
                          constraints: BoxConstraints(minHeight: b.isPhoneLandscape ? 30 : 40),
                          alignment: Alignment.center,
                          padding: EdgeInsets.symmetric(horizontal: b.isTablet ? 18 : 12, vertical: 2),
                          decoration: BoxDecoration(
                            color: i == band ? const Color(0xFF3B82C4) : Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: i == band ? const Color(0xFF3B82C4) : const Color(0xFFD5E3F0), width: 2),
                          ),
                          child: Text(labels[i], style: kStyle(b.isPhoneLandscape ? 13 : (b.isTablet ? 18 : 14), color: i == band ? Colors.white : const Color(0xFF2E6AA3), height: 1.2)),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// 초1~6 통합 코스.
class ElemKoAllCourse extends StatefulWidget {
  const ElemKoAllCourse({super.key, this.initialBand = 0, this.initialCompleted = const <String>{}, this.unlockAll = false, this.onRewardTap, this.onLeave, this.speaker = const ElemKoSilentSpeaker(), this.lowerSoundButton, this.onAnswer, this.beforeOpen});

  /// 학년군(0: 1·2, 1: 3·4, 2: 5·6)과 단원 id를 받아, 열어도 되면 true.
  final Future<bool> Function(int band, String unitId)? beforeOpen;
  final int initialBand;
  final Set<String> initialCompleted;
  final bool unlockAll;
  final ValueChanged<RewardItem>? onRewardTap;
  /// 국어학습실로 돌아가기. 학년 고르기 막대에 돌아가기 버튼이 생긴다.
  final VoidCallback? onLeave;
  final ElemKoSpeaker speaker;
  final Widget? lowerSoundButton;
  final ValueChanged<bool>? onAnswer;

  @override
  State<ElemKoAllCourse> createState() => _ElemKoAllCourseState();
}

class _ElemKoAllCourseState extends State<ElemKoAllCourse> {
  late int _band = widget.initialBand.clamp(0, 2);
  late final Set<String> _completed = {...widget.initialCompleted};

  @override
  Widget build(BuildContext context) {
    final bar = GradeBandBar(band: _band, onBand: (i) => setState(() => _band = i), onLeave: widget.onLeave);
    // 학년군을 바꾸면 화면이 부드럽게 바뀐다(200ms 페이드).
    final body = switch (_band) {
      0 => ElemKoCourse(
        key: const ValueKey('course-12'),
        speaker: widget.speaker,
        soundButton: widget.lowerSoundButton,
        onSfx: (kind, _) {
          if (kind == ElemKoSfx.correct) widget.onAnswer?.call(true);
          if (kind == ElemKoSfx.funnyWrong) widget.onAnswer?.call(false);
        },
        initialCompleted: _completed,
        unlockAll: widget.unlockAll,
        onRewardTap: widget.onRewardTap,
        selectTopBar: bar,
        onChapterCompleted: (ElemKoChapter c, ChapterResult r) => _completed.add(c.id),
        beforeOpen: widget.beforeOpen == null ? null : (id) => widget.beforeOpen!(0, id),
      ),
      1 => UpperKoCourse(
        key: const ValueKey('course-34'),
        onAnswer: widget.onAnswer,
        terms: kUpper34Terms,
        title: '3·4학년 국어 개념 교실',
        initialCompleted: _completed,
        unlockAll: widget.unlockAll,
        onRewardTap: widget.onRewardTap,
        selectTopBar: bar,
        onUnitCompleted: (u, r) => _completed.add(u.id),
        beforeOpen: widget.beforeOpen == null ? null : (id) => widget.beforeOpen!(1, id),
      ),
      _ => UpperKoCourse(
        key: const ValueKey('course-56'),
        onAnswer: widget.onAnswer,
        terms: kUpper56Terms,
        title: '5·6학년 국어 개념 교실',
        initialCompleted: _completed,
        unlockAll: widget.unlockAll,
        onRewardTap: widget.onRewardTap,
        selectTopBar: bar,
        onUnitCompleted: (u, r) => _completed.add(u.id),
        beforeOpen: widget.beforeOpen == null ? null : (id) => widget.beforeOpen!(2, id),
      ),
    };
    return AnimatedSwitcher(
      duration: Duration(milliseconds: fxReduced(context) ? 0 : 200),
      child: body,
    );
  }
}

/// 단독 실행용 초1~6 국어 앱.
class ElemKoAllApp extends StatelessWidget {
  const ElemKoAllApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: '모페스쿨 · 초등 국어',
    theme: ThemeData(fontFamily: 'ElemKoK', scaffoldBackgroundColor: kBg, useMaterial3: true, colorSchemeSeed: kGreen),
    home: const Scaffold(body: ElemKoAllCourse()),
  );
}

/// 초3~6 전체 단원(단원 지도 번호순, 48개).
final List<UpperKoUnit> kUpperUnits = [
  for (final t in [...kUpper34Terms, ...kUpper56Terms]) ...t.units,
];
