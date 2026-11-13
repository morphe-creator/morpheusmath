import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/counsel/domain/counsel_character.dart';
import 'package:morpheusmath/features/counsel/domain/study_psych_test.dart';
import 'package:morpheusmath/features/main/presentation/widgets/hub_tap_object.dart';

class StudyPsychTestScreen extends ConsumerStatefulWidget {
  const StudyPsychTestScreen({super.key});

  @override
  ConsumerState<StudyPsychTestScreen> createState() =>
      _StudyPsychTestScreenState();
}

class _StudyPsychTestScreenState extends ConsumerState<StudyPsychTestScreen> {
  int _index = 0;
  final _answers = <int>[];
  StudyPsychResult? _result;

  Future<void> _pick(int choice) async {
    setState(() {
      if (_answers.length > _index) {
        _answers[_index] = choice;
      } else {
        _answers.add(choice);
      }
    });
    if (_index < StudyPsychTest.questions.length - 1) {
      setState(() => _index += 1);
      return;
    }
    final result = StudyPsychTest.score(_answers);
    await ref.read(sharedPreferencesProvider).setString(
          StorageKeys.counselPsychResult,
          result.winner.wireId,
        );
    if (!mounted) return;
    setState(() => _result = result);
  }

  @override
  Widget build(BuildContext context) {
    const wood = Color(0xFF3A2A16);
    final result = _result;
    return Scaffold(
      backgroundColor: const Color(0xFF2A2118),
      appBar: AppBar(
        backgroundColor: wood,
        foregroundColor: const Color(0xFFF6EED4),
        title: Text(
          result == null ? '학습 유형 테스트' : '테스트 결과',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.go(AppRoutes.counselLounge),
        ),
      ),
      body: result == null ? _QuestionBody(index: _index, onPick: _pick) : _ResultBody(result: result),
    );
  }
}

class _QuestionBody extends StatelessWidget {
  const _QuestionBody({required this.index, required this.onPick});

  final int index;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final q = StudyPsychTest.questions[index];
    final total = StudyPsychTest.questions.length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Text(
          StudyPsychTest.disclaimer,
          style: TextStyle(
            color: const Color(0xFFF6EED4).withValues(alpha: 0.55),
            fontSize: 11,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          '${index + 1} / $total',
          style: const TextStyle(
            color: Color(0xFFFBBF24),
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: (index + 1) / total,
          backgroundColor: const Color(0xFF4A3420),
          color: const Color(0xFFFBBF24),
          minHeight: 6,
          borderRadius: BorderRadius.circular(8),
        ),
        const SizedBox(height: 18),
        Text(
          q.prompt,
          style: const TextStyle(
            color: Color(0xFFF6EED4),
            fontWeight: FontWeight.w900,
            fontSize: 20,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < q.choices.length; i++) ...[
          _ChoiceTile(
            indexLabel: '${i + 1}',
            label: q.choices[i].label,
            onTap: () => onPick(i),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.indexLabel,
    required this.label,
    required this.onTap,
  });

  final String indexLabel;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return HubTapObject(
      haptic: HubHapticKind.selection,
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xCC4A3420),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFD4A574)),
        ),
        child: Row(
          children: [
            Text(
              indexLabel,
              style: const TextStyle(
                color: Color(0xFFFBBF24),
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  color: Color(0xFFF6EED4),
                  fontWeight: FontWeight.w700,
                  fontSize: 14.5,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultBody extends StatelessWidget {
  const _ResultBody({required this.result});

  final StudyPsychResult result;

  @override
  Widget build(BuildContext context) {
    final who = result.character;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              who.spriteAsset,
              width: 220,
              height: 280,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          who.displayName,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFFF6EED4),
            fontWeight: FontWeight.w900,
            fontSize: 24,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          who.roleLine ?? '',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: who.accent,
            fontWeight: FontWeight.w800,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          StudyPsychTest.readingFor(who.id),
          style: const TextStyle(
            color: Color(0xFFE8D5B0),
            height: 1.5,
            fontWeight: FontWeight.w600,
            fontSize: 14.5,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final s in CounselCharacter.supporters)
              Chip(
                backgroundColor: s.id == who.id
                    ? who.accent
                    : const Color(0xFF4A3420),
                label: Text(
                  '${s.displayName} ${result.scores[s.id] ?? 0}',
                  style: TextStyle(
                    color: s.id == who.id
                        ? const Color(0xFF2A2118)
                        : const Color(0xFFF6EED4),
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 18),
        FilledButton(
          onPressed: () => context.go(AppRoutes.counselOf(who.id)),
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFFBBF24),
            foregroundColor: const Color(0xFF3A2A16),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          child: Text(
            '${who.displayName} 상담실 열기',
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
          ),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => context.go(AppRoutes.counselLounge),
          child: const Text(
            '다른 서포터 보기',
            style: TextStyle(color: Color(0xFFD4A574), fontWeight: FontWeight.w800),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          StudyPsychTest.disclaimer,
          style: TextStyle(
            color: const Color(0xFFF6EED4).withValues(alpha: 0.5),
            fontSize: 11,
            height: 1.35,
          ),
        ),
      ],
    );
  }
}
