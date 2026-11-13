import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/duel/data/duel_online_bands.dart';
import 'package:morpheusmath/features/duel/data/duel_repository.dart';
import 'package:morpheusmath/features/duel/domain/duel_online.dart';
import 'package:morpheusmath/features/duel/presentation/duel_online_screen.dart';
import 'package:morpheusmath/features/duel/presentation/duel_page.dart';
import 'package:morpheusmath/features/duel/presentation/duel_theme.dart';
import 'package:morpheusmath/features/profile/data/profile_repository.dart';

class DuelOnlineCreateScreen extends ConsumerStatefulWidget {
  const DuelOnlineCreateScreen({super.key, required this.band});

  final DuelOnlineBand band;

  @override
  ConsumerState<DuelOnlineCreateScreen> createState() =>
      _DuelOnlineCreateScreenState();
}

class _DuelOnlineCreateScreenState
    extends ConsumerState<DuelOnlineCreateScreen> {
  late int _maxPlayers = DuelOnlineSettings.defaultMaxPlayers;
  late int _questionCount = DuelOnlineSettings.defaultQuestionCount;
  int _timeLimitMinutes = DuelOnlineSettings.defaultTimeLimitMinutes;
  DuelStartMode _startMode = DuelStartMode.auto;
  bool _busy = false;
  String? _error;

  DuelOnlineSettings get _settings => DuelOnlineSettings(
    band: widget.band,
    questionCount: _questionCount,
    timeLimitMinutes: _timeLimitMinutes,
    maxPlayers: _maxPlayers,
    startMode: _startMode,
  );

  Future<void> _create() async {
    final settings = _settings;
    if (!settings.isValid) {
      setState(() => _error = '방 설정을 다시 확인해 주세요.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final profile = ref.read(profileRepositoryProvider);
      final roomId = await ref
          .read(duelRepositoryProvider)
          .createOnlineRoom(
            settings: settings,
            characterId: profile.effectiveCharacterId,
            backgroundId: profile.effectiveBackgroundId,
            frameId: profile.effectiveFrameId,
          );
      if (!mounted) return;
      context.go(AppRoutes.duelLobbyOf(roomId));
    } catch (e) {
      if (mounted) {
        setState(() => _error = e.toString().replaceFirst('StateError: ', ''));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _back() => context.go(AppRoutes.duelOnlineBandOf(widget.band.name));

  @override
  Widget build(BuildContext context) {
    final settings = _settings;
    return DuelPage(
      title: '${widget.band.labelKo} 방 만들기',
      onBack: _back,
      leading: IconButton(
        tooltip: '채널로',
        icon: const Icon(Icons.arrow_back),
        onPressed: _back,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: DuelTheme.arenaBox(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '방 제목',
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
                const SizedBox(height: 6),
                Text(
                  settings.title,
                  style: const TextStyle(
                    color: DuelTheme.gold,
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '출제 범위  ${duelBandRangeLabel(widget.band)} · ${DuelOnlineBands.stageIds(widget.band).length}개 단원',
                  style: const TextStyle(color: DuelTheme.ink, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _chips(
            '인원',
            '대기실에 입장할 최대 인원',
            [for (var n = 2; n <= 8; n++) n],
            _maxPlayers,
            (n) => setState(() => _maxPlayers = n),
            (n) => '$n인',
          ),
          _chips(
            '문제 수',
            '모든 참가자에게 같은 문항이 출제됩니다',
            DuelOnlineSettings.questionCountOptions,
            _questionCount,
            (n) => setState(() => _questionCount = n),
            (n) => '$n문제',
          ),
          _chips(
            '제한 시간',
            '시간이 끝나면 현재 점수로 자동 제출됩니다',
            [for (var n = 2; n <= 10; n++) n],
            _timeLimitMinutes,
            (n) => setState(() => _timeLimitMinutes = n),
            (n) => '$n분',
          ),
          const _SettingLabel('시작', '2명 이상, 방 안 전원이 준비된 뒤'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final mode in DuelStartMode.values)
                ChoiceChip(
                  label: Text(mode.labelKo),
                  selected: _startMode == mode,
                  onSelected: (_) => setState(() => _startMode = mode),
                  selectedColor: DuelTheme.gold,
                  backgroundColor: DuelTheme.slotEmpty,
                  labelStyle: TextStyle(
                    color: _startMode == mode ? DuelTheme.bg : DuelTheme.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                _error!,
                style: const TextStyle(color: Colors.orangeAccent, fontSize: 12),
              ),
            ),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: DuelTheme.crimson,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
            onPressed: _busy ? null : _create,
            icon: const Icon(Icons.meeting_room_outlined),
            label: Text(
              _busy ? '대기실을 여는 중…' : '이 설정으로 방 만들기',
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chips(
    String title,
    String hint,
    List<int> values,
    int selected,
    ValueChanged<int> onSelected,
    String Function(int) label,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SettingLabel(title, hint),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final value in values)
              ChoiceChip(
                label: Text(label(value)),
                selected: selected == value,
                onSelected: (_) => onSelected(value),
                selectedColor: DuelTheme.gold,
                backgroundColor: DuelTheme.slotEmpty,
                labelStyle: TextStyle(
                  color: selected == value ? DuelTheme.bg : DuelTheme.ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}

class _SettingLabel extends StatelessWidget {
  const _SettingLabel(this.title, this.hint);

  final String title;
  final String hint;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            color: DuelTheme.ink,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            hint,
            style: const TextStyle(color: Colors.white54, fontSize: 11),
          ),
        ),
      ],
    ),
  );
}
