/// Word · PDF 가 함께 쓰는 레이아웃 잠금 규칙 (색 · 열 정렬 · 열 너비).
library;

import 'markup/inline_markup.dart';
import 'model/worksheet_model.dart';

/// 표 색 규칙 (2026-12 확정): 흰 바탕 · 연한 헤더 · 진한 글자 · 과목 테마색 테두리
abstract final class WorksheetColors {
  static const tableBody = 0xFFFFFFFF;
  static const tableHeader = 0xFFF8FAFC;
  static const ink = 0xFF1A2332;
  static const muted = 0xFF4B5563; // T-160 보조 설명색
  static const divider = 0xFFCBD5E1;
  static const answer = 0xFF0F6B3E;
  static const trap = 0xFFB4441C;

  static String hex(int argb) => (argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase();

  /// 테마색을 흰색 쪽으로 섞은 옅은 색 (t = 0 원색 … 1 흰색)
  static int tint(int argb, double t) {
    int ch(int shift) {
      final c = (argb >> shift) & 0xFF;
      return (c + (255 - c) * t).round().clamp(0, 255);
    }

    return 0xFF000000 | (ch(16) << 16) | (ch(8) << 8) | ch(0);
  }

  /// T-160 연한 테마 라인 (문항 사이 구분선 · 머리 상자 안쪽 선). B45309 → D6C4A8 쯤
  static int rule(int theme) => tint(theme, .62);

  /// 머리 상자 학습 목표 줄 · 표 헤더 바탕
  static const softFill = 0xFFF8FAFC;

  /// 테마색을 검정 쪽으로 섞은 진한 색 (제목 글자)
  static int shade(int argb, double t) {
    int ch(int shift) => (((argb >> shift) & 0xFF) * (1 - t)).round().clamp(0, 255);
    return 0xFF000000 | (ch(16) << 16) | (ch(8) << 8) | ch(0);
  }
}

enum CellAlign { left, center }

abstract final class TableRules {
  static final _numeric = RegExp(r'^[\s0-9.,+\-−×÷=:/%()~°$^{}\\a-zA-Z]*$');

  /// 열별 정렬: 헤더는 늘 가운데. 본문은 라벨(첫 열 짧은 낱말) · 수치 · 짧은 낱말 열 → 가운데, 설명 · 문장 열 → 왼쪽.
  static List<CellAlign> columnAligns(List<List<String>> rows) {
    final n = rows.fold<int>(0, (a, r) => r.length > a ? r.length : a);
    final out = <CellAlign>[];
    for (var c = 0; c < n; c++) {
      final cells = [for (var r = 1; r < rows.length; r++) if (c < rows[r].length) InlineMarkup.plain(rows[r][c]).trim()];
      if (cells.isEmpty) {
        out.add(CellAlign.center);
        continue;
      }
      final maxLen = cells.fold<int>(0, (a, s) => s.length > a ? s.length : a);
      final allNumeric = cells.every((s) => s.isEmpty || (_numeric.hasMatch(s) && s.length <= 16));
      final sentence = cells.any((s) => s.length > 14 || RegExp(r'(다|요|음|함)\.?$').hasMatch(s) && s.length > 8);
      if (allNumeric) {
        out.add(CellAlign.center);
      } else if (c == 0 && maxLen <= 12) {
        out.add(CellAlign.center);
      } else if (!sentence && maxLen <= 8) {
        out.add(CellAlign.center);
      } else {
        out.add(CellAlign.left);
      }
    }
    return out;
  }

  /// 머리 행이 모두 빈 칸이면 떼어 낸다 (빈 헤더 줄 방지)
  static List<List<String>> dropBlankHeader(List<List<String>> rows) =>
      rows.length > 1 && rows.first.every((c) => c.trim().isEmpty) ? rows.sublist(1) : rows;

  /// 열 너비 비율: colFlex 가 있으면 그대로, 없으면 글자 수로 추정 (짧은 열 최소 1.4, 긴 열 최대 9)
  static List<double> columnWeights(List<List<String>> rows, {List<int>? colFlex}) {
    final n = rows.fold<int>(0, (a, r) => r.length > a ? r.length : a);
    if (colFlex != null && colFlex.length == n) return [for (final f in colFlex) f.toDouble()];
    return [
      for (var c = 0; c < n; c++)
        (() {
          var m = 0;
          for (final r in rows) {
            if (c < r.length) {
              final l = InlineMarkup.plain(r[c]).length;
              if (l > m) m = l;
            }
          }
          // 첫 열(라벨)은 짧아도 한 줄에 들어가게 넉넉히
          return (m / 4).clamp(c == 0 ? 1.9 : 1.4, 9.0).toDouble();
        })(),
    ];
  }
}


/// T-160 (고1 통합사회 통사1-01 요약본) 품질 기준 — Word · PDF 공용 문구 · 배치 규칙
abstract final class WorksheetStyle {
  /// 파트 띠 제목 (파트 n 은 구성에 따라 1부터 차례로)
  static String conceptPart(bool summary) => summary ? '개념정리    ·    1단 구성' : '개념 설명    ·    1단 구성';
  static const problemPart = '문제 풀이    ·    좌우 2단';
  static const answerPart = '정답 및 해설';

  /// 문항 묶음 머리: A. 개념 확인 (객관식 4문항)
  static (String, String) groupHead(int letter, int kindIndex, int n, bool essay) =>
      ('${'ABC'[letter]}.  ${switch (kindIndex) { 0 => '개념 확인', 1 => '실전 문제', _ => '서술형 연습' }}', essay ? '($n문항)' : '(객관식 $n문항)');

  /// [추출 옵션: 개념 4문항 · 실전 2문항 · 서술형 2문항]
  static String extractionLine(Map<int, int> byKind) {
    const names = ['개념', '실전', '서술형'];
    final parts = [for (var k = 0; k < 3; k++) if ((byKind[k] ?? 0) > 0) '${names[k]} ${byKind[k]}문항'];
    return '[추출 옵션: ${parts.join(' · ')}]';
  }

  /// 쪽 아래 이름: 고1 통합사회 · 통사1-08 사회 정의 · 불평등과 복지 제도 학습지
  static String footerLabel(String grade, String course, String badge, String title) => '${courseTitle(grade, course)}  ·  $badge  $title 학습지';

  /// "고1" + "통합사회" → "고1 통합사회" ("초3" + "초3 사회" 처럼 이미 붙어 있으면 그대로)
  static String courseTitle(String grade, String course) => course.startsWith(grade) ? course : '$grade $course';

  /// 1단 제목 "개념 · 모두에게 공정한 사회" → "개념  —  모두에게 공정한 사회"
  static String sectionTitle(String raw0) {
    // 이미 "1. 소인수분해" 처럼 번호가 붙어 있으면 떼어 낸다 (작성기가 차례 번호를 붙임)
    final raw = raw0.replaceFirst(RegExp(r'^\s*\d+\s*[.)]\s*'), '');
    final i = raw.indexOf(' · ');
    if (i <= 0 || i > 12) return raw;
    return '${raw.substring(0, i)}  —  ${raw.substring(i + 3)}';
  }

  /// 보기 글자 폭 추정 (em). 한글 · 기호 1, 영숫자 0.56, 공백 0.3 · 분수는 분자 · 분모 중 긴 쪽
  static double em(String markup) {
    double txt(String s) {
      var w = 0.0;
      for (final r in s.runes) {
        w += r == 0x20 ? .3 : (r == 0x25 ? .9 : (r < 0x2000 ? .58 : 1.0));
      }
      return w;
    }

    double mw(MathNode n) => switch (n) {
          MathRow(:final items) => items.fold(0.0, (a, i) => a + mw(i)),
          MathText(:final text) => txt(text),
          MathScript(:final base, :final sup, :final sub) => mw(base) + .7 * [if (sup != null) mw(sup), if (sub != null) mw(sub), 0.0].reduce((a, b) => a > b ? a : b),
          MathFrac(:final num, :final den) => (mw(num) > mw(den) ? mw(num) : mw(den)) + .3,
          MathSqrt(:final body) => mw(body) + .8,
        };
    var w = 0.0;
    for (final r in InlineMarkup.parse(markup)) {
      w += switch (r) {
        TextRun(:final text) => txt(text),
        MathRun(:final node) => mw(node),
      };
    }
    return w;
  }

  /// 짧은 보기는 한 줄(①  ②  …), 아니면 한 줄에 하나 (T-160 기본)
  static bool choicesInline(List<String> choices, {double lineEm = 23}) {
    if (choices.length > 5) return false;
    var total = 0.0;
    for (final c in choices) {
      total += 1.6 + em(c);
    }
    total += 1.4 * (choices.length - 1);
    return total <= lineEm;
  }

  /// 해설의 함정 문장: 앞의 "함정" · "함정 확인" 머리말은 떼고 본문만 (라벨은 작성기가 붙인다)
  static String? trapBody(String? t) {
    if (t == null) return null;
    var s = t.trim().replaceFirst(RegExp(r'^\**\s*함정(\s*확인)?\s*\**\s*[:：·]?\s*'), '');
    s = s.trim();
    return s.isEmpty ? null : s;
  }

  /// 빠른 정답표 "내용" 칸 (짧게). 길면 칸 안에서 줄바꿈되게 두되, 너무 길면 … 로 줄인다 (빈칸으로 두지 않는다).
  static String shortAnswer(String s) {
    final p = InlineMarkup.plain(s).trim();
    if (p.length <= 24) return s;
    return '${p.substring(0, 22).trimRight()}…';
  }

  /// 같은 그림을 쓰는 이어진 장면 합치기 — 그림은 한 번만 두고 대화를 이어 붙인다 (인쇄 공간 절약)
  static List<ConceptBlock> mergeScenes(List<ConceptBlock> blocks) {
    final out = <ConceptBlock>[];
    for (final b in blocks) {
      if (b is ConceptScene && out.isNotEmpty && out.last is ConceptScene) {
        final a = out.last as ConceptScene;
        if (a.figure != null && sameFigure(a.figure, b.figure)) {
          out[out.length - 1] = ConceptScene(figure: a.figure, turns: [...a.turns, ...b.turns], caption: a.caption ?? b.caption);
          continue;
        }
      }
      out.add(b);
    }
    return out;
  }

  /// 두 그림 자료가 같은 그림인가 (같은 인스턴스 · 같은 PNG 바이트 · 같은 그림 키)
  static bool sameFigure(ProblemMaterial? a, ProblemMaterial? b) {
    if (a == null || b == null) return false;
    if (identical(a, b)) return true;
    if (a is MaterialImage && b is MaterialImage) {
      if (a.pxWidth != b.pxWidth || a.pxHeight != b.pxHeight || a.png.length != b.png.length) return false;
      for (var i = 0; i < a.png.length; i++) {
        if (a.png[i] != b.png[i]) return false;
      }
      return true;
    }
    if (a is MaterialFigure && b is MaterialFigure) return a.key == b.key;
    return false;
  }
}
