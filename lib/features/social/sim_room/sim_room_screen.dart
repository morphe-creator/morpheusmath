/// 사회 통합 시뮬레이션룸: 시뮬레이션 게임 목록(1호 대항해 모페 거상).
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';

import 'castaway/castaway_screen.dart';
import 'sail/data/sail_adapters.dart';
import 'sail/data/sail_dev_gate.dart';
import 'sail/data/sail_repository.dart';
import 'sail/presentation/sail_art.dart';
import 'sail/presentation/sail_game_screen.dart';
import 'sail/presentation/sail_theme.dart';
import 'sim_room_leave.dart';

class SocialSimRoomScreen extends ConsumerStatefulWidget {
  const SocialSimRoomScreen({super.key});

  static Route<void> route() => MaterialPageRoute(builder: (_) => const SocialSimRoomScreen());

  @override
  ConsumerState<SocialSimRoomScreen> createState() => _SocialSimRoomScreenState();
}

class _AppSailScreen extends ConsumerWidget {
  const _AppSailScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(horongOrbControllerProvider.select((wallet) => wallet.balance));
    return SailGameScreen(
      wallet: _AppSailWallet(ref.read(horongOrbControllerProvider.notifier)),
      sharedOrbBalance: balance,
    );
  }
}

class _AppSailWallet implements SailWalletAdapter {
  const _AppSailWallet(this._controller);

  final HorongOrbController _controller;

  @override
  String get currencyLabel => '호롱의 구슬';

  @override
  Future<int> balance() async => _controller.balance;

  @override
  Future<bool> spend(int amount, {required String reason}) =>
      _controller.spend(amount, reason: reason, contentId: 'social_sim_sail');
}

class _SocialSimRoomScreenState extends ConsumerState<SocialSimRoomScreen> {
  late final QuizSoundService _appSound;
  late final Future<bool> _showCastaway = _canOpenCastaway();

  Future<bool> _canOpenCastaway() async {
    if (kReleaseMode) return false;
    try {
      final prefs = await SharedPreferences.getInstance();
      return sailIsDeveloper(prefs);
    } catch (_) {
      return false;
    }
  }

  Future<void> _openCastaway() async {
    if (!await _canOpenCastaway() || !mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const CastawayScreen()),
    );
  }

  @override
  void initState() {
    super.initState();
    // 이 방과 내부 게임은 자체 BGM을 사용하므로 앱 공용 BGM을 잠시 멈춘다.
    _appSound = ref.read(quizSoundServiceProvider);
    unawaited(_appSound.suppressBackground());
  }

  @override
  void dispose() {
    unawaited(_appSound.releaseBackgroundSuppression());
    super.dispose();
  }

  Future<void> _openSail({required bool restart}) async {
    if (restart) {
      final confirmed = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          title: const Text('처음부터 시작할까요?'),
          content: const Text(
            '현재 항해와 무역 진행 상황을 지우고 새 배로 다시 시작해요.\n'
            '최고 기록과 지난 시즌 기록, 소리 설정은 그대로 보관돼요.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('취소'),
            ),
            FilledButton(
              key: const ValueKey('simroom-sail-restart-confirm'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('처음부터 시작'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      final prefs = await SharedPreferences.getInstance();
      await SailRepository(prefs).resetCurrentGame();
      if (!mounted) return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const _AppSailScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: SimLeaveScope(
        title: '잠시 나갈까요?',
        message: '시뮬레이션 룸을 잠시 나가요. 게임 진행 상황은 저장되어 다시 들어오면 이어서 할 수 있어요.',
        child: Builder(
          builder: (context) => Scaffold(
          backgroundColor: SailColors.ink,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  IconButton(
                    key: const ValueKey('simroom-back'),
                    tooltip: '나가기',
                    onPressed: () => SimLeaveScope.request(context),
                    icon: const Icon(Icons.arrow_back_rounded, color: SailColors.holo),
                  ),
                  const Expanded(child: Text('사회 통합 시뮬레이션룸', style: kSailTitle, maxLines: 1, overflow: TextOverflow.ellipsis)),
                ]),
                const Padding(
                  padding: EdgeInsets.only(left: 12, bottom: 12),
                  child: Text('배운 개념을 직접 굴려 보는 실시간 시뮬레이션이에요.', style: kSailDim),
                ),
                Expanded(
                  child: ListView(scrollDirection: Axis.horizontal, children: [
                    _SimCard(
                      key: const ValueKey('simroom-sail'),
                      no: 1,
                      title: '대항해 모페 거상',
                      desc: '작은 배 한 척으로 시작해 8개 항구를 오가며 무역해요. 수요·공급, 비용과 수익, 신뢰와 흥정, 계절과 날씨, 위험 관리를 배워요. 한 시즌은 현실 7일이에요.',
                      tags: const ['경제', '지리', '수학'],
                      onTap: () => _openSail(restart: false),
                      onRestart: () => _openSail(restart: true),
                    ),
                    FutureBuilder<bool>(
                      future: _showCastaway,
                      builder: (context, snapshot) {
                        final canOpen = snapshot.data == true;
                        return _SimCard(
                          key: const ValueKey('simroom-castaway'),
                          no: 2,
                          title: '엘리아 표류기',
                          desc: canOpen
                              ? '폭풍 뒤 해변에서 엘리아와 호롱이를 만나 첫 소금을 얻는 장면까지 볼 수 있어요.'
                              : '업데이트 중',
                          tags: canOpen ? const ['개발 미리보기'] : const [],
                          onTap: canOpen ? _openCastaway : null,
                          onRestart: null,
                        );
                      },
                    ),
                  ]),
                ),
              ]),
            ),
          ),
        ),
        ),
      ),
    );
  }
}

class _SimCard extends StatelessWidget {
  const _SimCard({
    super.key,
    required this.no,
    required this.title,
    required this.desc,
    required this.tags,
    required this.onTap,
    required this.onRestart,
  });
  final int no;
  final String title;
  final String desc;
  final List<String> tags;
  final VoidCallback? onTap;
  final VoidCallback? onRestart;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 14),
      child: SizedBox(
        width: 320,
        child: GestureDetector(
          onTap: onTap,
          child: SailGlass(
            glow: onTap == null ? SailColors.holoDim : SailColors.holo,
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                SailChip('$no호', color: SailColors.gold),
                const Spacer(),
                if (onTap != null && no == 1) const SailShipGlyph(typeId: 'carrack', size: 44),
                if (onTap != null && no == 2) const Icon(Icons.landscape_outlined, color: SailColors.holo, size: 32),
              ]),
              const SizedBox(height: 6),
              Text(title, style: kSailTitle.copyWith(fontSize: 20)),
              const SizedBox(height: 6),
              Expanded(child: SingleChildScrollView(child: Text(desc, style: kSailBody))),
              Wrap(spacing: 6, children: [for (final t in tags) SailChip(t)]),
              if (onTap != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: SailHoloButton(
                        label: no == 2 ? '미리보기' : '이어하기',
                        icon: Icons.play_arrow_rounded,
                        onPressed: onTap,
                      ),
                    ),
                    if (onRestart != null) const SizedBox(width: 8),
                    if (onRestart != null) Expanded(
                      child: SailHoloButton(
                        key: const ValueKey('simroom-sail-restart'),
                        label: '처음부터',
                        icon: Icons.restart_alt_rounded,
                        color: SailColors.warn,
                        onPressed: onRestart,
                      ),
                    ),
                  ],
                ),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}
