import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_grade_lines.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_prereq_map.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_grade.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_speech.dart';

void main() {
  group('등급 계산(비율 기준)', () {
    ElemGrade g(int c, int t, {double avg = 5, double limit = 10}) =>
        ElemGradePolicy.judge(correct: c, total: t, averageSeconds: avg, limitSeconds: limit);

    test('다 맞히고 시간 안이면 S, 시간을 넘기면 A', () {
      expect(g(10, 10), ElemGrade.s);
      expect(g(10, 10, avg: 10), ElemGrade.s);
      expect(g(10, 10, avg: 10.1), ElemGrade.a);
      expect(g(20, 20, avg: 30), ElemGrade.a);
    });

    test('80~99% B, 60~79% C, 그 아래 D (10·20·30문제)', () {
      expect(g(9, 10), ElemGrade.b);
      expect(g(8, 10), ElemGrade.b);
      expect(g(7, 10), ElemGrade.c);
      expect(g(6, 10), ElemGrade.c);
      expect(g(5, 10), ElemGrade.d);
      expect(g(16, 20), ElemGrade.b);
      expect(g(15, 20), ElemGrade.c);
      expect(g(11, 20), ElemGrade.d);
      expect(g(24, 30), ElemGrade.b);
      expect(g(18, 30), ElemGrade.c);
      expect(g(17, 30), ElemGrade.d);
      expect(g(0, 0), ElemGrade.d);
    });

    test('같은 대단원 D 누적 2번부터 아랫단계를 권한다', () {
      expect(ElemGradePolicy.suggestLower(grade: ElemGrade.d, dCountIncludingThis: 1), isFalse);
      expect(ElemGradePolicy.suggestLower(grade: ElemGrade.d, dCountIncludingThis: 2), isTrue);
      expect(ElemGradePolicy.suggestLower(grade: ElemGrade.d, dCountIncludingThis: 5), isTrue);
      expect(ElemGradePolicy.suggestLower(grade: ElemGrade.c, dCountIncludingThis: 3), isFalse);
    });

    test('등급마다 호롱 대사가 있다', () {
      for (final grade in ElemGrade.values) {
        expect(ElemGradeLines.byGrade[grade], isNotEmpty);
      }
    });
  });

  group('아랫단계 연결 지도', () {
    test('지도에 적힌 단원 id가 모두 실제 단원이다', () {
      for (final e in ElemPrereqMap.lowerUnits.entries) {
        expect(ElemPrereqMap.unitById(e.key), isNotNull, reason: e.key);
        for (final id in e.value) {
          expect(ElemPrereqMap.unitById(id), isNotNull, reason: '${e.key} → $id');
        }
      }
    });

    test('아랫단계는 같은 학년 앞 학기이거나 더 낮은 학년이다', () {
      for (final e in ElemPrereqMap.lowerUnits.entries) {
        final me = ElemPrereqMap.unitById(e.key)!;
        for (final low in ElemPrereqMap.lowerOf(e.key)) {
          final before = low.grade < me.grade || (low.grade == me.grade && low.unit.term <= me.unit.term);
          expect(before, isTrue, reason: '${e.key} → ${low.unit.id}');
        }
      }
    });

    test('연결이 없는 단원은 정해 둔 첫 단원들뿐이다', () {
      final missing = <String>[];
      for (final g in [1, 2, 3, 4, 5, 6, 7, 8]) {
        for (final u in ElemCourses.forGrade(g)?.units ?? const []) {
          if (!ElemPrereqMap.lowerUnits.containsKey(u.id)) missing.add(u.id);
        }
      }
      expect(missing, ['g1-num9', 'g1-shape3d', 'g1-compare', 'g1-pattern', 'g2-sort']);
    });

    test('트리·총괄평가 id에서 대단원을 찾는다', () {
      final unit = ElemCourses.forGrade(3)!.units.first;
      final tree = unit.trees.first;
      expect(ElemPrereqMap.unitOfTree(tree.id)?.unit.id, unit.id);
      expect(ElemPrereqMap.unitOfTree('${tree.id}/final')?.unit.id, unit.id);
      expect(ElemPrereqMap.unitOfTree(unit.applied.id)?.unit.id, unit.id);
    });
  });

  group('읽어주기 글 바꾸기', () {
    const cases = {
      '4 × 6 = □': '4 곱하기 6은 네모',
      '9 − 2 = □': '9 빼기 2는 네모',
      '33 ÷ 6 = ?': '33 나누기 6은 얼마일까요?',
      '3/9 + 1/9': '9분의 3 더하기 9분의 1',
      '2와 2/5 ÷ 7/8 = ?': '2와 5분의 2 나누기 8분의 7은 얼마일까요?',
      '{1 1/2}': '1과 2분의 1',
      '4 L 600 mL = □ mL': '4 리터 600 밀리리터는 네모 밀리리터',
      '강아지의 무게로 알맞은 것은?': '강아지의 무게로 알맞은 것은?',
      '8 kg': '8 킬로그램',
      '1시 55분은 2시 몇 분 전일까요?': '한 시 55분은 두 시 몇 분 전일까요?',
      '□° + 125° = 180°': '네모 도 더하기 125 도는 180 도',
      '(6 + 7) × 8': '괄호 열고 6 더하기 7 괄호 닫고 곱하기 8',
      '□ ÷ 9 = 18 … 2': '네모 나누기 9는 18, 나머지 2',
      '6 : 2 = □ : 6': '6 대 2는 네모 대 6',
      '130의 40% = □': '130의 40 퍼센트는 네모',
      '(−3) + (+6) = ?': '마이너스 3 더하기 플러스 6은 얼마일까요?',
      'x = −3일 때 3x + 4의 값은?': '엑스가 마이너스 3일 때 3엑스 더하기 4의 값은?',
      '4^3의 값은?': '4의 세제곱의 값은?',
      '△ = ○ × 4': '세모는 동그라미 곱하기 4',
      '6/9 = 2/□': '9분의 6은 네모분의 2',
      '5 × 3 = 15이에요. 5 × 4는 얼마일까요?': '5 곱하기 3은 15예요. 5 곱하기 4는 얼마일까요?',
      '꽃 9송이와 12명': '꽃 아홉 송이와 열두 명',
      '달걀이 한 줄에 4개씩 2줄': '달걀이 한 줄에 네 개씩 두 줄',
      '바깥쪽 각(일직선 위)은 몇 도일까요?': '바깥쪽 각은 몇 도일까요?',
      '−4x − 7가 되었어요.': '마이너스 4엑스 빼기 7이 되었어요.',
      '6x − 9 = 4x − 25의 해는?': '6엑스 빼기 9는 4엑스 빼기 25, 이 방정식의 해는?',
      'y = ax의 그래프가 점 (6, −24)를 지나요. a의 값은?': '와이 이퀄 에이엑스의 그래프가 점 6 콤마 마이너스 24를 지나요. 에이의 값은?',
      '이 그래프 위의 점 (−5, □)에서 □는?': '이 그래프 위의 점 마이너스 5 콤마 네모에서 네모는?',
      '부채꼴의 넓이는 몇 π cm²일까? (π를 써서)': '부채꼴의 넓이는 몇 파이 제곱센티미터일까? 파이를 써서',
      '9시에 30°C였어요.': '아홉 시에 30 도였어요.',
      '3은 1과 □로 가를 수 있어요.': '3은 1과 네모로 가를 수 있어요.',
      '29개를 더 받았더니 63개가 되었어요.': '스물아홉 개를 더 받았더니 예순세 개가 되었어요.',
      '66 + 27 = 93을 뺄셈식으로 바르게 나타낸 것은?': '66 더하기 27은 93, 이 식을 뺄셈식으로 바르게 나타낸 것은?',
      'AB = 100cm인 선분': 'AB가 100 센티미터인 선분',
      'l // m이고 ∠a = 146°일 때': '엘 평행 엠이고 각 에이가 146 도일 때',
      '△ABC ≡ △DEF이고 ∠C = 25°일 때 ∠F는 몇 도일까?': '삼각형 ABC와 삼각형 DEF가 합동이고 각 C가 25 도일 때 각 F는 몇 도일까?',
    };
    for (final e in cases.entries) {
      test(e.key, () => expect(elemSpeechText(e.key), e.value));
    }

    test('줄바꿈과 힌트 괄호는 쉼으로 읽는다', () {
      expect(
        elemSpeechText('풍선 16개를 8개씩 담으면?\n(힌트: 똑같이 나누면 나눗셈이에요.)\n알맞은 식은?'),
        '풍선 열여섯 개를 여덟 개씩 담으면? 힌트, 똑같이 나누면 나눗셈이에요. 알맞은 식은?',
      );
    });
  });
}
