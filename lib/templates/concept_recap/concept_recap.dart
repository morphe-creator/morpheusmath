/// 마지막 정리(되묻기 정리) 템플릿 — 모델 · txt 파서. 순수 Dart 라서 변환 스크립트도 그대로 쓴다.
///
/// 개념 대화 원고(txt)의 맨 끝에 `## 마지막 정리` 구역을 두면, 본편 Step 이 끝난 뒤
/// 물음 없는 별도 화면에서 「호롱 짧은 되묻기 → 학생 답(탭) → 핵심 한 줄」을 차례로 보여 주고
/// 마지막에 정리 그림(인포그래픽)을 연다. 교과와 관계없이 같은 문법을 쓴다.
///
/// ```
/// ## 마지막 정리
/// 정리그림: assets/social/eth/ETH-22_F99.webp | 사회 갈등과 소통 윤리 최종정리
/// 호롱: 짧은 질문으로 오늘 내용을 정리해 볼게요.      (선택 · 첫 되묻기 앞에만)
/// 되묻기: 갈등은 무조건 없애야 할 나쁜 것일까요?
/// 보기: O | X                                           (선택 · 없으면 「생각해 봤어요」 탭)
/// 정답: X                                               (보기가 있으면 꼭 · 보기 글과 똑같이)
/// 핵심: 갈등은 문제를 드러내 사회를 바꾸는 계기가 될 수 있어요.
/// ```
///
/// 되묻기는 **점수 · 보상 · 진도에 세지 않는다**([ConceptRecap.countsTowardRewards] = false).
/// 화면([ConceptRecapView])에는 보상 콜백이 없고, 틀려도 재시도 없이 정답과 핵심을 바로 보여 준다.
library;

/// 구역 제목(`## 마지막 정리`).
const String kConceptRecapHeading = '마지막 정리';

final RegExp _recapHeading = RegExp(r'^##\s*마지막\s*정리\s*$');
final RegExp _recapTag = RegExp(r'^([가-힣]+)\s*[:：]\s*(.*)$');

/// 이 구역에서 쓰는 태그.
const Set<String> kConceptRecapTags = {'정리그림', '호롱', '되묻기', '보기', '정답', '핵심'};

/// [line] 이 `## 마지막 정리` 제목 줄인가.
bool isConceptRecapHeading(String line) => _recapHeading.hasMatch(line.trim());

class ConceptRecapItem {
  const ConceptRecapItem({
    required this.question,
    required this.point,
    this.choices = const [],
    this.answer,
  });

  /// 호롱의 짧은 되묻기.
  final String question;

  /// 탭 보기(비어 있으면 「생각해 봤어요」 한 번 탭).
  final List<String> choices;

  /// 보기 중 정답(보기가 없으면 null).
  final String? answer;

  /// 답한 뒤 나오는 핵심 한 줄.
  final String point;

  bool get hasChoices => choices.isNotEmpty;
}

class ConceptRecap {
  const ConceptRecap({
    required this.items,
    required this.imagePath,
    this.imageCaption = '',
    this.intro = const [],
  });

  final List<String> intro;
  final List<ConceptRecapItem> items;

  /// 마지막에 여는 정리 그림(앱 에셋 경로).
  final String imagePath;
  final String imageCaption;

  /// 되묻기는 중간 확인 · 구슬 · 진도 계산에 넣지 않는다.
  static const bool countsTowardRewards = false;
}

class ConceptRecapIssue {
  const ConceptRecapIssue(this.line, this.message);

  /// 원본 줄 번호(1부터).
  final int line;
  final String message;

  @override
  String toString() => '$line번째 줄: $message';
}

class ConceptRecapParse {
  const ConceptRecapParse(this.recap, this.issues);

  /// 오류가 있으면 null.
  final ConceptRecap? recap;
  final List<ConceptRecapIssue> issues;
  bool get ok => issues.isEmpty && recap != null;
}

/// 원고를 본편과 마지막 정리 구역으로 나눈다. 구역이 없으면 recap 은 null.
/// [recapStartLine] 은 제목 다음 줄의 원본 줄 번호(1부터).
({String body, List<String>? recap, int recapStartLine}) splitConceptRecap(String source) {
  final lines = source.replaceAll('\r\n', '\n').split('\n');
  for (var i = 0; i < lines.length; i++) {
    if (isConceptRecapHeading(lines[i])) {
      var end = i;
      while (end > 0 && lines[end - 1].trim().isEmpty) {
        end--;
      }
      return (
        body: lines.sublist(0, end).join('\n'),
        recap: lines.sublist(i + 1),
        recapStartLine: i + 2,
      );
    }
  }
  return (body: source, recap: null, recapStartLine: 0);
}

/// `## 마지막 정리` 아래 줄들([lines])을 읽는다. [firstLineNo] 는 [lines] 첫 줄의 원본 줄 번호.
/// [resolveImage] 로 그림 번호(예: ETH-22-F99)를 경로로 바꿀 수 있다(바꿀 수 없으면 null).
ConceptRecapParse parseConceptRecap(
  List<String> lines, {
  int firstLineNo = 1,
  String? Function(String id)? resolveImage,
}) {
  final issues = <ConceptRecapIssue>[];
  void err(int line, String msg) => issues.add(ConceptRecapIssue(line, msg));

  final intro = <String>[];
  final items = <ConceptRecapItem>[];
  String? image;
  var caption = '';
  var imageLine = 0;

  int qLine = 0;
  String? question;
  List<String> choices = const [];
  String? answer;
  String? point;

  void close() {
    if (qLine == 0) return;
    if (point == null) err(qLine, '되묻기 다음에 「핵심:」 줄이 필요해요.');
    if (choices.isNotEmpty) {
      if (choices.length < 2) err(qLine, '되묻기 보기는 2개 이상이어야 해요.');
      if (choices.toSet().length != choices.length) err(qLine, '되묻기 보기에 같은 말이 겹쳐요.');
      if (answer == null) {
        err(qLine, '보기가 있는 되묻기에는 「정답:」 줄이 필요해요.');
      } else if (!choices.contains(answer)) {
        err(qLine, '정답 「$answer」 이 보기(${choices.join(' | ')})에 없어요.');
      }
    } else if (answer != null) {
      err(qLine, '보기 없이 「정답:」 만 있어요.');
    }
    if (point != null) {
      items.add(ConceptRecapItem(question: question!, point: point!, choices: choices, answer: choices.isEmpty ? null : answer));
    }
    qLine = 0;
    question = null;
    choices = const [];
    answer = null;
    point = null;
  }

  for (var k = 0; k < lines.length; k++) {
    final lineNo = firstLineNo + k;
    final t = lines[k].trim();
    if (t.isEmpty) continue;
    if (t.startsWith('#')) {
      if (t.startsWith('##')) err(lineNo, '「## 마지막 정리」 는 원고의 맨 끝 구역이어야 해요(뒤에 다른 「##」 제목이 있어요).');
      continue;
    }
    final m = _recapTag.firstMatch(t);
    final tag = m?.group(1);
    final value = (m?.group(2) ?? '').trim();
    if (tag == null || !kConceptRecapTags.contains(tag)) {
      err(lineNo, '마지막 정리에서 쓸 수 없는 줄이에요. 정리그림 · 호롱 · 되묻기 · 보기 · 정답 · 핵심 만 써요.');
      continue;
    }
    if (value.isEmpty) {
      err(lineNo, '「$tag:」 뒤가 비었어요.');
      continue;
    }
    switch (tag) {
      case '정리그림':
        if (image != null) {
          err(lineNo, '정리그림은 한 번만 적어요(앞: $imageLine번째 줄).');
          break;
        }
        final cut = value.indexOf('|');
        var id = (cut < 0 ? value : value.substring(0, cut)).trim();
        caption = cut < 0 ? '' : value.substring(cut + 1).trim();
        final resolved = resolveImage?.call(id);
        if (resolved != null) id = resolved;
        if (!RegExp(r'^assets/(?:[^/\s]+/)*[^/\s]+\.(png|webp|jpe?g)$', caseSensitive: false).hasMatch(id)) {
          err(lineNo, '정리그림에는 앱 에셋 경로(assets/…webp)나 그림 번호를 적어 주세요.');
        }
        image = id;
        imageLine = lineNo;
      case '호롱':
        if (qLine != 0 || items.isNotEmpty) {
          err(lineNo, '마지막 정리의 「호롱:」 은 첫 되묻기 앞에만 써요. 질문은 「되묻기:」 로 적어 주세요.');
        } else {
          intro.add(value);
        }
      case '되묻기':
        close();
        qLine = lineNo;
        question = value;
      case '보기' || '정답' || '핵심':
        if (qLine == 0) {
          err(lineNo, '「$tag:」 앞에 「되묻기:」 줄이 없어요.');
        } else if (tag == '보기') {
          choices = value.split(RegExp(r'\s*\|\s*')).map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
        } else if (tag == '정답') {
          if (answer != null) err(lineNo, '되묻기 하나에 「정답:」 이 두 번 있어요.');
          answer = value;
        } else {
          if (point != null) err(lineNo, '되묻기 하나에 「핵심:」 은 한 줄만 써요.');
          point = value;
        }
    }
  }
  close();
  if (image == null) err(firstLineNo, '마지막 정리에는 「정리그림: 경로 | 캡션」 줄이 하나 필요해요.');
  if (items.isEmpty) err(firstLineNo, '마지막 정리에 「되묻기:」 와 「핵심:」 이 하나 이상 필요해요.');
  if (issues.isNotEmpty) return ConceptRecapParse(null, issues);
  return ConceptRecapParse(
    ConceptRecap(items: items, imagePath: image!, imageCaption: caption, intro: intro),
    issues,
  );
}

/// 원고 전체에서 마지막 정리를 읽는다. 구역이 없거나 오류가 있으면 null.
ConceptRecap? conceptRecapFromSource(String source, {String? Function(String id)? resolveImage}) {
  final split = splitConceptRecap(source);
  final lines = split.recap;
  if (lines == null) return null;
  return parseConceptRecap(lines, firstLineNo: split.recapStartLine, resolveImage: resolveImage).recap;
}
