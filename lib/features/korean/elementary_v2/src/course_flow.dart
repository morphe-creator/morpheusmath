/// 초1~2 국어 전체 코스: 챕터 고르기 → 챕터 놀이 → 다시 고르기.
library;

import 'package:flutter/material.dart';
import 'chapter_flow.dart';
import 'data/chapter.dart';
import 'data/course.dart';
import 'data/models.dart';
import 'screens/chapter_select.dart';
import 'widgets/common.dart';

class ElemKoCourse extends StatefulWidget {
  const ElemKoCourse({
    super.key,
    this.initialCompleted = const <String>{},
    this.unlockAll = false,
    this.speaker = const ElemKoSilentSpeaker(),
    this.onSfx,
    this.onTtsState,
    this.onChapterCompleted,
    this.onRewardTap,
    this.terms = kElemKo12AllTerms,
    this.selectTopBar,
    this.soundButton,
    this.beforeOpen,
  });

  /// 단원을 열기 전 확인(학습 자유이용권). false면 열지 않는다.
  final Future<bool> Function(String chapterId)? beforeOpen;

  /// 고르기 화면의 학기 탭(기본: 1-1 … 2-2 + 1·2학년 더하기).
  final List<ElemKoTerm> terms;

  /// 고르기 화면 맨 위 막대(학년군 바꾸기).
  final Widget? selectTopBar;
  final Widget? soundButton;

  /// 이미 마친 챕터 id (앱 저장소에서 불러온 진도).
  final Set<String> initialCompleted;
  final bool unlockAll;
  final ElemKoSpeaker speaker;
  final ElemKoSfxCallback? onSfx;
  final ElemKoTtsStateCallback? onTtsState;

  /// 챕터를 끝까지 마쳤을 때 — 앱은 여기서 진도를 저장하고 보상을 지급한다.
  final void Function(ElemKoChapter chapter, ChapterResult result)? onChapterCompleted;
  final ValueChanged<RewardItem>? onRewardTap;

  @override
  State<ElemKoCourse> createState() => _ElemKoCourseState();
}

class _ElemKoCourseState extends State<ElemKoCourse> {
  late final Set<String> _completed = {...widget.initialCompleted};
  ElemKoChapter? _current;
  int _term = 0;

  @override
  Widget build(BuildContext context) {
    final ch = _current;
    if (ch == null) {
      return ChapterSelectScreen(
        completed: _completed,
        terms: widget.terms,
        topBar: widget.selectTopBar,
        soundButton: widget.soundButton,
        unlockAll: widget.unlockAll,
        initialTerm: _term,
        onTermChanged: (i) => _term = i,
        onOpen: (c) async {
          final gate = widget.beforeOpen;
          if (gate != null && (!await gate(c.id) || !mounted)) return;
          setState(() => _current = c);
        },
      );
    }
    return ChapterFlow(
      key: ValueKey('flow-${ch.id}'),
      chapter: ch,
      speaker: widget.speaker,
      soundButton: widget.soundButton,
      onSfx: widget.onSfx,
      onTtsState: widget.onTtsState,
      onRewardTap: widget.onRewardTap,
      onClose: () => setState(() => _current = null),
      onCompleted: (r) {
        setState(() => _completed.add(ch.id));
        widget.onChapterCompleted?.call(ch, r);
      },
    );
  }
}

/// 단독 실행용 전체 코스 앱.
class ElemKoCourseApp extends StatelessWidget {
  const ElemKoCourseApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '모페스쿨 · 초1~2 국어 그림책 놀이',
      theme: ThemeData(fontFamily: 'ElemKoK', scaffoldBackgroundColor: kBg, useMaterial3: true, colorSchemeSeed: kGreen),
      home: const Scaffold(body: ElemKoCourse()),
    );
  }
}
