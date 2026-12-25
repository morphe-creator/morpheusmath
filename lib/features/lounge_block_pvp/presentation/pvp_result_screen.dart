/// 대전 결과 화면(16:9). 승패 · KO/시간 종료 · 양쪽 점수 · 최대 콤보 · 보낸/상쇄/받은 함정.
library;

import 'package:flutter/material.dart';

import 'package:morpheusmath/features/lounge_block_game/presentation/lounge_block_bgm_scope.dart';
import 'package:morpheusmath/features/lounge_block_pvp/data/pvp_horong_progress.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_ai_levels.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_match.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_protocol.dart';
import 'package:morpheusmath/features/lounge_block_pvp/domain/pvp_rules.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_battle_screen.dart';
import 'package:morpheusmath/features/lounge_block_pvp/presentation/pvp_widgets.dart';

class LoungePvpResultScreen extends StatelessWidget {
  const LoungePvpResultScreen({
    super.key,
    required this.summary,
    this.onAgain,
    this.horongLevel,
    this.horongRecord,
    this.onNextLevel,
  });

  final PvpMatchSummary summary;

  /// 「다시 대전」 — 없으면 로비로 돌아간다(이 화면을 닫는다).
  final VoidCallback? onAgain;

  /// 「호롱이와 대결」 단계(없으면 일반 대전 결과).
  final PvpHorongLevel? horongLevel;

  /// 이번 판 진행도 기록(해금·최초 보상 안내).
  final PvpHorongMatchRecord? horongRecord;

  /// 「다음 단계 도전」 — 없으면 다음 단계 한 판을 바로 연다.
  final VoidCallback? onNextLevel;

  /// 이겼고 다음 단계가 있으면 그 단계.
  PvpHorongLevel? get nextHorongLevel {
    final lv = horongLevel;
    if (lv == null || lv.isMax) return null;
    final won = horongRecord?.won ?? summary.outcome == PvpOutcome.win;
    return won ? pvpHorongLevel(lv.level + 1) : null;
  }

  @override
  Widget build(BuildContext context) {
    final s = summary;
    final (title, color) = switch (s.outcome) {
      PvpOutcome.win => ('승리!', PvpPalette.accent),
      PvpOutcome.lose => ('패배', PvpPalette.rival),
      PvpOutcome.draw => ('무승부', PvpPalette.soft),
    };
    final reason = s.reason == PvpEndReason.ko
        ? (s.me.ko ? '내 보드가 가득 차 K.O.' : '상대 보드가 가득 차 K.O. 승')
        : '${s.settings.timeLimit.label} 시간 종료 · 점수 판정';
    return LoungeBlockBgmScope(
      child: Scaffold(
        backgroundColor: PvpPalette.bg,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.contain,
                child: SizedBox(
                  width: 1040,
                  height: 560,
                  child: Column(
                    children: [
                      SizedBox(
                        height: 130,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              PvpFitText(
                                title,
                                key: const ValueKey('pvp-result-title'),
                                alignment: Alignment.center,
                                style: TextStyle(color: color, fontSize: 64, fontWeight: FontWeight.w900, height: 1.1),
                              ),
                              PvpFitText(
                                reason,
                                key: const ValueKey('pvp-result-reason'),
                                alignment: Alignment.center,
                                style: const TextStyle(color: PvpPalette.ink, fontSize: 20, fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 6),
                              FittedBox(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    PvpBadge('${s.settings.mode.label} · ${s.settings.rule.label}', fontSize: 14),
                                    const SizedBox(width: 6),
                                    PvpBadge(s.settings.timeLimit.label, color: PvpPalette.soft, fontSize: 14),
                                    const SizedBox(width: 6),
                                    PvpBadge(s.settings.colors.label, color: const Color(0xFF8FD3FF), fontSize: 14),
                                  ],
                                ),
                              ),
                              if (horongLevel != null) ...[
                                const SizedBox(height: 6),
                                _horongBadges(horongLevel!, horongRecord),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: _card(
                                s.myName,
                                s.me,
                                PvpPalette.me,
                                s.outcome == PvpOutcome.win,
                                const ValueKey('pvp-result-me'),
                              ),
                            ),
                            const SizedBox(width: 16),
                            SizedBox(
                              width: 90,
                              child: Center(
                                child: PvpFitText(
                                  'VS',
                                  alignment: Alignment.center,
                                  style: TextStyle(
                                    color: PvpPalette.soft.withValues(alpha: 0.8),
                                    fontSize: 40,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _card(
                                s.opponentName,
                                s.opponent,
                                PvpPalette.rival,
                                s.outcome == PvpOutcome.lose,
                                const ValueKey('pvp-result-rival'),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 52,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 260,
                              child: FilledButton.icon(
                                key: const ValueKey('pvp-result-again'),
                                onPressed: onAgain ?? () => Navigator.of(context).maybePop(),
                                icon: const Icon(Icons.replay_rounded),
                                label: const PvpFitText(
                                  '다시 대전',
                                  alignment: Alignment.center,
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                                ),
                                style: FilledButton.styleFrom(
                                  backgroundColor: PvpPalette.accent,
                                  foregroundColor: PvpPalette.bg,
                                ),
                              ),
                            ),
                            if (nextHorongLevel != null) ...[
                              const SizedBox(width: 14),
                              SizedBox(
                                width: 300,
                                child: FilledButton.icon(
                                  key: const ValueKey('pvp-result-next'),
                                  onPressed: onNextLevel ??
                                      () => startPvpHorongBattle(
                                        context,
                                        settings: s.settings,
                                        myName: s.myName,
                                        level: nextHorongLevel!,
                                        replace: true,
                                      ),
                                  icon: const Icon(Icons.trending_up_rounded),
                                  label: PvpFitText(
                                    '다음 단계(Lv.${nextHorongLevel!.level}) 도전',
                                    alignment: Alignment.center,
                                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                                  ),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: PvpPalette.me,
                                    foregroundColor: PvpPalette.bg,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(width: 14),
                            SizedBox(
                              width: 260,
                              child: OutlinedButton.icon(
                                key: const ValueKey('pvp-result-exit'),
                                onPressed: () => Navigator.of(context).maybePop(),
                                icon: const Icon(Icons.grid_view_rounded),
                                label: const PvpFitText(
                                  '블록게임으로',
                                  alignment: Alignment.center,
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: PvpPalette.ink,
                                  side: const BorderSide(color: PvpPalette.accent),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _horongBadges(PvpHorongLevel lv, PvpHorongMatchRecord? r) {
    final badges = <Widget>[
      PvpBadge(lv.title, key: const ValueKey('pvp-result-horong-level'), color: PvpPalette.rival, fontSize: 14),
      if (r != null && r.firstClear) const PvpBadge('첫 클리어!', color: PvpPalette.accent, fontSize: 14),
      if (r != null && r.unlockedLevel != null)
        PvpBadge(
          'Lv.${r.unlockedLevel} 열림',
          key: const ValueKey('pvp-result-horong-unlock'),
          color: PvpPalette.me,
          fontSize: 14,
        ),
      if (r != null && r.rewardGranted)
        PvpBadge(
          '최초 클리어 보상 · ${r.rewardKind!.label} ${r.rewardAmount}개 받음',
          key: const ValueKey('pvp-result-horong-reward'),
          color: const Color(0xFFFFE9A8),
          fontSize: 14,
        ),
      if (r != null && r.rewardAlreadyClaimed)
        const PvpBadge(
          '최초 보상 수령 완료',
          key: ValueKey('pvp-result-horong-claimed'),
          color: PvpPalette.soft,
          fontSize: 14,
        ),
      if (r != null && r.newBest && r.won) const PvpBadge('단계 최고 점수!', color: Color(0xFF8FD3FF), fontSize: 14),
    ];
    return FittedBox(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < badges.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            badges[i],
          ],
        ],
      ),
    );
  }

  Widget _card(String name, PvpPlayerResult r, Color color, bool winner, Key key) {
    Widget row(String k, String v, {bool big = false}) => Expanded(
      child: Row(
        children: [
          Expanded(
            child: PvpFitText(
              k,
              style: const TextStyle(color: PvpPalette.soft, fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ),
          PvpFitText(
            v,
            alignment: Alignment.centerRight,
            style: TextStyle(color: PvpPalette.ink, fontSize: big ? 30 : 22, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
    return PvpPanel(
      key: key,
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      border: winner ? PvpPalette.accent : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 40,
            child: Row(
              children: [
                Icon(
                  winner ? Icons.emoji_events_rounded : Icons.person_rounded,
                  color: winner ? PvpPalette.accent : color,
                  size: 30,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: PvpFitText(
                    name,
                    style: TextStyle(color: color, fontSize: 26, fontWeight: FontWeight.w900),
                  ),
                ),
                if (r.ko) const PvpBadge('K.O.', color: PvpPalette.warn, fontSize: 14),
              ],
            ),
          ),
          const Divider(color: PvpPalette.line),
          row('점수', formatPvpScore(r.score), big: true),
          row('최대 콤보', '${r.maxCombo} COMBO'),
          row('보낸 함정 타일', '${r.trapsSent}개'),
          row('상쇄한 함정', '${r.trapsOffset}개'),
          row('받은 함정', '${r.trapsReceived}개'),
        ],
      ),
    );
  }
}
