/// Step 4 — 완료 화면: 동화 도감 스티커 + 공용 보상 바(호롱의 구슬·별빛 파편) + 블록게임 사용처 안내.
library;

import 'package:flutter/material.dart';
import '../art/scenes.dart';
import '../data/chapter.dart';
import '../data/content.dart';
import '../data/models.dart';
import '../widgets/common.dart';

class CompletionStep extends StatefulWidget {
  const CompletionStep({
    super.key,
    required this.env,
    required this.result,
    this.reviewOnly = false,
    this.shardDrop = defaultShardDrop,
    this.onReplay,
    this.onRewardTap,
    this.chapter = kForestPicnicChapter,
  });
  final ChapterEnv env;
  final ChapterResult result;
  final ElemKoChapter chapter;

  /// 내 학년보다 아래 콘텐츠를 복습으로 푼 경우 — 도감은 주되 재화는 주지 않는다.
  final bool reviewOnly;
  final ShardDropResolver shardDrop;
  final VoidCallback? onReplay;

  /// 보상 칩을 눌렀을 때 호출(안내 시트와 별개로 앱이 추가 처리).
  final ValueChanged<RewardItem>? onRewardTap;

  @override
  State<CompletionStep> createState() => _CompletionStepState();
}

class _CompletionStepState extends State<CompletionStep> {
  late final List<RewardItem> _rewards = buildRewards(widget.result, reviewOnly: widget.reviewOnly, shardDrop: widget.shardDrop, orbReason: widget.chapter.orbReasonOrDefault);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final env = widget.env;
      env.sfx(ElemKoSfx.stickerGet, widget.chapter.id);
      for (final r in _rewards) {
        env.sfx(r.kind == RewardKind.orb ? ElemKoSfx.orbGet : ElemKoSfx.shardGet, '${r.name}+${r.qty}');
      }
    });
  }

  void _showGuide(RewardItem? tapped) {
    if (tapped != null) widget.onRewardTap?.call(tapped);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 720),
      builder: (ctx) => _GuideSheet(tapped: tapped),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.result;
    final ch = widget.chapter;
    return Column(children: [
      Expanded(
        child: StepLayout(
          artFlex: 8,
          panelFlex: 12,
          art: _CardHero(env: widget.env, chapter: ch),
          panel: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('「${ch.cardName}」 동화 도감 카드를 얻었어요!', key: const ValueKey('s4-title'), style: kStyle(ElemKoBreak.of(context).type(28), weight: FontWeight.w800, height: 1.35)),
            SizedBox(height: ElemKoBreak.of(context).spaceSm),
            HorongSays(text: ch.rewardSaysOrDefault),
            SizedBox(height: ElemKoBreak.of(context).spaceMd),
            SoftCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('오늘 배운 말', style: kStyle(ElemKoBreak.of(context).type(17), color: kSubText)),
                SizedBox(height: ElemKoBreak.of(context).spaceSm),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final w in ch.learnedWords)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(color: kSunSoft, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE5A92B), width: 2)),
                      child: Text(w, style: kStyle(ElemKoBreak.of(context).type(22), weight: FontWeight.w800)),
                    ),
                ]),
                SizedBox(height: ElemKoBreak.of(context).spaceMd),
                Text('첫 도전 정답 ${r.correct} / ${r.total}', key: const ValueKey('s4-score'), style: kStyle(ElemKoBreak.of(context).type(19), color: const Color(0xFF2B7A43))),
              ]),
            ),
            if (widget.onReplay != null) ...[
              SizedBox(height: ElemKoBreak.of(context).spaceMd),
              Align(
                alignment: Alignment.centerLeft,
                child: BigButton(key: const ValueKey('s4-replay'), onTap: widget.onReplay, minHeight: ElemKoBreak.of(context).isTablet ? 68 : 56, child: Text('이야기 다시 놀기', style: kStyle(ElemKoBreak.of(context).type(20)))),
              ),
            ],
          ]),
        ),
      ),
      _RewardBar(rewards: _rewards, reviewOnly: widget.reviewOnly, onTapItem: _showGuide),
    ]);
  }
}

/// 도감 카드가 통통 튀며 나타나는 영역
class _CardHero extends StatelessWidget {
  const _CardHero({required this.env, required this.chapter});
  final ChapterEnv env;
  final ElemKoChapter chapter;
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final maxH = c.maxHeight.isFinite ? c.maxHeight : 360.0;
      final maxW = c.maxWidth.isFinite ? c.maxWidth : 300.0;
      final maxCard = ElemKoBreak.of(context).isTablet ? 380.0 : 300.0;
      final size = (maxH / 1.32).clamp(120.0, maxCard).clamp(0.0, maxW);
      return Center(
        child: Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [
          SizedBox(width: size * 1.5, height: size * 1.5, child: const SparkleBurst(count: 14)),
          TweenAnimationBuilder<double>(
            key: const ValueKey('s4-card-anim'),
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 800),
            curve: Curves.elasticOut,
            builder: (context, v, child) => Transform.rotate(angle: (1 - v) * -0.25, child: Transform.scale(scale: 0.3 + 0.7 * v, child: child)),
            child: Semantics(
              label: '${chapter.cardName} 동화 도감 카드',
              child: CollectionCardArt(key: const ValueKey('s4-card'), size: size, name: chapter.cardName, caption: chapter.cardCaption),
            ),
          ),
        ]),
      );
    });
  }
}

/// 모페스쿨 공용 하단 보상 바: 아이콘 · 이름 · 수량 · 사유. 칩을 누르면 사용처 안내.
class _RewardBar extends StatelessWidget {
  const _RewardBar({required this.rewards, required this.reviewOnly, required this.onTapItem});
  final List<RewardItem> rewards;
  final bool reviewOnly;
  final ValueChanged<RewardItem?> onTapItem;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('reward-bar'),
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      decoration: const BoxDecoration(
        color: Color(0xFFFFF0CC),
        border: Border(top: BorderSide(color: Color(0xFFE5A92B), width: 3)),
      ),
      child: reviewOnly
          ? GestureDetector(
              key: const ValueKey('reward-review-only'),
              behavior: HitTestBehavior.opaque,
              onTap: () => onTapItem(null),
              child: Row(children: [
                const HorongAvatar(size: 44),
                const SizedBox(width: 10),
                Expanded(child: Text(kReviewOnlyText, style: kStyle(ElemKoBreak.of(context).type(17), height: 1.35))),
              ]),
            )
          : Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('얻은 보상', style: kStyle(ElemKoBreak.of(context).type(16), color: const Color(0xFF8A5A00))),
                for (final r in rewards) _chip(context, r),
              ],
            ),
    );
  }

  Widget _chip(BuildContext context, RewardItem r) {
    return Semantics(
      button: true,
      label: '${r.name} ${r.qty}개, ${r.reason}. 누르면 사용처를 알려 줘요',
      child: PressScale(child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          key: ValueKey('reward-chip-${r.kind.name}'),
          borderRadius: BorderRadius.circular(20),
          onTap: () => onTapItem(r),
          child: Container(
            constraints: BoxConstraints(minHeight: ElemKoBreak.of(context).buttonH, minWidth: 220),
            padding: const EdgeInsets.fromLTRB(10, 6, 14, 6),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFE5A92B), width: 2.5)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              RewardIcon(kind: r.kind, size: 44),
              const SizedBox(width: 8),
              Flexible(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  CountUp(value: r.qty, builder: (context, n) => Text('${r.name} +$n', style: kStyle(ElemKoBreak.of(context).type(19), weight: FontWeight.w800, height: 1.2))),
                  Text(r.reason, style: kStyle(ElemKoBreak.of(context).type(14), color: kSubText, weight: FontWeight.w500, height: 1.25)),
                ]),
              ),
            ]),
          ),
        ),
      )),
    );
  }
}

/// 초등학생용 블록게임 사용처 안내 시트
class _GuideSheet extends StatelessWidget {
  const _GuideSheet({required this.tapped});
  final RewardItem? tapped;
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        key: const ValueKey('reward-sheet'),
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: kBg, borderRadius: BorderRadius.circular(28), border: Border.all(color: const Color(0xFFE5A92B), width: 3)),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.78),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Flexible(
              child: SingleChildScrollView(
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Row(children: [
                    if (tapped != null) RewardIcon(kind: tapped!.kind, size: 44) else const HorongAvatar(size: 44),
                    const SizedBox(width: 10),
                    Expanded(child: Text(kOrbGuideTitle, style: kStyle(ElemKoBreak.of(context).type(21), weight: FontWeight.w800, height: 1.3))),
                  ]),
                  const SizedBox(height: 12),
                  for (final line in kOrbGuideLines)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: SoftCard(child: Text(line, style: kStyle(ElemKoBreak.of(context).type(19), height: 1.45))),
                    ),
                ]),
              ),
            ),
            const SizedBox(height: 8),
            BigButton(key: const ValueKey('reward-sheet-close'), color: kGreen, borderColor: const Color(0xFF2B7A43), onTap: () => Navigator.of(context).pop(), child: Text('알겠어요!', style: kStyle(ElemKoBreak.of(context).type(22), color: Colors.white, weight: FontWeight.w800))),
          ]),
        ),
      ),
    );
  }
}
