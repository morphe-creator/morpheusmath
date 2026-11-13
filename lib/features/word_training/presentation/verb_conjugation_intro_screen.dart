import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/features/word_training/domain/verb_conjugation_models.dart';
import 'package:morpheusmath/features/word_training/presentation/word_library_theme.dart';

/// 3단변화 학습 전 인트로 — 왜 필요한지·패턴 개요를 쉽게 설명
class VerbConjugationIntroScreen extends StatelessWidget {
  const VerbConjugationIntroScreen({super.key});

  void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.wordTraining);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pad = responsivePadding(context);

    return WordLibraryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: const Text('3단변화가 왜 필요할까?'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => _back(context),
          ),
        ),
        body: SafeArea(
          child: ListView(
            padding: pad,
            children: [
              _HeroCard(),
              SizedBox(height: scaledSpacing(context, 14)),
              _SectionCard(
                title: '1. 영어 동사는 “때”를 형태로 표시해요',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '한국어는 어미로 시간을 나타냅니다. (가다 → 갔다 → 갔었다)\n'
                      '영어는 동사 형태를 바꿔 같은 일을 합니다.',
                      style: TextStyle(
                        color: Colors.white70,
                        height: 1.45,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _SimpleTable(
                      headers: const ['말하려는 때', '쓰는 형태', '예'],
                      rows: const [
                        ['지금·습관', '원형 (1형)', 'I go to school.'],
                        ['지난 일', '과거형 (2형)', 'I went home.'],
                        ['완료·수동', '과거분사 (3형)', 'I have gone. / It was done.'],
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '그래서 “원형 · 과거 · 과거분사” 세 가지를 묶어 외우는 것이 '
                      '바로 3단변화예요.',
                      style: TextStyle(
                        color: Colors.amber.shade100,
                        height: 1.4,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: scaledSpacing(context, 12)),
              _SectionCard(
                title: '2. 규칙 동사 vs 불규칙 동사',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '많은 동사는 과거·분사에 -ed만 붙이면 됩니다. (walk → walked → walked)\n'
                      '하지만 go, buy, come처럼 -ed 규칙이 안 통하는 동사가 많아요. '
                      '이런 동사는 형태를 통째로 익혀야 문장이 자연스럽고, '
                      '듣기·쓰기에서 실수가 줄어듭니다.',
                      style: TextStyle(
                        color: Colors.white70,
                        height: 1.45,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _Bullet(
                      '과거형: 어제·지난 일을 말할 때 (Yesterday I …)',
                    ),
                    _Bullet(
                      '과거분사: have/has/had 뒤(완료), be 동사 뒤(수동)',
                    ),
                    _Bullet(
                      '원형: 현재, 조동사 뒤 (can go, will buy)',
                    ),
                  ],
                ),
              ),
              SizedBox(height: scaledSpacing(context, 12)),
              _SectionCard(
                title: '3. 다섯 가지 구조로 묶어 외우면 쉬워요',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '불규칙 동사를 하나씩만 외우면 금방 헷갈립니다. '
                      '같은 “모양 규칙”끼리 모으면 패턴이 보입니다.',
                      style: TextStyle(
                        color: Colors.white70,
                        height: 1.45,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (final p in VerbConjugationPattern.values) ...[
                      _PatternTile(pattern: p),
                      const SizedBox(height: 8),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      '※ 단어장 이름 AAA1 → AAA3 처럼 숫자가 커질수록 '
                      '고등 어휘에 가깝습니다. ABA·AAC는 개수는 적지만 '
                      '초·중에서 자주 나오는 특수형입니다.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.55),
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: scaledSpacing(context, 12)),
              _SectionCard(
                title: '4. 이렇게 공부해 보세요',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Step(
                      n: '①',
                      text: '플래시로 원형 → 과거 → 분사를 소리 내어 듣고 보기',
                    ),
                    _Step(
                      n: '②',
                      text: '뜻을 맞추고, 다시 영어 형태를 맞추며 양방향으로 익히기',
                    ),
                    _Step(
                      n: '③',
                      text: '예문을 터치해 읽어 보고, 문장 속 쓰임 확인하기',
                    ),
                    _Step(
                      n: '④',
                      text: '테스트(객관식·주관식)로 점검하고, 틀린 것은 오답노트에서 복습',
                    ),
                  ],
                ),
              ),
              SizedBox(height: scaledSpacing(context, 18)),
              StarBurstButton(
                onPressed: () => _back(context),
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    '단어장 고르러 가기',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              SizedBox(height: scaledSpacing(context, 24)),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          colors: [
            const Color(0xFF8B5CF6).withValues(alpha: 0.35),
            WordLibraryPalette.moon.withValues(alpha: 0.22),
          ],
        ),
        border: Border.all(color: WordLibraryPalette.violet.withValues(alpha: 0.5)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '한 줄 요약',
            style: TextStyle(
              color: Color(0xFFE9D5FF),
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
          SizedBox(height: 8),
          Text(
            '영어는 동사 모양을 바꿔 “언제 일어난 일인지”와 '
            '“끝났는지·당했는지”를 표현합니다.\n'
            '3단변화는 그 세 모양을 한 세트로 익히는 훈련입니다.',
            style: TextStyle(
              color: Colors.white,
              height: 1.45,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('•  ', style: TextStyle(color: WordLibraryPalette.moon)),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white70,
                height: 1.35,
                fontSize: 13.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.n, required this.text});
  final String n;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            n,
            style: const TextStyle(
              color: WordLibraryPalette.gold,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white70,
                height: 1.35,
                fontSize: 13.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PatternTile extends StatelessWidget {
  const _PatternTile({required this.pattern});
  final VerbConjugationPattern pattern;

  String get _example => switch (pattern) {
        VerbConjugationPattern.aaa => 'cut – cut – cut',
        VerbConjugationPattern.abb => 'buy – bought – bought',
        VerbConjugationPattern.abc => 'go – went – gone',
        VerbConjugationPattern.aba => 'come – came – come',
        VerbConjugationPattern.aac => 'beat – beat – beaten',
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                pattern.labelKo,
                style: const TextStyle(
                  color: Color(0xFFC4B5FD),
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  pattern.subtitleKo,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.65),
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            _example,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 13,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _SimpleTable extends StatelessWidget {
  const _SimpleTable({required this.headers, required this.rows});

  final List<String> headers;
  final List<List<String>> rows;

  @override
  Widget build(BuildContext context) {
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(1.1),
        1: FlexColumnWidth(1.3),
        2: FlexColumnWidth(1.6),
      },
      border: TableBorder.all(color: Colors.white24, width: 0.5),
      children: [
        TableRow(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
          ),
          children: [
            for (final h in headers)
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  h,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        ),
        for (final row in rows)
          TableRow(
            children: [
              for (final cell in row)
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    cell,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      height: 1.3,
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
