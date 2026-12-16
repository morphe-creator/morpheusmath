/// 「숲속 소풍과 흉내 내는 말」 챕터 전체 흐름 (Step 1~4) + 단독 실행 앱.
library;

import 'package:flutter/material.dart';
import 'data/chapter.dart';
import 'data/content.dart';
import 'data/models.dart';
import 'screens/step1_storybook.dart';
import 'screens/step2_blocks.dart';
import 'screens/step3_detective.dart';
import 'screens/step4_reward.dart';
import 'widgets/common.dart';

class ChapterFlow extends StatefulWidget {
  const ChapterFlow({
    super.key,
    this.speaker = const ElemKoSilentSpeaker(),
    this.onSfx,
    this.onTtsState,
    this.onStepChanged,
    this.onCompleted,
    this.onRewardTap,
    this.reviewOnly = false,
    this.shardDrop = defaultShardDrop,
    this.chapter = kForestPicnicChapter,
    this.onClose,
    this.soundButton,
  });

  /// 읽어주기(TTS) 구현 — 앱에서는 기존 낭독 서비스를 감싸 넘긴다.
  final ElemKoSpeaker speaker;

  /// 효과음 트리거 (효과음 종류, 세부 이름)
  final ElemKoSfxCallback? onSfx;

  /// 읽어주기 재생/정지 상태 (읽는 글, 재생 중 여부)
  final ElemKoTtsStateCallback? onTtsState;

  /// 현재 단계(1~4)가 바뀔 때
  final ValueChanged<int>? onStepChanged;

  /// 챕터 완료(도감 화면 진입) 시 결과
  final ValueChanged<ChapterResult>? onCompleted;
  final ValueChanged<RewardItem>? onRewardTap;
  final bool reviewOnly;
  final ShardDropResolver shardDrop;
  final ElemKoChapter chapter;

  /// 있으면 머리말 왼쪽에 「단원 고르기」로 돌아가는 버튼을 둔다.
  final VoidCallback? onClose;
  final Widget? soundButton;

  @override
  State<ChapterFlow> createState() => _ChapterFlowState();
}

class _ChapterFlowState extends State<ChapterFlow> {
  int _step = 0;
  int _s1 = 0, _s2 = 0, _s3 = 0;
  int _round = 0;

  late final ChapterEnv _env = ChapterEnv(
    speaker: widget.speaker,
    onSfx: (s, d) => widget.onSfx?.call(s, d),
    onTtsState: (t, p) => widget.onTtsState?.call(t, p),
  );

  void _go(int step) {
    setState(() => _step = step);
    widget.onStepChanged?.call(step + 1);
    if (step == 3) {
      widget.onCompleted?.call(ChapterResult(step1: _s1, step2: _s2, step3: _s3));
    }
  }

  void _replay() {
    setState(() {
      _round++;
      _step = 0;
    });
    widget.onStepChanged?.call(1);
  }

  @override
  Widget build(BuildContext context) {
    final ch = widget.chapter;
    final Widget body = switch (_step) {
      0 => StorybookStep(key: ValueKey('step1-$_round'), env: _env, scenes: ch.stories, onDone: (n) {
          _s1 = n;
          _go(1);
        }),
      1 => SentenceBlocksStep(key: ValueKey('step2-$_round'), env: _env, items: ch.sentences, onDone: (n) {
          _s2 = n;
          _go(2);
        }),
      2 => DetectiveStep(key: ValueKey('step3-$_round'), env: _env, items: ch.detectives, onDone: (n) {
          _s3 = n;
          _go(3);
        }),
      _ => CompletionStep(
          key: ValueKey('step4-$_round'),
          env: _env,
          chapter: ch,
          result: ChapterResult(step1: _s1, step2: _s2, step3: _s3),
          reviewOnly: widget.reviewOnly,
          shardDrop: widget.shardDrop,
          onReplay: _replay,
          onRewardTap: widget.onRewardTap,
        ),
    };
    return ColoredBox(
      color: kBg,
      child: SafeArea(
        bottom: false,
        child: Column(children: [
          _Header(step: _step, title: ch.title, onClose: widget.onClose, soundButton: widget.soundButton),
          Expanded(child: body),
        ]),
      ),
    );
  }
}

const _stepNames = ['그림책 모험', '말덩어리 놀이', '말풍선 탐정', '동화 도감'];

class _Header extends StatelessWidget {
  const _Header({required this.step, required this.title, this.onClose, this.soundButton});
  final int step;
  final String title;
  final VoidCallback? onClose;
  final Widget? soundButton;
  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('chapter-header'),
      padding: EdgeInsets.fromLTRB(16, ElemKoBreak.of(context).headerPadV, 16, ElemKoBreak.of(context).headerPadV),
      child: LayoutBuilder(builder: (context, c) {
        final b = ElemKoBreak.of(context);
        final wide = c.maxWidth >= 640;
        final compactPills = c.maxWidth < 480;
        final pills = Row(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 0; i < 4; i++) ...[
            _pill(i, wide, compactPills, b),
            if (i < 3) const SizedBox(width: 6),
          ],
        ]);
        return Row(children: [
          if (onClose != null) ...[
            Semantics(
              button: true,
              label: '단원 고르기',
              child: PressScale(child: InkWell(
                key: const ValueKey('chapter-close'),
                onTap: onClose,
                customBorder: const CircleBorder(),
                child: Container(
                  width: b.isPhoneLandscape ? 34 : (b.isTablet ? 48 : 40),
                  height: b.isPhoneLandscape ? 34 : (b.isTablet ? 48 : 40),
                  decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: const Color(0xFFE8D6B5), width: 2)),
                  child: Icon(Icons.grid_view_rounded, size: b.isPhoneLandscape ? 18 : (b.isTablet ? 26 : 22), color: kSubText),
                ),
              ),)
            ),
            SizedBox(width: b.spaceSm),
          ],
          Expanded(
            child: Text('국어 · $title', maxLines: 1, overflow: TextOverflow.ellipsis, style: kStyle(wide ? b.headerTitleWide : b.headerTitle, weight: FontWeight.w800)),
          ),
          if (soundButton != null) soundButton!,
          SizedBox(width: b.spaceSm),
          pills,
        ]);
      }),
    );
  }

  Widget _pill(int i, bool wide, bool compact, ElemKoBreak b) {
    final active = i == step;
    final done = i < step;
    final bg = active ? kGreen : (done ? const Color(0xFFBFE6C4) : const Color(0xFFF1E6CC));
    final fg = active ? Colors.white : kText;
    return Container(
      key: ValueKey('pill-$i'),
      padding: EdgeInsets.symmetric(horizontal: wide ? (b.isTablet ? 14 : 12) : 9, vertical: b.isTablet ? 6 : 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
      child: Semantics(
        selected: active,
        label: '${i + 1} ${_stepNames[i]}',
        excludeSemantics: true,
        child: Text(
          !compact && (wide || active) ? '${i + 1} ${_stepNames[i]}' : '${i + 1}',
          style: kStyle(wide ? b.type(15) : b.type(13), color: fg, height: 1.2),
          maxLines: 1,
        ),
      ),
    );
  }
}

/// 단독 실행용 앱 — 시범 1챕터만 (flutter run -d chrome 등). 전체 코스는 [ElemKoCourseApp].
class ForestPicnicApp extends StatelessWidget {
  const ForestPicnicApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '모페스쿨 · $kChapterTitle',
      theme: ThemeData(fontFamily: 'ElemKoK', scaffoldBackgroundColor: kBg, useMaterial3: true, colorSchemeSeed: kGreen),
      home: const Scaffold(body: ChapterFlow()),
    );
  }
}
