/// 호롱이의 「히라가나 vs 가타카나, 같은 발음인데 왜 두 문자일까?」 안내 다이얼로그 및 요약 문구.
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/second_language/presentation/widgets/second_language_chrome.dart';

/// 가나 첫 단원(hira_a · kata_a) Step 1에서 호롱이가 들려주는 핵심 요약.
const String kanaTwoScriptsShortNote =
    '호롱이 한마디 · 같은 발음인데 왜 히라가나·가타카나가 둘 다 있을까요? '
    '둘 다 한자에서 나왔지만, 히라가나는 한자 전체를 둥글게 흘려 써서(초서) 일본 고유어·문법·조사·어미를 맡고, '
    '가타카나는 한자 일부만 떼어 각지게 만들어 불경·한문 옆에 음을 달던 데서 출발해 지금은 외래어(커피·컴퓨터)·의성어·강조를 맡아요. '
    '일본어는 띄어쓰기를 거의 안 써서, 두 문자를 섞어 쓰면 단어 경계와 외래어가 한눈에 쏙 들어온답니다!';

/// 허브와 가나 학습 화면에서 열어 보는 「히라가나 vs 가타카나」 상세 설명 다이얼로그.
Future<void> showKanaTwoScriptsGuideDialog(BuildContext context) {
  final lightTheme = SecondLanguageChrome.lightTheme(Theme.of(context));
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => Theme(
      data: lightTheme,
      child: AlertDialog(
        backgroundColor: SecondLanguageChrome.paperCard,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: SecondLanguageChrome.line),
        ),
        title: Row(
          children: const [
            Icon(Icons.auto_stories_rounded, color: SecondLanguageChrome.seal),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                '히라가나 vs 가타카나, 왜 두 문자일까?',
                style: TextStyle(
                  color: SecondLanguageChrome.ink,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 460,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: const [
                _HorongIntroBubble(),
                SizedBox(height: 12),
                _GuidePointCard(
                  badge: '① 역사적 유래',
                  title: '한자 전체를 둥글게 vs 한자 일부만 각지게',
                  body: '둘 다 한자에서 출발했어요. 히라가나는 한자 전체를 부드럽고 둥글게 흘려 써서(초서) 만들었고, '
                      '가타카나는 한자의 한 부분만 떼어 각지고 간결하게 만들어 불경·한문 옆에 발음을 적어 두던 데서 시작했어요.',
                ),
                SizedBox(height: 10),
                _GuidePointCard(
                  badge: '② 현대 역할 분담',
                  title: '문장의 뼈대(히라가나) vs 외래어·강조(가타카나)',
                  body: '히라가나는 일본 고유어·문법·조사·어미처럼 문장의 뼈대를 맡아요. '
                      '반면 가타카나는 외래어(コーヒー 커피 · コンピューター 컴퓨터 등), 의성어·의태어, 강조하고 싶은 말을 표현할 때 써요.',
                ),
                SizedBox(height: 10),
                _GuidePointCard(
                  badge: '③ 실용적 이유',
                  title: '띄어쓰기 없는 일본어에서 단어 경계를 한눈에!',
                  body: '일본어는 띄어쓰기를 거의 쓰지 않아요. 그래서 히라가나·가타카나·한자를 섞어 쓰면 '
                      '눈으로 단어의 경계와 외래어 여부를 훨씬 빠르게 구분할 수 있답니다.\n'
                      '예) わたしはコーヒーをのみます (나는 커피를 마셔요) → 가타카나 「コーヒー」가 바로 눈에 띄어요!',
                ),
              ],
            ),
          ),
        ),
        actions: [
          FilledButton(
            style: SecondLanguageChrome.filledButtonStyle(),
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('아하, 이해했어요!'),
          ),
        ],
      ),
    ),
  );
}

class _HorongIntroBubble extends StatelessWidget {
  const _HorongIntroBubble();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: SecondLanguageChrome.teacherBubble,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: SecondLanguageChrome.line),
      ),
      child: const Text(
        '호롱이: "똑같은 소리인데 왜 글자를 두 번이나 배워야 하지?" 궁금했지! '
        '이유를 딱 세 가지만 알면 일본어 문장이 훨씬 쉬워져요.',
        style: TextStyle(
          color: SecondLanguageChrome.teacherInk,
          fontSize: 13.5,
          height: 1.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _GuidePointCard extends StatelessWidget {
  const _GuidePointCard({
    required this.badge,
    required this.title,
    required this.body,
  });

  final String badge;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: SecondLanguageChrome.paper,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SecondLanguageChrome.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: SecondLanguageChrome.seal,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              badge,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: const TextStyle(
              color: SecondLanguageChrome.ink,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            body,
            style: const TextStyle(
              color: SecondLanguageChrome.inkSoft,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
