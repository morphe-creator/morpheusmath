import 'package:morpheusmath/features/math_training/domain/math_problem.dart';
import 'package:morpheusmath/features/math_training/domain/path_finding_problem.dart';
import 'package:morpheusmath/features/math_training/domain/quiz_answer_mode.dart';

/// 경우의 수 도형을 문제 아래(왼쪽)에 둘지, 오른쪽 그래프 탭에 둘지.
///
/// - **객관식·OX**: 항상 오른쪽 탭. 왼쪽은 문제와 보기만.
/// - **주관식**: 문제 아래(왼쪽). 오른쪽 탭에 중복하지 않음.
bool countingDiagramPrefersLeft(MathProblem problem) {
  if (problem.isOxQuiz) return false;
  if (multipleChoiceOptionCount(problem) != null) return false;
  return true;
}

bool countingDiagramShowsOnRight(MathProblem problem) =>
    !countingDiagramPrefersLeft(problem);

/// 번호 보기(`1. …`)가 시작되기 전 발문.
String stemBeforeNumberedChoices(String question) {
  final match = RegExp(r'(^|\n)\s*1\.').firstMatch(question);
  if (match == null) return question.trim();
  return question.substring(0, match.start).trim();
}

List<String> numberedChoiceLines(String question) {
  final lines = <String>[];
  final pattern = RegExp(r'^\s*\d+\.\s*(.+)\s*$', multiLine: true);
  for (final match in pattern.allMatches(question)) {
    lines.add(match.group(1)!.trim());
  }
  return lines;
}

class SumCountingGroup {
  const SumCountingGroup({
    required this.label,
    required this.count,
    this.unit = '',
  });

  final String label;
  final int count;
  final String unit;
}

/// 합의 법칙: 겹치지 않는 갈래 중 하나만 고르는 그림.
class SumCountingDiagramData {
  const SumCountingDiagramData({required this.groups});

  final List<SumCountingGroup> groups;
}

class AlternativeRouteCounts {
  const AlternativeRouteCounts({
    required this.via,
    required this.dest,
    required this.first,
    required this.second,
  });

  final String via;
  final String dest;
  final int first;
  final int second;
}

/// A→B→C 또는 A→D→C 처럼 길이 둘 이상이고 그중 하나만 고르는 상황.
class AlternativeRoutesExtras {
  const AlternativeRoutesExtras({required this.routes});

  final List<AlternativeRouteCounts> routes;
}

class ProductClothesCounts {
  const ProductClothesCounts({required this.tops, required this.bottoms});

  final int tops;
  final int bottoms;
}

/// 연습 문항에 그릴 한 줄 경로.
///
/// 번호 보기에만 있는 `A→B n가지`는 그리지 않는다.
/// 합의 법칙을 고르는 문항의 오답이 곱의 법칙 경로가 되어
/// 경로 그림이 붙는 일을 막는다.
/// 두 갈래 이상(A→B→C 또는 A→D→C)도 한 줄 경로로 그리지 않는다.
PathFindingExtras? pathFindingForPractice(String question) {
  if (parseAlternativeRoutes(question) != null) return null;
  if (parseSumCountingDiagram(question) != null) return null;
  if (productRuleChoicePath(question) != null) return null;
  return parsePathFindingQuestion(stemBeforeNumberedChoices(question));
}

/// 발문이 “합의 법칙으로 세는” 고르기일 때, 또는로 나뉜 두 갈래.
SumCountingDiagramData? parseSumCountingDiagram(String question) {
  final stem = stemBeforeNumberedChoices(question);
  if (!stem.contains('합의 법칙으로 세')) return null;
  final orLine = RegExp(
    r'([가-힣A-Za-z]+(?:\s+[가-힣A-Za-z]+)*)\s+(\d+)\s*'
    r'(권|개|명|노선|가지|벌|끼)?\s*또는\s*'
    r'([가-힣A-Za-z]+(?:\s+[가-힣A-Za-z]+)*)\s+(\d+)\s*'
    r'(권|개|명|노선|가지|벌|끼)?',
  );
  for (final choice in numberedChoiceLines(question)) {
    if (choice.contains('→')) continue;
    final match = orLine.firstMatch(choice);
    if (match == null) continue;
    final first = int.parse(match.group(2)!);
    final second = int.parse(match.group(5)!);
    if (first < 1 || second < 1 || first > 12 || second > 12) continue;
    return SumCountingDiagramData(
      groups: [
        SumCountingGroup(
          label: match.group(1)!.trim(),
          count: first,
          unit: match.group(3) ?? '',
        ),
        SumCountingGroup(
          label: match.group(4)!.trim(),
          count: second,
          unit: match.group(6) ?? match.group(3) ?? '',
        ),
      ],
    );
  }
  return null;
}

/// 발문이 “곱의 법칙으로 세는” 고르기일 때, 보기에 있는 이어진 경로.
PathFindingExtras? productRuleChoicePath(String question) {
  final stem = stemBeforeNumberedChoices(question);
  if (!stem.contains('곱의 법칙으로 세')) return null;
  for (final choice in numberedChoiceLines(question)) {
    final parsed = parsePathFindingQuestion(choice);
    if (parsed != null) return parsed;
  }
  return null;
}

/// 발문이 “곱의 법칙으로 세는” 고르기일 때, 상의·하의 짝.
ProductClothesCounts? productRuleClothesCounts(String question) {
  final stem = stemBeforeNumberedChoices(question);
  if (!stem.contains('곱의 법칙으로 세')) return null;
  final tops = RegExp(r'상의\s*(\d+)벌');
  final bottoms = RegExp(r'하의\s*(\d+)벌');
  for (final choice in numberedChoiceLines(question)) {
    final row = tops.firstMatch(choice);
    final col = bottoms.firstMatch(choice);
    if (row == null || col == null) continue;
    final rowCount = int.parse(row.group(1)!);
    final colCount = int.parse(col.group(1)!);
    if (rowCount < 1 || colCount < 1 || rowCount > 8 || colCount > 8) {
      continue;
    }
    return ProductClothesCounts(tops: rowCount, bottoms: colCount);
  }
  return null;
}

/// `A→B n가지·B→C m가지, 또는 A→D …` 두 갈래 이상.
AlternativeRoutesExtras? parseAlternativeRoutes(String question) {
  if (!question.contains('또는')) return null;
  final normalized = question.replaceAll(' ', '');
  final pattern = RegExp(r'A→([B-Z])(\d+)가지[·.,]*\1→([A-Z])(\d+)가지');
  final routes = <AlternativeRouteCounts>[];
  final seen = <String>{};
  for (final match in pattern.allMatches(normalized)) {
    final via = match.group(1)!;
    if (!seen.add(via)) continue;
    routes.add(
      AlternativeRouteCounts(
        via: via,
        dest: match.group(3)!,
        first: int.parse(match.group(2)!),
        second: int.parse(match.group(4)!),
      ),
    );
  }
  if (routes.length < 2) return null;
  return AlternativeRoutesExtras(routes: routes);
}
