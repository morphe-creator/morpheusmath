/// 「유형별 풀이 학습」 txt → [ElemTwoPass] 로더(순수 Dart, 변환 스크립트에서도 쓴다 · 2026-12-11).
///
/// 한 파일에 유형 여러 개를 쓴다. `#` 로 시작하는 줄(`##` 제외)은 주석이다.
///
/// ```
/// @unit h1-polynomial
/// 진입: 풀이를 같이 해 보고 갈까요, 바로 풀까요?        (파일 공통 · 선택)
///
/// ## 유형 ADD-1 괄호 앞 마이너스가 있는 뺄셈          (## 유형 <ID> <이름>)
/// @tree 고1-다항식-01
/// 무엇을 묻나: …          중요한 값: …          첫 걸음: …
/// 예제: 예제 문제(채점 문항과 다른 수)   예제정리: 예제 풀이 요약
/// 걸음 1: 호롱이 작은 질문
/// 설명: (선택) 1회차에 호롱이 직접 푸는 말
/// 보기: A | B | C          (2~4개)
/// 정답: B                  (보기 글과 똑같이)
/// 맞으면: …   틀리면: …   칠판: 이 걸음 뒤 칠판에 쌓이는 줄
/// 다른 풀이: 이름 | 어떻게 푸는지      (여러 번 · 선택)
/// 비교: …                  (선택)
/// 안 되는 경우: …           (선택)
/// 넘기기: 이제 같은 유형을 직접 풀어 봐요.
/// ```
library;

import 'package:morpheusmath/features/math_training/elementary/domain/elem_two_pass.dart';

/// 진입 물음 기본 문구.
const String kElemTwoPassEntryPrompt = '풀이를 같이 해 보고 갈까요, 바로 풀까요?';

class ElemTwoPassTxtIssue {
  const ElemTwoPassTxtIssue(this.line, this.message);
  final int line;
  final String message;
  @override
  String toString() => '$line번째 줄: $message';
}

/// 유형 하나.
class ElemTwoPassGuide {
  const ElemTwoPassGuide({required this.id, required this.title, required this.treeId, required this.pass});
  final String id;
  final String title;
  final String treeId;
  final ElemTwoPass pass;
}

class ElemTwoPassTxt {
  const ElemTwoPassTxt({required this.unitId, required this.guides, required this.issues});
  final String unitId;
  final List<ElemTwoPassGuide> guides;
  final List<ElemTwoPassTxtIssue> issues;
  bool get ok => issues.isEmpty;

  ElemTwoPassGuide? byId(String id) {
    for (final g in guides) {
      if (g.id == id) return g;
    }
    return null;
  }

  /// [id] 유형의 안내. 없으면 [StateError].
  ElemTwoPass must(String id) {
    final g = byId(id);
    if (g == null) throw StateError('풀이 학습 유형이 없습니다: $id');
    return g.pass;
  }
}

final RegExp _typeHeading = RegExp(r'^##\s*유형\s+([A-Za-z0-9\-]+)\s*(.*)$');
final RegExp _stepTag = RegExp(r'^걸음\s*(\d+)\s*[:：]\s*(.*)$');
final RegExp _tag = RegExp(r'^([가-힣 ]+?)\s*[:：]\s*(.*)$');

const Set<String> _typeTags = {'무엇을 묻나', '중요한 값', '첫 걸음', '예제', '예제정리', '다른 풀이', '비교', '안 되는 경우', '넘기기', '진입'};
const Set<String> _stepTags = {'설명', '보기', '정답', '맞으면', '틀리면', '칠판'};

class _StepDraft {
  _StepDraft(this.line, this.ask);
  final int line;
  final String ask;
  String? explain, answer, ifRight, ifWrong, board;
  List<String> choices = const [];
}

class _TypeDraft {
  _TypeDraft(this.line, this.id, this.title);
  final int line;
  final String id;
  final String title;
  String treeId = '';
  final f = <String, String>{};
  final alts = <ElemTwoPassAlt>[];
  final steps = <_StepDraft>[];
}

/// [source] 를 읽는다. 오류가 있어도 읽을 수 있는 유형은 [ElemTwoPassTxt.guides] 에 담고, 오류는 줄 번호와 함께 [ElemTwoPassTxt.issues] 에 담는다.
ElemTwoPassTxt parseElemTwoPassTxt(String source) {
  final issues = <ElemTwoPassTxtIssue>[];
  void err(int line, String msg) => issues.add(ElemTwoPassTxtIssue(line, msg));
  final lines = source.replaceAll('\r\n', '\n').split('\n');
  var unitId = '';
  var entry = kElemTwoPassEntryPrompt;
  final drafts = <_TypeDraft>[];
  _TypeDraft? cur;
  _StepDraft? step;

  for (var i = 0; i < lines.length; i++) {
    final no = i + 1;
    final t = lines[i].trim();
    if (t.isEmpty) continue;
    final head = _typeHeading.firstMatch(t);
    if (head != null) {
      cur = _TypeDraft(no, head.group(1)!, head.group(2)!.trim());
      step = null;
      if (drafts.any((d) => d.id == cur!.id)) err(no, '유형 ID ${cur.id} 가 두 번 나와요.');
      drafts.add(cur);
      continue;
    }
    if (t.startsWith('##')) {
      err(no, '「## 유형 ID 이름」 꼴이 아닌 제목이에요.');
      continue;
    }
    if (t.startsWith('#')) continue;
    if (t.startsWith('@unit ')) {
      unitId = t.substring(6).trim();
      continue;
    }
    if (t.startsWith('@tree ')) {
      if (cur == null) {
        err(no, '@tree 는 「## 유형」 아래에 써요.');
      } else {
        cur.treeId = t.substring(6).trim();
      }
      continue;
    }
    if (t.startsWith('@')) continue;
    final sm = _stepTag.firstMatch(t);
    if (sm != null) {
      if (cur == null) {
        err(no, '걸음은 「## 유형」 아래에 써요.');
        continue;
      }
      final n = int.parse(sm.group(1)!);
      if (n != cur.steps.length + 1) err(no, '걸음 번호는 ${cur.steps.length + 1}이어야 해요.');
      step = _StepDraft(no, sm.group(2)!.trim());
      cur.steps.add(step);
      if (step.ask.isEmpty) err(no, '걸음 질문이 비었어요.');
      continue;
    }
    final m = _tag.firstMatch(t);
    final tag = m?.group(1)?.trim();
    final value = (m?.group(2) ?? '').trim();
    if (tag == null) {
      err(no, '알 수 없는 줄이에요.');
      continue;
    }
    if (value.isEmpty && tag != '진입보기') {
      err(no, '「$tag:」 뒤가 비었어요.');
      continue;
    }
    if (tag == '진입보기') continue; // 버튼 글은 화면(같이 풀어 볼까요? · 바로 풀기)이 정한다.
    if (cur == null) {
      if (tag == '진입') {
        entry = value;
      } else {
        err(no, '「$tag:」 는 「## 유형」 아래에 써요.');
      }
      continue;
    }
    final s = step;
    if (_stepTags.contains(tag)) {
      if (s == null) {
        err(no, '「$tag:」 앞에 「걸음 N:」 줄이 없어요.');
        continue;
      }
      switch (tag) {
        case '설명':
          s.explain = value;
        case '보기':
          s.choices = value.split(RegExp(r'\s*\|\s*')).map((x) => x.trim()).where((x) => x.isNotEmpty).toList();
        case '정답':
          s.answer = value;
        case '맞으면':
          s.ifRight = value;
        case '틀리면':
          s.ifWrong = value;
        case '칠판':
          s.board = value;
      }
      continue;
    }
    if (!_typeTags.contains(tag)) {
      err(no, '「$tag:」 는 풀이 학습에서 쓰지 않는 줄이에요.');
      continue;
    }
    if (tag == '다른 풀이') {
      final cut = value.indexOf('|');
      if (cut < 0) {
        err(no, '「다른 풀이: 이름 | 어떻게 푸는지」 꼴로 써요.');
      } else {
        cur.alts.add(ElemTwoPassAlt(name: value.substring(0, cut).trim(), how: value.substring(cut + 1).trim()));
      }
      continue;
    }
    if (cur.f.containsKey(tag)) err(no, '「$tag:」 가 한 유형에 두 번 있어요.');
    cur.f[tag] = value;
  }

  final guides = <ElemTwoPassGuide>[];
  for (final d in drafts) {
    final before = issues.length;
    for (final need in ['무엇을 묻나', '중요한 값', '첫 걸음', '넘기기']) {
      if ((d.f[need] ?? '').isEmpty) err(d.line, '유형 ${d.id}: 「$need:」 줄이 필요해요.');
    }
    if (d.treeId.isEmpty) err(d.line, '유형 ${d.id}: @tree 줄이 필요해요.');
    if (d.steps.isEmpty) err(d.line, '유형 ${d.id}: 「걸음 1:」 이 하나 이상 필요해요.');
    if ((d.f['예제'] == null) != (d.f['예제정리'] == null)) err(d.line, '유형 ${d.id}: 「예제:」 와 「예제정리:」 는 같이 써요.');
    final steps = <ElemTwoPassStep>[];
    for (final s in d.steps) {
      if (s.choices.length < 2 || s.choices.length > 4) err(s.line, '보기는 2~4개여야 해요.');
      if (s.choices.toSet().length != s.choices.length) err(s.line, '보기에 같은 말이 겹쳐요.');
      final idx = s.answer == null ? -1 : s.choices.indexOf(s.answer!);
      if (s.answer == null) {
        err(s.line, '「정답:」 줄이 필요해요.');
      } else if (idx < 0) {
        err(s.line, '정답 「${s.answer}」 이 보기에 없어요.');
      }
      for (final (name, v) in [('맞으면', s.ifRight), ('틀리면', s.ifWrong), ('칠판', s.board)]) {
        if (v == null) err(s.line, '「$name:」 줄이 필요해요.');
      }
      if (issues.length == before && idx >= 0) {
        steps.add(ElemTwoPassStep(
          ask: s.ask,
          choices: s.choices,
          answer: idx,
          ifRight: s.ifRight!,
          ifWrong: s.ifWrong!,
          board: s.board!,
          explain: s.explain,
        ));
      }
    }
    if (issues.length != before) continue;
    final ex = d.f['예제'];
    guides.add(ElemTwoPassGuide(
      id: d.id,
      title: d.title,
      treeId: d.treeId,
      pass: ElemTwoPass(
        kind: d.title.isEmpty ? d.id : d.title,
        asked: d.f['무엇을 묻나']!,
        data: d.f['중요한 값']!,
        firstMove: d.f['첫 걸음']!,
        steps: steps,
        handoff: d.f['넘기기']!,
        workedExample: ex == null ? null : (id: 'guide.${d.id}', prompt: ex, summary: d.f['예제정리']!),
        entryPrompt: d.f['진입'] ?? entry,
        alternatives: List.unmodifiable(d.alts),
        comparison: d.f['비교'],
        whyNot: d.f['안 되는 경우'],
      ),
    ));
  }
  if (drafts.isEmpty) err(1, '「## 유형 ID 이름」 이 하나도 없어요.');
  return ElemTwoPassTxt(unitId: unitId, guides: guides, issues: issues);
}
