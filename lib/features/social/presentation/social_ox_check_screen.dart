import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:morpheusmath/features/social/domain/social_ox_bank.dart';
import 'package:morpheusmath/templates/response/assessment_screen.dart';
import 'package:morpheusmath/templates/response/paper_tokens.dart';

/// Keeps the integrated-social bank and quantity picker, then runs the same
/// assessment screen as other social courses.
class SocialOxCheckScreen extends StatefulWidget {
  const SocialOxCheckScreen({
    super.key,
    required this.onBack,
    this.bank,
    this.unitId = socialOxPilotUnit,
    this.unitTitle,
  });

  final String unitId;
  final String? unitTitle;
  final VoidCallback onBack;
  final SocialOxBank? bank;

  @override
  State<SocialOxCheckScreen> createState() => _SocialOxCheckScreenState();
}

class _SocialOxCheckScreenState extends State<SocialOxCheckScreen> {
  late final Future<SocialOxBank> _bank = _load();

  Future<SocialOxBank> _load() async {
    final provided = widget.bank;
    if (provided != null) return provided;
    final path = socialOxAssetsByUnit[widget.unitId];
    if (path == null) throw const FormatException('미등록 단원');
    final bank = SocialOxBank.parse(await rootBundle.loadString(path));
    if (bank.unit != widget.unitId) throw const FormatException('단원 바뀜');
    return bank;
  }

  void _start(SocialOxBank bank, int count) {
    final items = [
      for (final q in bank.sample(count))
        AssessmentItem(
          id: '${bank.unit}-OX-${q.id}',
          prompt: q.sentence,
          clauses: q.clauses,
          falseClause: q.falseClauseIndex,
          phraseChoices: q.clauses,
          falsePhrase: q.falseClauseIndex,
          explanation: q.explanation,
          correction: q.isTrue ? null : q.correctedSentence,
        ),
    ];
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => AssessmentScreen(
          unit: widget.unitTitle ?? bank.unit,
          heading: '개념 확인 OX',
          subjectBadge: '사회',
          subjectAccent: PaperTokens.socialAccent,
          wrongNoteSubject: 'social_integrated_reviewed_${bank.unit[3]}',
          mode: AssessmentMode.ox,
          items: items,
          exitLabel: '문항 수 다시 고르기',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Theme(
    data: PaperTheme.of(context, accent: PaperTokens.socialAccent),
    child: Scaffold(
      backgroundColor: PaperTokens.bg,
      appBar: AppBar(
        backgroundColor: PaperTokens.bg,
        foregroundColor: PaperTokens.ink,
        titleTextStyle: const TextStyle(
          color: PaperTokens.ink,
          fontSize: 19,
          fontWeight: FontWeight.w800,
        ),
        leading: BackButton(onPressed: widget.onBack),
        title: const Text('개념 확인 OX'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 740),
            child: FutureBuilder<SocialOxBank>(
              future: _bank,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('문항을 열지 못했어요.'));
                }
                final bank = snapshot.data;
                if (bank == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    const Text(
                      '몇 문항 풀어볼까요?',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final size in socialOxSessionSizes)
                          OutlinedButton(
                            key: ValueKey('social-ox-size-$size'),
                            onPressed: bank.supports(size)
                                ? () => _start(bank, size)
                                : null,
                            child: Text('$size문항'),
                          ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    ),
  );
}
