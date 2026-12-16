import 'package:flutter/material.dart';

/// 앱을 처음 열었을 때 진단평가를 바로 볼지, 먼저 둘러볼지 고른다.
enum EntranceStartChoice { takeExam, browse }

/// 첫 시작 선택 창을 띄운다. 바깥을 눌러 닫히지 않으므로 반드시 한쪽을 고른다.
Future<EntranceStartChoice?> showEntranceStartChoiceDialog(
  BuildContext context,
) {
  return showDialog<EntranceStartChoice>(
    context: context,
    barrierDismissible: false,
    builder: (context) => const EntranceStartChoiceDialog(),
  );
}

/// 진단평가 시작과 둘러보기를 고르는 선택 화면.
class EntranceStartChoiceDialog extends StatelessWidget {
  const EntranceStartChoiceDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      key: const ValueKey('entrance-start-choice-dialog'),
      backgroundColor: const Color(0xFFFFF9EC),
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: Color(0xFFD4BE91), width: 1.5),
        borderRadius: BorderRadius.circular(22),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                '어떻게 시작할까요?',
                style: TextStyle(
                  color: Color(0xFF2F2A21),
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                '진단평가로 지금 실력을 확인하거나, 먼저 학교를 둘러볼 수 있어요. '
                '둘러보기를 골라도 나중에 로비의 호롱이나 성적표에서 다시 볼 수 있어요.',
                style: TextStyle(color: Color(0xFF665D4D), height: 1.4),
              ),
              const SizedBox(height: 18),
              _EntranceStartChoiceCard(
                key: const ValueKey('entrance-start-choice-take-exam'),
                icon: Icons.fact_check_outlined,
                title: '진단평가 보고 시작하기',
                subtitle: '학년을 확인하고 과목 진단을 바로 시작해요',
                accent: const Color(0xFF176C78),
                background: const Color(0xFFE4F4F2),
                onTap: () => Navigator.of(
                  context,
                ).pop(EntranceStartChoice.takeExam),
              ),
              const SizedBox(height: 12),
              _EntranceStartChoiceCard(
                key: const ValueKey('entrance-start-choice-browse'),
                icon: Icons.explore_outlined,
                title: '먼저 둘러보기',
                subtitle: '로비에서 교실과 학습을 살펴본 뒤, 언제든 진단을 볼 수 있어요',
                accent: const Color(0xFF9A531D),
                background: const Color(0xFFFFECD6),
                onTap: () =>
                    Navigator.of(context).pop(EntranceStartChoice.browse),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EntranceStartChoiceCard extends StatelessWidget {
  const _EntranceStartChoiceCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.background,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color accent;
  final Color background;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: accent.withValues(alpha: 0.45)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          child: Row(
            children: [
              Icon(icon, color: accent, size: 30),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: accent,
                        fontWeight: FontWeight.w900,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Color(0xFF403A31),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: accent),
            ],
          ),
        ),
      ),
    );
  }
}
