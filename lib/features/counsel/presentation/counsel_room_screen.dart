import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/app_portrait_lock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/cloud_ai_error_dialog.dart';
import 'package:morpheusmath/core/services/cloud_ai_provider_utils.dart';
import 'package:morpheusmath/features/settings/presentation/gemini_api_key_screen.dart';
import 'package:morpheusmath/core/services/haptic_service.dart';
import 'package:morpheusmath/core/widgets/rainbow_star_icon.dart';
import 'package:morpheusmath/features/counsel/data/counsel_form_inventory.dart';
import 'package:morpheusmath/features/counsel/domain/counsel_character.dart';
import 'package:morpheusmath/features/counsel/domain/counsel_letter.dart';
import 'package:morpheusmath/features/counsel/domain/counsel_survey.dart';
import 'package:morpheusmath/features/counsel/services/counsel_letter_service.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/core/services/wallet_star_gate.dart';

class CounselRoomScreen extends ConsumerStatefulWidget {
  const CounselRoomScreen({super.key, required this.characterId});

  final CounselCharacterId characterId;

  @override
  ConsumerState<CounselRoomScreen> createState() => _CounselRoomScreenState();
}

class _CounselRoomScreenState extends ConsumerState<CounselRoomScreen> {
  final _detail = TextEditingController();
  final _letter = const CounselLetterService();
  final _path = <CounselSurveyChoice>[];
  bool _submitting = false;
  CounselLetter? _result;

  CounselCharacter get _who => CounselCharacter.of(widget.characterId);

  List<CounselSurveyChoice> get _options {
    if (_path.isEmpty) return CounselSurvey.topics;
    return _path.last.children;
  }

  bool get _awaitingDetail =>
      _path.isNotEmpty && _path.last.isLeaf && _result == null;

  @override
  void dispose() {
    _detail.dispose();
    super.dispose();
  }

  void _pick(CounselSurveyChoice choice) {
    setState(() {
      _path.add(choice);
      _result = null;
    });
  }

  void _backStep() {
    if (_result != null) {
      setState(() => _result = null);
      return;
    }
    if (_path.isEmpty) {
      context.go(AppRoutes.counselDesk);
      return;
    }
    setState(() => _path.removeLast());
  }

  Future<void> _buyForm() async {
    await ref.read(hapticServiceProvider).buttonTap();
    final stars = ref.read(gamificationRepositoryProvider);
    if (stars.redStars < StarEconomy.counselFormOmniCost) {
      if (!mounted) return;
      final filled = await WalletStarGate.ensureEnough(
        context: context,
        ref: ref,
        kind: StarKind.red,
        needed: StarEconomy.counselFormOmniCost,
      );
      if (!filled || !mounted) return;
    }
    final starsReady = ref.read(gamificationRepositoryProvider);
    final ok = await ref
        .read(counselFormInventoryProvider)
        .buyOneWithOmni(starsReady);
    ref.invalidate(gamificationRepositoryProvider);
    ref.invalidate(counselFormInventoryProvider);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? '상담신청서를 한 장 샀어요.' : '구매에 실패했습니다.')),
    );
  }

  Future<void> _submit() async {
    final detail = _detail.text.trim();
    if (detail.length < 8 || _submitting || !_awaitingDetail) return;

    await ref.read(hapticServiceProvider).buttonTap();
    if (!mounted) return;

    final bag = ref.read(counselFormInventoryProvider);
    if (bag.count <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('상담신청서가 없어요. 만능별로 한 장 살 수 있어요.')),
      );
      return;
    }

    final hasKey = await ensureActiveCloudApiKey(context, ref);
    if (!hasKey || !mounted) return;

    final spent = await bag.spendOne();
    ref.invalidate(counselFormInventoryProvider);
    if (!spent || !mounted) return;

    final provider = resolveActiveCloudProvider(ref);
    final creds = cloudCredentialsFor(ref, provider);
    final canServer =
        provider == CloudAIProvider.grok && isServerGrokAvailable();
    if (creds == null && !canServer) {
      await bag.refundOne();
      ref.invalidate(counselFormInventoryProvider);
      return;
    }

    setState(() => _submitting = true);
    try {
      final letter = await _letter.writeLetter(
        provider: provider,
        apiKey: creds?.apiKey ?? '',
        req: CounselLetterRequest(
          characterId: widget.characterId,
          path: List.of(_path),
          detail: detail,
        ),
      );
      if (!mounted) return;
      setState(() {
        _result = letter;
        _submitting = false;
      });
    } catch (e) {
      await bag.refundOne();
      ref.invalidate(counselFormInventoryProvider);
      if (!mounted) return;
      setState(() => _submitting = false);
      await showCloudAiErrorDialog(
        context,
        e,
        provider: provider,
        actionLabel: '상담 편지',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const wood = Color(0xFF3A2A16);
    final forms = ref.watch(counselFormInventoryProvider).count;
    return AppPortraitLock(
      child: Scaffold(
        backgroundColor: const Color(0xFF2A2118),
        appBar: AppBar(
          backgroundColor: wood,
          foregroundColor: const Color(0xFFF6EED4),
          elevation: 0,
          title: Text(
            _who.displayName,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _backStep,
          ),
        ),
        body: Column(
          children: [
            _Header(who: _who, forms: forms, onBuy: _buyForm),
            Expanded(
              child: _result != null
                  ? _LetterView(who: _who, letter: _result!)
                  : _awaitingDetail
                      ? _DetailStep(
                          path: _path,
                          controller: _detail,
                          submitting: _submitting,
                          onSubmit: _submit,
                        )
                      : _ChoiceStep(
                          prompt: _path.isEmpty
                              ? '어떤 이야기인가요?'
                              : '조금 더 골라 볼까요?',
                          options: _options,
                          crumbs: _path.map((c) => c.label).join(' · '),
                          onPick: _pick,
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.who,
    required this.forms,
    required this.onBuy,
  });

  final CounselCharacter who;
  final int forms;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xCC4A3420),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFD4A574), width: 1.4),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  who.spriteAsset,
                  width: 64,
                  height: 80,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      who.displayName,
                      style: const TextStyle(
                        color: Color(0xFFF6EED4),
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                    if (who.roleLine != null)
                      Text(
                        who.roleLine!,
                        style: TextStyle(
                          color: who.accent,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    const SizedBox(height: 4),
                    Text(
                      '상담신청서 $forms장',
                      style: const TextStyle(
                        color: Color(0xFFE8D5B0),
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: onBuy,
                icon: const RainbowStarIcon(size: 16),
                label: const Text(
                  '구매',
                  style: TextStyle(
                    color: Color(0xFFFFE082),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChoiceStep extends StatelessWidget {
  const _ChoiceStep({
    required this.prompt,
    required this.options,
    required this.crumbs,
    required this.onPick,
  });

  final String prompt;
  final List<CounselSurveyChoice> options;
  final String crumbs;
  final ValueChanged<CounselSurveyChoice> onPick;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        if (crumbs.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              crumbs,
              style: const TextStyle(
                color: Color(0xFFD4A574),
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
        Text(
          prompt,
          style: const TextStyle(
            color: Color(0xFFF6EED4),
            fontWeight: FontWeight.w900,
            fontSize: 17,
          ),
        ),
        const SizedBox(height: 12),
        for (final opt in options) ...[
          _OptionTile(label: opt.label, onTap: () => onPick(opt)),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xCC3A2A16),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFFF6EED4),
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right, color: Color(0xFFFFE082)),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailStep extends StatelessWidget {
  const _DetailStep({
    required this.path,
    required this.controller,
    required this.submitting,
    required this.onSubmit,
  });

  final List<CounselSurveyChoice> path;
  final TextEditingController controller;
  final bool submitting;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        Text(
          path.map((c) => c.label).join(' · '),
          style: const TextStyle(
            color: Color(0xFFD4A574),
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          '구체적으로 적어 주세요.',
          style: TextStyle(
            color: Color(0xFFF6EED4),
            fontWeight: FontWeight.w900,
            fontSize: 17,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          '제출하면 상담신청서 한 장을 쓰고, 200~500자의 편지를 받아요.',
          style: TextStyle(
            color: Color(0xFFE8D5B0),
            fontWeight: FontWeight.w600,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: controller,
          enabled: !submitting,
          minLines: 5,
          maxLines: 10,
          maxLength: 400,
          style: const TextStyle(
            color: Color(0xFFF6EED4),
            fontWeight: FontWeight.w600,
            height: 1.4,
          ),
          decoration: InputDecoration(
            hintText: '언제, 어떤 일이 있었는지 짧게라도 적어 주세요.',
            hintStyle: TextStyle(
              color: const Color(0xFFF6EED4).withValues(alpha: 0.4),
            ),
            filled: true,
            fillColor: const Color(0xFF3A2A16),
            counterStyle: const TextStyle(color: Color(0xFFD4A574)),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFD4A574)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFD4A574)),
            ),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: submitting ? null : onSubmit,
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFFBBF24),
            foregroundColor: const Color(0xFF3A2A16),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          child: submitting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text(
                  '상담신청서 제출',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                ),
        ),
      ],
    );
  }
}

class _LetterView extends StatelessWidget {
  const _LetterView({required this.who, required this.letter});

  final CounselCharacter who;
  final CounselLetter letter;

  @override
  Widget build(BuildContext context) {
    final n = CounselLetterBounds.count(letter.body);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        Text(
          letter.pathLine,
          style: const TextStyle(
            color: Color(0xFFD4A574),
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${who.displayName}의 편지',
          style: const TextStyle(
            color: Color(0xFFF6EED4),
            fontWeight: FontWeight.w900,
            fontSize: 18,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$n자',
          style: const TextStyle(
            color: Color(0xFFE8D5B0),
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 12),
        DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFFF6EED4),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFD4A574)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
            child: Text(
              letter.body,
              style: const TextStyle(
                color: Color(0xFF3A2A16),
                fontWeight: FontWeight.w700,
                height: 1.55,
                fontSize: 15,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: () => context.go(AppRoutes.counselDesk),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFFFFE082),
            side: const BorderSide(color: Color(0xFFD4A574)),
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
          child: const Text(
            '상담실로',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}
