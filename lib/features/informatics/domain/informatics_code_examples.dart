/// Runnable Python examples shown inside the Info concept lessons.
///
/// Multi-line code with indentation cannot be written in the shared dialogue
/// TXT, so each example is anchored to an authored Step title (like the labs)
/// and shown on its own page after that Step. The learner predicts the output
/// first; the run result stays hidden until they ask for it.
/// All outputs were checked by running the code with Python 3 (2026-12-18).
library;

class InformaticsCodeExample {
  const InformaticsCodeExample({
    required this.unitId,
    required this.afterStep,
    required this.title,
    required this.code,
    required this.output,
    this.question = '',
    required this.note,
  });

  /// e.g. INF-15
  final String unitId;

  /// Authored Step title (without "Step N") the page follows.
  final String afterStep;
  final String title;
  final String code;
  final String output;

  /// Optional question asked before the result is revealed.
  final String question;

  /// Shown together with the result.
  final String note;

  String get id => '$unitId-$afterStep';
}

List<InformaticsCodeExample> informaticsCodeExamplesFor(String unitId) => [
  for (final e in informaticsCodeExamples)
    if (e.unitId == unitId) e,
];

const informaticsCodeExamples = <InformaticsCodeExample>[
  InformaticsCodeExample(
    unitId: 'INF-15',
    afterStep: '문자열',
    title: '숫자와 문자열',
    code: r"""score = 8
code = '8'
print(score + 2)
print(code + '2')""",
    output: '10\n82',
    question: '같은 8이라도 따옴표를 붙이면 왜 결과가 달라질까요?',
    note: 'score는 정수라서 8 + 2를 계산해 10이 나와요. code는 문자열이라서 + 가 두 글자를 이어 붙여 82가 돼요.',
  ),
  InformaticsCodeExample(
    unitId: 'INF-16',
    afterStep: '표준 입력',
    title: '입력한 17을 문자열로 재현',
    code: r"""entry = '17'
n = int(entry)
print(n // 5, n % 5)""",
    output: '3 2',
    note: 'input()이 돌려주는 값은 문자열 \'17\'과 같아요. int로 바꾼 뒤에야 몫 3과 나머지 2를 계산해요. 실습에서는 첫 줄을 entry = input()으로 바꾸고 17을 입력해 봐요.',
  ),
  InformaticsCodeExample(
    unitId: 'INF-17',
    afterStep: '추가 모드',
    title: '원본 파일을 건드리지 않는 추가 모드 실습',
    code: r"""from tempfile import TemporaryDirectory
from pathlib import Path
with TemporaryDirectory() as folder:
    path = Path(folder) / 'log.txt'
    with open(path, 'w', encoding='utf-8') as f:
        f.write('가을')
    with open(path, 'a', encoding='utf-8') as f:
        f.write('겨울')
    with open(path, 'r', encoding='utf-8') as f:
        print(f.read())""",
    output: '가을겨울',
    note: '앞의 임시 폴더 준비 부분은 선생님이 실습용으로 제공하는 코드예요. 두 번째 모드를 w로 바꾸면 처음 내용이 지워져 겨울만 남아요.',
  ),
  InformaticsCodeExample(
    unitId: 'INF-18',
    afterStep: '원소 추가',
    title: '원본과 반환값',
    code: r"""a = [1, 2]
result = a.append(3)
print(a)
print(result)""",
    output: '[1, 2, 3]\nNone',
    note: '변한 대상은 a이고, append가 돌려준 값은 None이에요. 두 가지를 따로 표시해 봐요.',
  ),
  InformaticsCodeExample(
    unitId: 'INF-19',
    afterStep: '경계 조건',
    title: '경계값과 분기 순서',
    code: r"""for score in [59, 60, 61]:
    if score >= 60:
        print(score, '합격')
    else:
        print(score, '불합격')""",
    output: '59 불합격\n60 합격\n61 합격',
    note: '경계값 60은 >= 60을 만족해 합격이에요. 반복문을 배우기 전이라면 score에 59, 60, 61을 한 번에 하나씩 직접 대입해 봐도 돼요.',
  ),
  InformaticsCodeExample(
    unitId: 'INF-20',
    afterStep: 'break와 continue',
    title: '합산 전 중단',
    code: r"""a = [2, 5, 3, 4]
total = 0
for value in a:
    if value == 3:
        break
    total += value
    print(value, total)""",
    output: '2 2\n5 7',
    note: '3을 만나면 더하기 전에 반복이 끝나요. break를 continue로 바꾸면 3만 건너뛰고 4도 더해 마지막 합은 11이에요.',
  ),
  InformaticsCodeExample(
    unitId: 'INF-21',
    afterStep: '반환값',
    title: '출력과 반환',
    code: r"""def show(x):
    print(x * 2)

result = show(3)
print(result)""",
    output: '6\nNone',
    note: '첫 줄의 6은 함수 안의 print가 출력한 거예요. show에는 return이 없으므로 두 번째 줄의 반환값은 None이에요.',
  ),
  InformaticsCodeExample(
    unitId: 'INF-21',
    afterStep: '함수 조합',
    title: '함수의 입력과 반환',
    code: r"""def double(x):
    return x * 2

a = double(3)
b = double(a)
print(a, b)""",
    output: '6 12',
    note: '첫 호출의 x는 3, 두 번째 호출의 x는 6이에요. 두 줄을 double(double(3))로 연결해도 최종값은 12예요.',
  ),
  InformaticsCodeExample(
    unitId: 'INF-22',
    afterStep: '인스턴스 독립성',
    title: '서로 다른 객체',
    code: r"""class Player:
    def __init__(self, hp):
        self.hp = hp
    def hit(self, damage):
        self.hp = max(0, self.hp - damage)

a = Player(3)
b = Player(8)
a.hit(5)
print(a.hp, b.hp)""",
    output: '0 8',
    note: 'a.hit(5)에서 self는 a예요. max(0, -2)로 a의 체력은 0이 되고, b는 호출하지 않았으므로 8이 남아요.',
  ),
  InformaticsCodeExample(
    unitId: 'INF-23',
    afterStep: '테스트 사례',
    title: '통과와 실패를 비교하는 테스트',
    code: r"""def passed(score):
    return score > 60

for score, expected in [(59, False), (60, True), (61, True)]:
    print(score, passed(score) == expected)""",
    output: '59 True\n60 False\n61 True',
    question: '일부러 잘못 쓴 곳을 찾아 고쳐 볼까요?',
    note: '두 번째 열은 합격 여부가 아니라 예상과 실제가 일치하는지를 나타내요. 60에서 False가 나오므로 > 를 >= 로 고쳐야 해요.',
  ),
];
