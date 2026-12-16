import 'package:morpheusmath/features/korean/domain/korean_exam_problem_types.dart';

/// 지문 분석에서 뽑은 구조. 문제 유형 선택·검사에 쓴다.
enum KoreanStructureKind {
  explanation,
  argument,
  viewpointConflict,
  causeProcess,
}

class KoreanViewpoint {
  const KoreanViewpoint({
    required this.holder,
    required this.claim,
    this.isMainClaim = false,
    this.segmentIndex,
    this.evidence = const [],
  });

  final String holder;
  final String claim;
  final bool isMainClaim;
  final int? segmentIndex;
  final List<String> evidence;

  Map<String, dynamic> toJson() => {
        'holder': holder,
        'claim': claim,
        'isMainClaim': isMainClaim,
        if (segmentIndex != null) 'segmentIndex': segmentIndex,
        if (evidence.isNotEmpty) 'evidence': evidence,
      };
}

class KoreanPassageStructure {
  const KoreanPassageStructure({
    required this.kind,
    required this.structureLabel,
    this.viewpoints = const [],
    this.mainClaim = '',
    this.mainClaimSentenceIndex,
    this.hasMainClaim = false,
  });

  final KoreanStructureKind kind;
  final String structureLabel;
  final List<KoreanViewpoint> viewpoints;
  final String mainClaim;
  final int? mainClaimSentenceIndex;
  final bool hasMainClaim;

  bool get isValid {
    switch (kind) {
      case KoreanStructureKind.viewpointConflict:
        return viewpoints.length >= 2;
      case KoreanStructureKind.argument:
        return hasMainClaim || mainClaim.trim().isNotEmpty;
      case KoreanStructureKind.explanation:
      case KoreanStructureKind.causeProcess:
        return structureLabel.trim().isNotEmpty;
    }
  }

  bool get allowsViewpointCompare => viewpoints.length >= 2;

  bool get allowsCritique =>
      kind == KoreanStructureKind.argument &&
      (hasMainClaim || mainClaim.trim().isNotEmpty);

  List<String> get claimTexts {
    final texts = <String>[
      for (final view in viewpoints)
        if (view.claim.trim().isNotEmpty) view.claim.trim(),
      if (mainClaim.trim().isNotEmpty) mainClaim.trim(),
    ];
    return texts;
  }

  Map<String, dynamic> toJson() => {
        'structureType': kindToId(kind),
        'structureLabel': structureLabel,
        'hasMainClaim': hasMainClaim,
        'mainClaim': mainClaim,
        if (mainClaimSentenceIndex != null)
          'mainClaimSentenceIndex': mainClaimSentenceIndex,
        'viewpoints': [for (final view in viewpoints) view.toJson()],
      };

  static const fallbackTypeIds = [
    'inference',
    'context_vocab',
    'cause_process',
  ];

  static const structureSensitiveTypeIds = {
    'viewpoint_compare',
    'critique',
  };

  static String kindToId(KoreanStructureKind kind) => switch (kind) {
        KoreanStructureKind.explanation => 'explanation',
        KoreanStructureKind.argument => 'argument',
        KoreanStructureKind.viewpointConflict => 'viewpointConflict',
        KoreanStructureKind.causeProcess => 'causeProcess',
      };

  static KoreanStructureKind? kindFromId(String raw) {
    switch (raw.trim()) {
      case 'explanation':
      case '설명':
      case '설명문':
        return KoreanStructureKind.explanation;
      case 'argument':
      case '논증':
      case '논설문':
        return KoreanStructureKind.argument;
      case 'viewpointConflict':
      case '견해대립':
      case '견해 대립':
      case '대립':
        return KoreanStructureKind.viewpointConflict;
      case 'causeProcess':
      case '인과':
      case '과정':
      case '인과·과정':
      case '인과과정':
        return KoreanStructureKind.causeProcess;
      default:
        return null;
    }
  }

  static KoreanPassageStructure? fromBanks(Map<String, dynamic>? banks) {
    final analysis = banks?['analysis'];
    if (analysis is! Map) return null;
    final map = Map<String, dynamic>.from(analysis);
    final direct = tryParse(map['passageStructure']);
    if (direct != null && direct.isValid) return direct;
    final summary = map['passageSummary'];
    if (summary is Map) {
      return fromSummary(Map<String, dynamic>.from(summary));
    }
    return null;
  }

  static bool isReady(Map<String, dynamic>? banks) {
    final structure = fromBanks(banks);
    return structure != null && structure.isValid;
  }

  static KoreanPassageStructure? fromSummary(Map<String, dynamic> summary) {
    final direct = tryParse(summary['passageStructure']);
    if (direct != null && direct.isValid) return direct;
    return _fromLegacySummary(summary);
  }

  static KoreanPassageStructure? tryParse(dynamic raw) {
    if (raw is! Map) return null;
    final map = Map<String, dynamic>.from(raw);
    final kind = kindFromId((map['structureType'] ?? map['structureLabel'] ?? '')
        .toString());
    if (kind == null) return null;
    final viewpoints = _parseViewpoints(map['viewpoints']);
    final mainClaim = (map['mainClaim'] ?? map['thesis'] ?? '').toString().trim();
    final hasMainClaim = map['hasMainClaim'] == true ||
        viewpoints.any((view) => view.isMainClaim) ||
        mainClaim.isNotEmpty;
    final label = (map['structureLabel'] ?? _labelFor(kind)).toString().trim();
    final structure = KoreanPassageStructure(
      kind: kind,
      structureLabel: label.isEmpty ? _labelFor(kind) : label,
      viewpoints: viewpoints,
      mainClaim: mainClaim,
      mainClaimSentenceIndex:
          (map['mainClaimSentenceIndex'] as num?)?.toInt(),
      hasMainClaim: hasMainClaim,
    );
    return structure.isValid ? structure : null;
  }

  static KoreanPassageStructure? _fromLegacySummary(Map<String, dynamic> summary) {
    final thesis = (summary['structure'] is Map)
        ? (summary['structure']['thesis'] ?? '').toString().trim()
        : '';
    final claims = <KoreanViewpoint>[];
    final rawClaims = summary['coreClaims'];
    if (rawClaims is List) {
      for (final item in rawClaims.whereType<Map>()) {
        final claim = (item['claim'] ?? '').toString().trim();
        if (claim.isEmpty) continue;
        claims.add(
          KoreanViewpoint(
            holder: (item['holder'] ?? '필자').toString().trim().isEmpty
                ? '필자'
                : (item['holder'] ?? '필자').toString().trim(),
            claim: claim,
            isMainClaim: item['isMainClaim'] == true || claims.isEmpty,
            segmentIndex: (item['segmentIndex'] as num?)?.toInt(),
            evidence: [
              if ((item['evidence'] ?? '').toString().trim().isNotEmpty)
                (item['evidence'] ?? '').toString().trim(),
            ],
          ),
        );
      }
    }
    if (thesis.isEmpty && claims.isEmpty) return null;
    final kind = claims.length >= 2
        ? KoreanStructureKind.argument
        : KoreanStructureKind.explanation;
    final structure = KoreanPassageStructure(
      kind: kind,
      structureLabel: _labelFor(kind),
      viewpoints: claims,
      mainClaim: thesis.isNotEmpty ? thesis : (claims.isEmpty ? '' : claims.first.claim),
      mainClaimSentenceIndex:
          claims.isEmpty ? null : claims.first.segmentIndex,
      hasMainClaim: thesis.isNotEmpty || claims.isNotEmpty,
    );
    return structure.isValid ? structure : null;
  }

  static List<KoreanViewpoint> _parseViewpoints(dynamic raw) {
    if (raw is! List) return const [];
    final result = <KoreanViewpoint>[];
    for (final item in raw.whereType<Map>()) {
      final claim = (item['claim'] ?? item['view'] ?? item['statement'] ?? '')
          .toString()
          .trim();
      if (claim.isEmpty) continue;
      final evidenceRaw = item['evidence'];
      final evidence = <String>[];
      if (evidenceRaw is List) {
        evidence.addAll(
          evidenceRaw.map((e) => e.toString().trim()).where((e) => e.isNotEmpty),
        );
      } else if ((evidenceRaw ?? '').toString().trim().isNotEmpty) {
        evidence.add(evidenceRaw.toString().trim());
      }
      result.add(
        KoreanViewpoint(
          holder: (item['holder'] ?? item['speaker'] ?? '필자').toString().trim(),
          claim: claim,
          isMainClaim: item['isMainClaim'] == true || item['mainClaim'] == true,
          segmentIndex: (item['segmentIndex'] as num?)?.toInt() ??
              (item['evidenceSentenceIndex'] as num?)?.toInt(),
          evidence: evidence,
        ),
      );
    }
    return result;
  }

  static String _labelFor(KoreanStructureKind kind) => switch (kind) {
        KoreanStructureKind.explanation => '설명',
        KoreanStructureKind.argument => '논증',
        KoreanStructureKind.viewpointConflict => '견해대립',
        KoreanStructureKind.causeProcess => '인과·과정',
      };
}

/// 분석 구조에 따라 유형을 고르거나 대체하고, 생성 결과를 검사한다.
abstract final class KoreanTypeSelector {
  KoreanTypeSelector._();

  static const substitutes = KoreanPassageStructure.fallbackTypeIds;

  static String resolve(String requestedId, KoreanPassageStructure structure) {
    if (requestedId == 'viewpoint_compare' && !structure.allowsViewpointCompare) {
      return _firstAvailableSubstitute(structure);
    }
    if (requestedId == 'critique' && !structure.allowsCritique) {
      return _firstAvailableSubstitute(structure);
    }
    if (requestedId == 'cause_process' &&
        structure.kind != KoreanStructureKind.causeProcess &&
        structure.kind != KoreanStructureKind.argument &&
        structure.kind != KoreanStructureKind.explanation) {
      return 'inference';
    }
    return requestedId;
  }

  static String _firstAvailableSubstitute(KoreanPassageStructure structure) {
    if (structure.kind == KoreanStructureKind.causeProcess) {
      return 'cause_process';
    }
    return 'inference';
  }

  static bool optionsMatchAnalysis({
    required Map<String, dynamic> question,
    required KoreanPassageStructure structure,
    required String typeId,
  }) {
    if (!KoreanPassageStructure.structureSensitiveTypeIds.contains(typeId)) {
      return true;
    }
    final claims = structure.claimTexts;
    if (claims.isEmpty) return false;
    final options = (question['options'] as List? ?? [])
        .map((e) => e.toString())
        .toList();
    if (options.isEmpty) return false;
    return options.any((option) => overlapsAnyClaim(option, claims));
  }

  static List<Map<String, dynamic>> retainValidQuestions({
    required List<Map<String, dynamic>> questions,
    required KoreanPassageStructure structure,
    required String typeId,
  }) {
    return [
      for (final question in questions)
        if (optionsMatchAnalysis(
          question: question,
          structure: structure,
          typeId: typeId,
        ))
          question,
    ];
  }

  static String? blockReason(Map<String, dynamic>? banks) {
    if (!KoreanPassageStructure.isReady(banks)) {
      return '문제 생성 전에 지문 분석을 먼저 끝내야 합니다. 분석 결과가 없거나 구조 정보가 깨졌으면 분석을 다시 실행해 주세요.';
    }
    return null;
  }

  static bool overlapsAnyClaim(String option, List<String> claims) {
    final optionNorm = _normalize(option);
    if (optionNorm.length < 2) return false;
    for (final claim in claims) {
      final claimNorm = _normalize(claim);
      if (claimNorm.length < 2) continue;
      if (optionNorm.contains(claimNorm) || claimNorm.contains(optionNorm)) {
        return true;
      }
      if (_sharedTokenCount(optionNorm, claimNorm) >= 2) return true;
      if (_hasLongSharedChunk(optionNorm, claimNorm)) return true;
    }
    return false;
  }

  static String _normalize(String value) =>
      value.replaceAll(RegExp(r'\s+'), ' ').trim();

  static int _sharedTokenCount(String a, String b) {
    final tokensA = _tokens(a);
    final tokensB = _tokens(b);
    return tokensA.where(tokensB.contains).length;
  }

  static bool _hasLongSharedChunk(String a, String b) {
    const minLen = 4;
    if (a.length < minLen || b.length < minLen) return false;
    for (var i = 0; i <= a.length - minLen; i++) {
      final chunk = a.substring(i, i + minLen);
      if (RegExp(r'^[가-힣]{4}').hasMatch(chunk) && b.contains(chunk)) {
        return true;
      }
    }
    return false;
  }

  static Set<String> _tokens(String value) {
    return RegExp(r'[가-힣]{2,}')
        .allMatches(value)
        .map((m) => m.group(0)!)
        .toSet();
  }

  static List<String> recommendedIdsFor(KoreanPassageStructure structure) {
    final ids = [
      'theme',
      'content_match',
      'blank',
      'inference',
      'context_vocab',
      'structure',
    ];
    if (structure.kind == KoreanStructureKind.causeProcess ||
        structure.kind == KoreanStructureKind.explanation ||
        structure.kind == KoreanStructureKind.argument) {
      ids.add('cause_process');
    }
    if (structure.allowsViewpointCompare) ids.add('viewpoint_compare');
    if (structure.allowsCritique) ids.add('critique');
    if (!ids.contains('viewpoint')) ids.add('viewpoint');
    return ids;
  }

  static KoreanExamProblemType? typeOrNull(String id) =>
      KoreanExamProblemCatalog.byId(id);
}
