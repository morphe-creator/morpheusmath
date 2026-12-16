/// 사회 개념 txt(호롱 대화 원고)를 앱 원고로 바꾸고, 줄 번호를 붙여 문제를 모두 알린다.
///
/// 사회 txt 는 수학 대화 원고(ElemConceptMarkdown) 규칙을 그대로 쓰고, 아래 세 블록만 더한다.
/// - 표:  `표: 제목` 다음 줄부터 `| 칸 | 칸 |` 행(첫 행 = 머리 행) → `그림: table:…`
/// - 그래프: `그래프: 막대|꺾은선|원|띠 | 제목` 다음 줄부터 `- 항목 = 정수` → `그림: bar:/linegraph:/pie:/band:`
/// - 사진: `그림: <고정그림번호 또는 assets 경로> | 캡션` (+ 바로 아래 `라벨: x, y, 글`) → `그림: ext:soc_img:…`
/// 표·그래프·사진은 모두 「그림」 한 장으로 바뀌므로, 대사 한 줄(한 장면)에 하나만 둔다.
/// - 마지막 정리: 맨 끝 `## 마지막 정리` 구역(공용 템플릿 `templates/concept_recap`). 본편 물음 수에 넣지 않는다.
library;

import 'package:morpheusmath/features/math_training/elementary/data/elem_concept_figures.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_concept_markdown.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart' show ElemStepPrompt;
import 'package:morpheusmath/features/math_training/elementary/domain/elem_page_types.dart';
import 'package:morpheusmath/templates/concept_txt/concept_comic.dart';
import 'package:morpheusmath/templates/concept_txt/concept_route.dart';
import 'package:morpheusmath/templates/concept_recap/concept_recap.dart';

/// 사회 사진 그림(외부 그림) 이름. 인자: `경로[,x:y:글 …]`.
const String kSocialImageFigure = 'soc_img';

class SocialTxtIssue {
  const SocialTxtIssue(this.line, this.message, {this.error = true});

  /// 1부터 세는 원본 줄 번호. 0 = 파일 전체.
  final int line;
  final String message;
  final bool error;

  @override
  String toString() => '${line > 0 ? '$line번째 줄' : '파일 전체'}: ${error ? '오류' : '경고'} · $message';
}

class SocialTxtResult {
  SocialTxtResult({required this.route, required this.converted, required this.issues});

  final ConceptRoute route;

  /// 앱이 읽는 원고(표·그래프·사진 블록을 `그림:` 줄로 바꾼 것). 오류가 있으면 빈 문자열.
  final String converted;
  final List<SocialTxtIssue> issues;
  int steps = 0;
  int prompts = 0;
  int figures = 0;

  /// 마지막 정리 되묻기 수(본편 물음 [prompts] · 보상에 넣지 않는다).
  int recapItems = 0;

  String get unitId => route.unitId;
  int get errorCount => issues.where((i) => i.error).length;
  int get warningCount => issues.where((i) => !i.error).length;
  bool get ok => errorCount == 0;
}

final RegExp _spoken = RegExp(r'^(호롱이?|선생님|선생|학생|왜)\s*[:：]\s*(.*)$');
final RegExp _tagged = RegExp(r'^([가-힣A-Za-z0-9 ]+?)\s*[:：]\s*(.*)$');
final RegExp _heading = RegExp(r'^##\s+(.*)$');
final RegExp _stepHeading = RegExp(r'^##\s*Step\s*(\d+)\s*(.*)$', caseSensitive: false);
final RegExp _reactionTag = RegExp(r'^(반응\s+[^:：]+?)\s*[:：]\s*(.*)$');
final RegExp _fixedFigure = RegExp(r'^(INT\d|ETH)-(\d{2})-F(\d{2,3})$', caseSensitive: false);
final RegExp _intValue = RegExp(r'^-?\d+$');

const Set<String> _beatTags = {
  '칠판', '규칙', '중간식', '채움', '결과식', '물음', '보기', '정답', '힌트', '풀이', '예제', '예제식',
  '풀이단계', '참고제목', '참고식', '참고', '힌트그림', '그림',
};

/// 고정 그림 번호 → 그림 파일 경로. 예: `INT2-01-F03` → `assets/social/int2/INT2-01_F03.webp`.
String socialFixedFigurePath(String number) {
  final m = _fixedFigure.firstMatch(number.trim())!;
  final book = m.group(1)!.toUpperCase();
  return 'assets/social/${book.toLowerCase()}/$book-${m.group(2)}_F${m.group(3)}.webp';
}

bool _looksLikeImagePath(String id) {
  final s = id.toLowerCase();
  return s.startsWith('assets/') || s.endsWith('.webp') || s.endsWith('.png') || s.endsWith('.jpg') || s.endsWith('.jpeg');
}

/// [assetExists] 는 프로젝트 기준 상대 경로(assets/…)로 파일이 있는지 알려 준다.
/// [assetDirs] 는 pubspec 에 적힌 에셋 폴더(끝에 `/`). 비어 있으면 폴더 검사를 건너뛴다.
/// [knownUnitIds] 가 있으면 `@unit` 이 앱에 있는 단원인지 본다.
SocialTxtResult convertSocialConceptTxt(
  String raw, {
  bool Function(String assetPath)? assetExists,
  Set<String> assetDirs = const {},
  Set<String>? knownUnitIds,
  ConceptSubject subject = ConceptSubject.social,
}) {
  ElemExternalFigureNames.add(kSocialImageFigure);
  ElemExternalFigureNames.add(kConceptComicFigure);
  final issues = <SocialTxtIssue>[];
  void err(int line, String msg) => issues.add(SocialTxtIssue(line, msg));
  void warn(int line, String msg) => issues.add(SocialTxtIssue(line, msg, error: false));

  var text = raw;
  if (text.startsWith('\uFEFF')) text = text.substring(1);
  final route = detectConceptRoute(text);
  final lines = text.replaceAll('\r\n', '\n').split('\n');

  // ── 머리말 ──
  if (route.subject != subject) {
    err(route.headerLine, '${subject.labelKo} 원고가 아니에요(교과 판단: ${route.subject.labelKo}${route.label.isEmpty ? '' : ' · ${route.label}'}).');
  }
  if (route.inferred) {
    warn(0, '「@교과 …」 줄이 없어 ${route.inferredFrom}로 교과를 추정했어요. 머리말에 「@교과 통합사회2」처럼 적어 주세요.');
  }
  if (route.unitId.isEmpty) err(0, '「@unit 단원아이디」 줄이 없어요(예: @unit INT2-01).');
  if (route.treeId.isEmpty) err(0, '「@tree 트리아이디」 줄이 없어요(예: @tree 고1-통합사회2-01).');
  if (!lines.any((l) => l.trim().startsWith('@title'))) err(0, '「@title 제목」 줄이 없어요.');
  if (subject == ConceptSubject.social && route.unitId.isNotEmpty && !RegExp(r'^(?:INT[12]-\d{2}|INT2-07B|(?:ETH|ECO|EAH|SAC|WHI|THT|LAW|POL|KGT|UFT|WCG)-\d{2})$').hasMatch(route.unitId)) {
    warn(0, '@unit 「${route.unitId}」 이 INT1-01 · INT2-01 · ETH-01 또는 선택 과목 단원 코드 꼴이 아니에요.');
  }
  if (knownUnitIds != null && route.unitId.isNotEmpty && !knownUnitIds.contains(route.unitId)) {
    err(0, '@unit 「${route.unitId}」 단원이 앱 ${subject.labelKo} 단원 목록에 없어요.');
  }

  final pageTags = <String>{
    ElemPageTypes.typeTag,
    for (final s in ElemPageTypes.specs) ...s.fieldTags.keys,
  };

  final out = <String>[];
  var sawHeading = false;
  var expectStep = 1;
  var steps = 0;
  var figures = 0;
  var prompts = 0;
  String? comicAsset;
  var comicFocus = false;
  var nextComicPanel = 1;
  var beatFigureLine = 0; // 지금 장면에 이미 들어간 그림의 줄 번호(0 = 없음)
  var recapItems = 0;

  // 열린 물음
  int qLine = 0;
  List<String>? qChoices;
  String? qAnswer;
  var qAnswerCount = 0;
  final qReactions = <String>{};

  void closeQuestion() {
    if (qLine == 0) return;
    if (qAnswerCount == 0) err(qLine, '물음에 「정답:」 줄이 없어요.');
    if (qAnswerCount > 1) err(qLine, '물음 하나에 「정답:」 줄이 $qAnswerCount개예요.');
    final choices = qChoices;
    if (choices == null || choices.isEmpty) {
      err(qLine, '사회 물음에는 「보기: 가 | 나」 줄이 필요해요(보기가 없으면 숫자 자판이 떠요).');
    } else {
      if (choices.length < 2) err(qLine, '보기는 2개 이상이어야 해요.');
      if (choices.toSet().length != choices.length) err(qLine, '보기에 같은 말이 겹쳐요.');
      final a = qAnswer;
      if (a == ElemStepPrompt.openChoiceMarker && !choices.contains(a)) {
        for (final choice in choices) {
          if (!qReactions.contains(choice)) {
            err(qLine, '자유선택 보기 「$choice」에 호롱 반응이 없어요.');
          }
        }
      } else if (a != null && !choices.contains(a)) {
        final n = int.tryParse(a);
        if (n == null || n < 1 || n > choices.length) {
          err(qLine, '정답 「$a」 이 보기(${choices.join(' | ')})에 없어요.');
        }
      }
      for (final r in qReactions) {
        if (!choices.contains(r)) warn(qLine, '「반응 $r」 의 $r 이 보기에 없어요.');
      }
    }
    qLine = 0;
    qChoices = null;
    qAnswer = null;
    qAnswerCount = 0;
    qReactions.clear();
  }

  void figureAt(int lineNo) {
    figures++;
    if (beatFigureLine != 0) {
      err(lineNo, '한 장면(대사 한 줄)에는 그림·표·그래프를 하나만 둘 수 있어요(앞 그림: $beatFigureLine번째 줄). 사이에 호롱 대사를 넣어 주세요.');
    }
    beatFigureLine = lineNo;
  }

  bool badCell(String s) => s.contains(',') || s.contains(';') || s.contains('|') || s.contains('=');

  var i = 0;
  while (i < lines.length) {
    final lineNo = i + 1;
    final rawLine = lines[i];
    final t = rawLine.trim();
    if (rawLine.contains("'''")) err(lineNo, "작은따옴표 세 개(''')는 쓸 수 없어요.");

    if (t == '@comic' || t.startsWith('@comic ')) {
      final rawPath = t.substring(6).trim();
      final focus = rawPath.endsWith(' focus');
      final path = focus ? rawPath.substring(0, rawPath.length - 6).trimRight() : rawPath;
      if (sawHeading || comicAsset != null) {
        err(lineNo, '@comic은 첫 장면 앞에 한 번만 적어 주세요.');
      } else if (!RegExp(r'^assets/(?:[\w-]+/)*[\w-]+\.(png|webp|jpe?g)$', caseSensitive: false).hasMatch(path)) {
        err(lineNo, '@comic에는 앱 에셋의 PNG·WebP·JPG 경로를 적어 주세요.');
      } else {
        comicAsset = path;
        comicFocus = focus;
        if (assetExists != null && !assetExists(path)) err(lineNo, '만화 파일이 없어요: $path');
        final folder = path.substring(0, path.lastIndexOf('/') + 1);
        if (assetDirs.isNotEmpty && !assetDirs.contains(folder)) err(lineNo, '만화 폴더가 pubspec.yaml에 없어요: $folder');
      }
      i++;
      continue;
    }

    if (t.isEmpty || t.startsWith('@') || (t.startsWith('#') && !t.startsWith('##'))) {
      if (!RegExp(r'^@(교과|과목)').hasMatch(t)) out.add(rawLine);
      i++;
      continue;
    }

    if (isConceptRecapHeading(t)) {
      closeQuestion();
      final rest = lines.sublist(i + 1);
      final parsed = parseConceptRecap(
        rest,
        firstLineNo: lineNo + 1,
        resolveImage: (id) => _fixedFigure.hasMatch(id) ? socialFixedFigurePath(id) : null,
      );
      for (final x in parsed.issues) {
        err(x.line, x.message);
      }
      final recap = parsed.recap;
      if (recap != null) {
        recapItems = recap.items.length;
        final path = recap.imagePath;
        if (assetExists != null && !assetExists(path)) err(lineNo, '정리그림 파일이 없어요: $path');
        final folder = path.substring(0, path.lastIndexOf('/') + 1);
        if (assetDirs.isNotEmpty && !assetDirs.contains(folder)) err(lineNo, '정리그림 폴더가 pubspec.yaml에 없어요: $folder');
      }
      if (steps == 0) err(lineNo, '「## 마지막 정리」 앞에 「## Step 1 제목」 이 있어야 해요.');
      out.add(rawLine);
      out.addAll(rest);
      break;
    }

    final h = _heading.firstMatch(t);
    if (h != null) {
      closeQuestion();
      beatFigureLine = 0;
      final step = _stepHeading.firstMatch(t);
      if (step != null) {
        final n = int.parse(step.group(1)!);
        if (n != expectStep) warn(lineNo, 'Step 번호가 $expectStep 이어야 하는데 $n 이에요.');
        expectStep = n + 1;
        steps++;
      } else if (!t.contains('인트로') && !t.contains('보충')) {
        warn(lineNo, '「## 인트로」 · 「## Step N 제목」 · 「## 보충」 꼴이 아닌 제목이에요.');
      }
      sawHeading = true;
      out.add(rawLine);
      i++;
      continue;
    }
    if (!sawHeading) {
      warn(lineNo, '첫 「## 」 제목 앞의 글은 앱에 나오지 않아요.');
      out.add(rawLine);
      i++;
      continue;
    }

    final sp = _spoken.firstMatch(t);
    if (sp != null) {
      closeQuestion();
      beatFigureLine = 0;
      out.add(rawLine);
      i++;
      continue;
    }

    final tm = _reactionTag.firstMatch(t) ?? _tagged.firstMatch(t);
    if (tm == null) {
      err(lineNo, '태그가 없는 줄이에요(앱에 나오지 않아요). 「호롱:」 · 「칠판:」 처럼 태그를 붙여 주세요.');
      i++;
      continue;
    }
    final tag = tm.group(1)!.trim();
    final value = tm.group(2)!.trim();

    if (tag == '은설' || tag == '흑설') {
      err(lineNo, '사회 대화 원고에는 은설·흑설 말풍선을 쓰지 않아요.');
      i++;
      continue;
    }

    if (tag == '만화') {
      final path = comicAsset;
      final n = int.tryParse(value);
      if (path == null) {
        err(lineNo, '만화: 줄 앞에 @comic 이미지경로가 필요해요.');
      } else if (n == null || n < 1 || n > 4 || n != nextComicPanel) {
        err(lineNo, '만화 컷 번호는 1, 2, 3, 4 순서로 한 번씩 적어 주세요.');
      } else {
        nextComicPanel++;
        figureAt(lineNo);
        out.add('그림: ${conceptComicFigureId(path, n, focus: comicFocus)}');
      }
      i++;
      continue;
    }

    // ── 표 블록 ──
    if (tag == '표') {
      final caption = value;
      final rows = <List<String>>[];
      var j = i + 1;
      var width = 0;
      while (j < lines.length && lines[j].trim().startsWith('|')) {
        final rl = lines[j].trim();
        final rowNo = j + 1;
        j++;
        if (RegExp(r'^\|[\s:\-|]+\|?$').hasMatch(rl) && rl.contains('-')) continue; // |---|---| 구분 행
        if (!rl.endsWith('|')) err(rowNo, '표 행은 「|」 로 끝나야 해요.');
        var inner = rl.substring(1);
        if (inner.endsWith('|')) inner = inner.substring(0, inner.length - 1);
        final cells = inner.split('|').map((c) => c.trim()).toList();
        if (width == 0) {
          width = cells.length;
        } else if (cells.length != width) {
          err(rowNo, '표 칸 수가 맞지 않아요(머리 행 $width칸, 이 행 ${cells.length}칸).');
        }
        for (final c in cells) {
          if (c.isEmpty) warn(rowNo, '표에 빈 칸이 있어요.');
          if (badCell(c)) err(rowNo, '표 칸 「$c」 에 , ; = 를 쓸 수 없어요(가운뎃점 · 을 쓰세요).');
        }
        rows.add(cells);
      }
      if (rows.length < 2) err(lineNo, '표에는 머리 행과 내용 행이 하나 이상 있어야 해요.');
      if (caption.contains('|')) err(lineNo, '표 제목에 | 를 쓸 수 없어요.');
      figureAt(lineNo);
      final id = 'table:${rows.map((r) => r.join(';')).join(',')}';
      out.add('그림: $id${caption.isEmpty ? '' : ' | $caption'}');
      i = j;
      continue;
    }

    // ── 그래프 블록 ──
    if (tag == '그래프') {
      final cut = value.indexOf('|');
      final kindKo = (cut < 0 ? value : value.substring(0, cut)).trim();
      final caption = cut < 0 ? '' : value.substring(cut + 1).trim();
      final kind = switch (kindKo) {
        '막대' || '막대그래프' => 'bar',
        '꺾은선' || '꺾은선그래프' => 'linegraph',
        '원' || '원그래프' => 'pie',
        '띠' || '띠그래프' => 'band',
        _ => null,
      };
      if (kind == null) err(lineNo, '그래프 종류 「$kindKo」 를 몰라요(막대 · 꺾은선 · 원 · 띠).');
      final items = <String>[];
      String? unit;
      String? step;
      var sum = 0;
      var j = i + 1;
      while (j < lines.length && lines[j].trim().startsWith('-')) {
        final dl = lines[j].trim().substring(1).trim();
        final rowNo = j + 1;
        j++;
        final opt = RegExp(r'^(단위|눈금)\s*[:：]\s*(.*)$').firstMatch(dl);
        if (opt != null) {
          final v = opt.group(2)!.trim();
          if (kind != 'linegraph') {
            err(rowNo, '「${opt.group(1)}」 은 꺾은선그래프에서만 써요. 막대·원·띠는 제목에 단위를 적어 주세요.');
          } else if (opt.group(1) == '단위') {
            if (badCell(v)) err(rowNo, '단위에 , ; = | 를 쓸 수 없어요.');
            unit = v;
          } else {
            if (!RegExp(r'^\d+$').hasMatch(v) || int.parse(v) <= 0) err(rowNo, '눈금은 1 이상의 정수여야 해요.');
            step = v;
          }
          continue;
        }
        final eq = dl.lastIndexOf('=');
        if (eq < 0) {
          err(rowNo, '그래프 줄은 「- 항목 = 정수」 꼴이어야 해요.');
          continue;
        }
        final name = dl.substring(0, eq).trim();
        final v = dl.substring(eq + 1).trim();
        if (name.isEmpty) err(rowNo, '그래프 항목 이름이 비었어요.');
        if (badCell(name)) err(rowNo, '그래프 항목 「$name」 에 , ; = | 를 쓸 수 없어요.');
        if (!_intValue.hasMatch(v)) {
          err(rowNo, '그래프 값 「$v」 은 정수여야 해요(소수·단위·쉼표 없이. 소수면 단위를 바꿔 정수로).');
          continue;
        }
        final n = int.parse(v);
        if (n < 0) err(rowNo, '그래프 값은 0 이상이어야 해요.');
        sum += n;
        items.add('$name=$n');
      }
      if (items.length < 2) err(lineNo, '그래프에는 「- 항목 = 정수」 줄이 2개 이상 필요해요.');
      if ((kind == 'pie' || kind == 'band') && items.isNotEmpty && sum != 100) {
        err(lineNo, '$kindKo그래프 값의 합이 100 이 아니에요(지금 $sum).');
      }
      if (caption.contains('|')) err(lineNo, '그래프 제목에 | 를 쓸 수 없어요.');
      figureAt(lineNo);
      final args = [
        ...items,
        if (unit != null) 'unit=$unit',
        if (step != null) 'step=$step',
      ];
      out.add('그림: ${kind ?? 'bar'}:${args.join(',')}${caption.isEmpty ? '' : ' | $caption'}');
      i = j;
      continue;
    }

    if (tag == '라벨') {
      err(lineNo, '「라벨:」 은 사진 「그림:」 줄 바로 아래에만 쓸 수 있어요.');
      i++;
      continue;
    }

    // ── 그림(사진 · 기존 그림 아이디) ──
    if (tag.startsWith('그림')) {
      final cut = value.indexOf('|');
      final id = (cut < 0 ? value : value.substring(0, cut)).trim();
      final caption = cut < 0 ? '' : value.substring(cut + 1).trim();
      var j = i + 1;
      if (_fixedFigure.hasMatch(id) || _looksLikeImagePath(id)) {
        final path = _fixedFigure.hasMatch(id) ? socialFixedFigurePath(id) : id;
        if (path.contains(',') || path.contains(' ')) err(lineNo, '그림 경로에 쉼표·빈칸을 쓸 수 없어요: $path');
        if (assetExists != null && !assetExists(path)) err(lineNo, '그림 파일이 없어요: $path');
        final dir = path.contains('/') ? path.substring(0, path.lastIndexOf('/') + 1) : '';
        if (assetDirs.isNotEmpty && !assetDirs.contains(dir)) {
          err(lineNo, '그림 폴더 「$dir」 이 pubspec.yaml assets 에 없어요(하위 폴더는 따로 적어야 해요).');
        }
        final labels = <String>[];
        while (j < lines.length) {
          final lm = RegExp(r'^라벨\s*[:：]\s*(.*)$').firstMatch(lines[j].trim());
          if (lm == null) break;
          final rowNo = j + 1;
          j++;
          final parts = lm.group(1)!.split(',').map((s) => s.trim()).toList();
          if (parts.length != 3) {
            err(rowNo, '라벨은 「라벨: 가로%, 세로%, 글」 꼴이에요(글에는 쉼표 금지).');
            continue;
          }
          final x = num.tryParse(parts[0]);
          final y = num.tryParse(parts[1]);
          if (x == null || y == null || x < 0 || x > 100 || y < 0 || y > 100) {
            err(rowNo, '라벨 위치는 0~100 사이 숫자(그림 폭·높이의 %)여야 해요.');
            continue;
          }
          final txt = parts[2];
          if (txt.isEmpty || txt.contains(':') || txt.contains('|') || txt.contains(';')) {
            err(rowNo, '라벨 글이 비었거나 : | ; 를 썼어요.');
            continue;
          }
          labels.add('$x:$y:$txt');
        }
        figureAt(lineNo);
        out.add('그림: ext:$kSocialImageFigure:${[path, ...labels].join(',')}${caption.isEmpty ? '' : ' | $caption'}');
        i = j;
        continue;
      }
      // 기존 그림 아이디(table: · bar: · plane: …)는 그대로 쓰되 지금 확인한다.
      if (ElemConceptFigures.lookup(id, caption: caption.isEmpty ? null : caption) == null) {
        err(lineNo, '알 수 없는 그림 아이디예요: $id');
      }
      figureAt(lineNo);
      out.add(rawLine);
      i++;
      continue;
    }

    // ── 물음 묶음 ──
    if (tag == '물음') {
      closeQuestion();
      qLine = lineNo;
      prompts++;
    } else if (tag == '보기' || tag == '정답' || tag == '시도 횟수' || tag.startsWith('반응')) {
      if (qLine == 0) {
        err(lineNo, '「$tag:」 앞에 「물음:」 줄이 없어요.');
      } else if (tag == '보기') {
        qChoices = value.split(RegExp(r'\s*\|\s*')).map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
      } else if (tag == '정답') {
        qAnswerCount++;
        qAnswer = value;
      } else if (tag == '시도 횟수') {
        final tries = int.tryParse(value);
        if (tries == null || tries < 1 || tries > 3) err(lineNo, '시도 횟수는 1~3이어야 해요.');
      } else {
        final key = tag.substring(2).trim();
        if (key.isEmpty) {
          err(lineNo, '「반응 보기글:」 꼴로 어떤 보기의 반응인지 적어 주세요.');
        } else {
          qReactions.add(key);
        }
      }
    } else if (!_beatTags.contains(tag) && !pageTags.contains(tag)) {
      err(lineNo, '모르는 태그 「$tag:」 예요. 앱에 나오지 않아요.');
    }
    out.add(rawLine);
    i++;
  }
  closeQuestion();
  if (steps == 0) err(0, '「## Step 1 제목」 이 하나도 없어요.');
  if (comicAsset != null && nextComicPanel != 5) err(0, '@comic에는 만화: 1~4 장면이 모두 필요해요.');

  final converted = out.join('\n');
  final result = SocialTxtResult(
    route: route,
    converted: issues.any((x) => x.error) ? '' : converted,
    issues: issues,
  );
  if (!result.ok) return result;

  // 마지막으로 앱과 같은 파서로 읽어 본다.
  try {
    final lessons = ElemConceptMarkdown.parseDocument(splitConceptRecap(converted).body);
    final plans = [for (final l in lessons) if (l.plan != null) l.plan!];
    if (plans.isEmpty) err(0, '앱 파서가 Step 을 하나도 읽지 못했어요.');
    if (plans.length > 1) warn(0, '트리가 ${plans.length}개예요. 앱은 첫 트리만 보여 줘요.');
    result.steps = plans.isEmpty ? 0 : plans.first.steps.length;
  } on FormatException catch (e) {
    final m = RegExp(r'Step "([^"]+)"').firstMatch(e.message);
    var at = 0;
    if (m != null) {
      final name = m.group(1)!;
      for (var k = 0; k < lines.length; k++) {
        if (lines[k].startsWith('##') && lines[k].contains(name)) {
          at = k + 1;
          break;
        }
      }
    }
    err(at, '앱 파서 오류: ${e.message}');
  }
  result.prompts = prompts;
  result.figures = figures;
  result.recapItems = recapItems;
  if (!result.ok) {
    return SocialTxtResult(route: route, converted: '', issues: issues);
  }
  return result;
}
