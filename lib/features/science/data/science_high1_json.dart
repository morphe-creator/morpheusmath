import 'dart:convert';
import 'dart:math' show Random;

import 'package:flutter/foundation.dart'
    show ErrorDescription, FlutterError, FlutterErrorDetails, visibleForTesting;
import 'package:flutter/services.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/domain/science_ox.dart';
import 'package:morpheusmath/features/science/domain/science_statement.dart';

class ScienceHigh1UnitContent {
  const ScienceHigh1UnitContent({
    required this.unitId,
    required this.unitNo,
    required this.title,
    required this.pagesByTopic,
    required this.practiceByTopic,
    required this.examByTopic,
    required this.advancedByTopic,
    required this.statementsByTopic,
    required this.figuresById,
  });

  final String unitId;
  final int unitNo;
  final String title;
  final Map<String, List<ScienceDualPage>> pagesByTopic;
  final Map<String, List<SciencePredictItem>> practiceByTopic;
  final Map<String, List<SciencePredictItem>> examByTopic;
  final Map<String, List<SciencePredictItem>> advancedByTopic;
  final Map<String, List<ScienceStatement>> statementsByTopic;
  final Map<String, ScienceFigure> figuresById;
}

/// 자료별 O/X 지문 묶음(시범 단원)과 그 단원의 추가 심화 문항.
class ScienceHigh1OxContent {
  const ScienceHigh1OxContent({
    required this.setsByTopic,
    required this.advancedByTopic,
    this.replaceAdvancedTopics = const {},
  });

  final Map<String, List<ScienceOxSet>> setsByTopic;
  final Map<String, List<SciencePredictItem>> advancedByTopic;

  /// 심화를 이 파일의 문항으로 통째로 바꾸는 토픽. 이 토픽은 예전 심화를 쓰지 않으며,
  /// 이 파일에 심화가 없으면 심화가 0개다(심화는 토픽마다 선택).
  final Set<String> replaceAdvancedTopics;
}

/// 고1 통합과학2 JSON을 자산에서 읽고 기존 과학 화면 모델로 연결한다.
class ScienceHigh1Json {
  ScienceHigh1Json._();

  static const supportedSchemaVersion = '1.0';
  static const _assetRoot = 'assets/science/high1';
  static const excludedFigureIds = <String>{};

  static const Map<String, String> _topicAssets = {
    'IS2-CD-01': '$_assetRoot/data/U01.json',
    'IS2-CD-02': '$_assetRoot/data/U01.json',
    'IS2-CD-03': '$_assetRoot/data/U01.json',
    'IS2-CD-04': '$_assetRoot/data/U01.json',
    'IS2-CD-05': '$_assetRoot/data/U02.json',
    'IS2-CD-06': '$_assetRoot/data/U02.json',
    'IS2-CD-07': '$_assetRoot/data/U02.json',
    'IS2-CD-08': '$_assetRoot/data/U03.json',
    'IS2-CD-09': '$_assetRoot/data/U03.json',
    'IS2-CD-10': '$_assetRoot/data/U03.json',
    'IS2-EE-01': '$_assetRoot/data/U04.json',
    'IS2-EE-02': '$_assetRoot/data/U04.json',
    'IS2-EE-03': '$_assetRoot/data/U04.json',
    'IS2-EE-04': '$_assetRoot/data/U05.json',
    'IS2-EE-05': '$_assetRoot/data/U05.json',
    'IS2-EE-06': '$_assetRoot/data/U06.json',
    'IS2-EE-07': '$_assetRoot/data/U06.json',
    'IS2-EE-08': '$_assetRoot/data/U06.json',
    'IS2-EE-09': '$_assetRoot/data/U06.json',
    'IS2-FS-01': '$_assetRoot/data/U07.json',
    'IS2-FS-02': '$_assetRoot/data/U07.json',
    'IS2-FS-03': '$_assetRoot/data/U07.json',
    'IS2-FS-04': '$_assetRoot/data/U07.json',
  };

  static const _advancedAsset = '$_assetRoot/data/U02_advanced.json';

  /// 연습(O/X)에 한 번에 내는 문항 수. 통합사회 연습 회차(20문항)와 맞춘다.
  static const oxPracticeSessionSize = 20;

  /// 실전에서 O/X 지문으로 새로 만들어 내는 5지선다 문항 수.
  static const oxExamGeneratedCount = 10;

  /// 자료별 O/X 묶음이 있는 토픽(시범). 없는 토픽은 기존 연습·실전을 그대로 쓴다.
  static const Map<String, String> _oxAssets = {
    'IS2-CD-01': '$_assetRoot/data/U01_ox.json',
  };
  static final Map<String, ScienceHigh1OxContent> _oxLoaded = {};
  static final Map<String, Future<ScienceHigh1UnitContent>> _loads = {};
  static ScienceHigh1UnitContent? _advancedSupplement;

  static bool isHigh1Topic(String topicId) => _topicAssets.containsKey(topicId);

  static bool isHigh1Level(String levelId) {
    final topic = _topicFromLevel(levelId);
    return isHigh1Topic(topic);
  }

  static Future<ScienceHigh1UnitContent> loadTopic(String topicId) {
    final asset = _topicAssets[topicId];
    if (asset == null) {
      throw ArgumentError.value(topicId, 'topicId', '고1 통합과학2 토픽이 아닙니다.');
    }
    return _loads.putIfAbsent(asset, () => _loadAsset(asset));
  }

  /// 단원(1~7)의 인포그래픽 목록. '인포그래픽 모아보기' 화면이 쓴다.
  /// 그림 파일이 없는 그림(심화 보충 등)은 뺀다.
  static Future<List<ScienceFigure>> figuresForUnit(int unitNo) async {
    final asset = '$_assetRoot/data/U${unitNo.toString().padLeft(2, '0')}.json';
    if (!_topicAssets.containsValue(asset)) {
      throw ArgumentError.value(unitNo, 'unitNo', '고1 통합과학2 단원이 아닙니다.');
    }
    final unit = await _loads.putIfAbsent(asset, () => _loadAsset(asset));
    return [
      for (final figure in unit.figuresById.values)
        if (figure.asset.isNotEmpty) figure,
    ];
  }

  static Future<void> loadForLevel(String levelId) async {
    final topic = _topicFromLevel(levelId);
    await loadTopic(topic);
    await loadOx(topic);
    if (levelId == 'IS2-CD-06-A' && _advancedSupplement == null) {
      _advancedSupplement = await _loadAsset(
        _advancedAsset,
        includeFigureAssets: false,
      );
    }
  }

  static Future<List<ScienceHigh1UnitContent>> loadAll() async {
    final assets = _topicAssets.values.toSet().toList()..sort();
    final units = <ScienceHigh1UnitContent>[];
    for (final asset in assets) {
      units.add(await _loads.putIfAbsent(asset, () => _loadAsset(asset)));
    }
    _validateGlobalIds(units);
    return units;
  }

  static List<ScienceDualPage> pagesForTopic(String topicId) =>
      _loadedUnit(topicId)?.pagesByTopic[topicId] ?? const [];

  static List<ScienceStatement> statementsForTopic(String topicId) =>
      _loadedUnit(topicId)?.statementsByTopic[topicId] ?? const [];

  /// 레벨의 문항. O/X 묶음이 있는 토픽은 연습=O/X 회차, 실전=기존 문항+O/X에서 뽑은
  /// 5지선다, 심화=기존+모의고사형 추가 문항이다. [random]을 주면 재현된다.
  static List<SciencePredictItem> itemsForLevel(
    String levelId, {
    Random? random,
  }) {
    final topic = _topicFromLevel(levelId);
    final unit = _loadedUnit(topic);
    if (unit == null) return const [];
    final ox = _oxFor(topic);
    final oxSets = ox?.setsByTopic[topic] ?? const <ScienceOxSet>[];
    if (levelId.endsWith('-X')) {
      final base = unit.examByTopic[topic] ?? const <SciencePredictItem>[];
      if (oxSets.isEmpty) return base;
      return [
        ...base,
        ...ScienceOxBuilder.examItems(
          oxSets,
          count: oxExamGeneratedCount,
          random: random,
        ),
      ];
    }
    if (levelId.endsWith('-A')) {
      final replace = ox?.replaceAdvancedTopics.contains(topic) ?? false;
      final base = [
        if (!replace)
          ...(unit.advancedByTopic[topic] ?? const <SciencePredictItem>[]),
        ...(ox?.advancedByTopic[topic] ?? const <SciencePredictItem>[]),
      ];
      if (levelId != 'IS2-CD-06-A') return base;
      final extra =
          _advancedSupplement?.advancedByTopic['IS2-AD-01'] ??
          const <SciencePredictItem>[];
      return [...base, ...extra];
    }
    final practice =
        unit.practiceByTopic[topic] ?? const <SciencePredictItem>[];
    if (oxSets.isEmpty) return practice;
    // 연습은 O/X가 중심이고, 기존 5지선다는 '대표 연결'로 뒤에 붙인다.
    return [
      ...ScienceOxBuilder.practiceSession(
        oxSets,
        count: oxPracticeSessionSize,
        random: random,
      ),
      ...practice,
    ];
  }

  /// 자료별 O/X 묶음(없으면 빈 목록). [loadOx] 또는 [loadForLevel] 뒤에 쓴다.
  static List<ScienceOxSet> oxSetsForTopic(String topicId) =>
      _oxFor(topicId)?.setsByTopic[topicId] ?? const [];

  static bool hasOxSets(String topicId) => _oxAssets.containsKey(topicId);

  static ScienceHigh1OxContent? _oxFor(String topicId) {
    final asset = _oxAssets[topicId];
    return asset == null ? null : _oxLoaded[asset];
  }

  static Future<ScienceHigh1OxContent?> loadOx(String topicId) async {
    final asset = _oxAssets[topicId];
    if (asset == null) return null;
    final cached = _oxLoaded[asset];
    if (cached != null) return cached;
    final raw = await rootBundle.loadString(asset);
    final content = parseOx(jsonDecode(raw), source: asset);
    _oxLoaded[asset] = content;
    return content;
  }

  /// O/X 묶음 JSON을 읽는다. 모양이 틀리면 어느 지문인지 알려 주는 [FormatException].
  @visibleForTesting
  static ScienceHigh1OxContent parseOx(
    dynamic decoded, {
    required String source,
  }) {
    final root = _map(decoded, source);
    final schema = _text(root['schemaVersion']);
    if (schema != supportedSchemaVersion) {
      throw FormatException('$source: 지원하지 않는 schemaVersion $schema');
    }
    final sets = <String, List<ScienceOxSet>>{};
    final ids = <String>{};
    for (final row in _mapList(root['oxSets'], '$source.oxSets')) {
      final setId = _requiredText(row['setId'], '$source.oxSets.setId');
      if (!ids.add(setId)) throw FormatException('$source: 중복 id $setId');
      final topicId = _requiredText(row['topicId'], '$setId.topicId');
      if (!_topicAssets.containsKey(topicId)) {
        throw FormatException('$setId: 알 수 없는 토픽 $topicId');
      }
      // 자료는 `materials: [{text, table}, …]`(자료1, 자료2…) 또는 예전 `material` 하나.
      final materialRows = row['materials'] is List
          ? _mapList(row['materials'], '$setId.materials')
          : [
              if (row['material'] is Map)
                _map(row['material'], '$setId.material'),
            ];
      final materials = [
        for (final m in materialRows)
          ScienceMaterial(
            text: _text(m['text']),
            table: _tableFrom(m['table']),
          ),
      ];
      if (materials.isEmpty || materials.any((m) => m.isEmpty)) {
        throw FormatException('$setId: 자료(materials)가 비어 있습니다.');
      }
      final statements = <ScienceOxStatement>[];
      for (final s in _mapList(row['statements'], '$setId.statements')) {
        final id = _requiredText(s['id'], '$setId.statements.id');
        if (!ids.add(id)) throw FormatException('$source: 중복 id $id');
        final isTrue = s['isTrue'];
        if (isTrue is! bool) {
          throw FormatException('$id: isTrue가 true/false가 아닙니다.');
        }
        final text = _requiredText(s['text'], '$id.text');
        final correction = _text(s['correction']);
        if (!isTrue && correction.isEmpty) {
          throw FormatException('$id: 틀린 지문에는 correction이 필요합니다.');
        }
        statements.add(
          ScienceOxStatement(
            id: id,
            text: text,
            isTrue: isTrue,
            reason: _requiredText(s['reason'], '$id.reason'),
            correction: correction,
            difficulty: _requiredText(s['difficulty'], '$id.difficulty'),
            facet: _requiredText(s['facet'], '$id.facet'),
          ),
        );
      }
      _validateOxStatements(setId, statements);
      (sets[topicId] ??= []).add(
        ScienceOxSet(
          setId: setId,
          topicId: topicId,
          conceptRef: _requiredText(row['conceptRef'], '$setId.conceptRef'),
          title: _requiredText(row['title'], '$setId.title'),
          figureId: _nullableText(row['figureId']),
          materials: List.unmodifiable(materials),
          statements: List.unmodifiable(statements),
        ),
      );
    }
    final advanced = _itemsByTopic(
      root['advanced'] ?? const <dynamic>[],
      '$source.advanced',
      const <String, ScienceFigure>{},
    );
    for (final item in [for (final list in advanced.values) ...list]) {
      if (!ids.add(item.id)) {
        throw FormatException('$source: 중복 id ${item.id}');
      }
    }
    final replace = <String>{
      for (final v in (root['replaceAdvancedTopics'] as List? ?? const []))
        _requiredText(v, '$source.replaceAdvancedTopics'),
    };
    for (final topic in replace) {
      if (!sets.containsKey(topic)) {
        throw FormatException('$source: replaceAdvancedTopics의 $topic에 oxSets가 없습니다.');
      }
    }
    return ScienceHigh1OxContent(
      setsByTopic: {
        for (final e in sets.entries) e.key: List.unmodifiable(e.value),
      },
      advancedByTopic: advanced,
      replaceAdvancedTopics: Set.unmodifiable(replace),
    );
  }

  /// 실전 5지선다를 만들 수 있어야 한다: 옳은 지문과 틀린 지문이 각각 서로 다른
  /// facet 4개 이상, 같은 문장 중복 없음, 내부 id가 글에 새어 나오지 않음.
  static void _validateOxStatements(
    String setId,
    List<ScienceOxStatement> statements,
  ) {
    if (statements.length < 8) {
      throw FormatException('$setId: 지문이 ${statements.length}개뿐입니다(8개 이상).');
    }
    for (final truth in [true, false]) {
      final facets = {
        for (final s in statements)
          if (s.isTrue == truth) s.facet,
      };
      if (facets.length < 4) {
        throw FormatException(
          '$setId: ${truth ? '옳은' : '틀린'} 지문의 facet이 ${facets.length}종뿐입니다(4종 이상).',
        );
      }
    }
    final texts = <String>{};
    final leak = RegExp(r'\b(?:ST|OX|OXS|OXX)-[A-Z0-9-]+');
    for (final s in statements) {
      if (!texts.add(s.text)) {
        throw FormatException('$setId: 같은 지문이 두 번 있습니다 ${s.text}');
      }
      for (final field in [s.text, s.reason, s.correction]) {
        if (leak.hasMatch(field)) {
          throw FormatException('${s.id}: 내부 id가 사용자 글에 들어 있습니다.');
        }
      }
    }
  }

  static ScienceHigh1UnitContent? _loadedUnit(String topicId) {
    final asset = _topicAssets[topicId];
    if (asset == null) return null;
    // Future의 결과를 동기로 꺼낼 수 없으므로 로드 완료 시 별도 캐시에 넣는다.
    return _completed[asset];
  }

  static final Map<String, ScienceHigh1UnitContent> _completed = {};

  static Future<ScienceHigh1UnitContent> _loadAsset(
    String asset, {
    bool includeFigureAssets = true,
  }) async {
    final raw = await rootBundle.loadString(asset);
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw FormatException('$asset: JSON 최상위가 객체가 아닙니다.');
    }
    final unit = await _parseUnit(
      decoded,
      source: asset,
      includeFigureAssets: includeFigureAssets,
    );
    _completed[asset] = unit;
    return unit;
  }

  static Future<ScienceHigh1UnitContent> _parseUnit(
    Map<String, dynamic> root, {
    required String source,
    required bool includeFigureAssets,
  }) async {
    final schema = _text(root['schemaVersion']);
    if (schema != supportedSchemaVersion) {
      throw FormatException('$source: 지원하지 않는 schemaVersion $schema');
    }
    final unitMap = _map(root['unit'], '$source.unit');
    final unitId = _requiredText(unitMap['unitId'], '$source.unit.unitId');
    final unitNo = _integer(unitMap['unitNo'], '$source.unit.unitNo');
    final title = _requiredText(unitMap['title'], '$source.unit.title');

    final figureRows = _mapList(root['figures'], '$source.figures');
    final figures = <String, ScienceFigure>{};
    for (final row in figureRows) {
      final id = _requiredText(row['figureId'], '$source.figures.figureId');
      if (figures.containsKey(id)) {
        throw FormatException('$source: 중복 그림 id $id');
      }
      figures[id] = await _figureFromRow(row, id, includeFigureAssets);
    }

    // 단원 전체 개념도(-MAP 긴 그림, -SUM 한 장 요약)는 본문 그림 번호와 따로 두고,
    // afterTopicId/afterSectionNo 쪽에 붙은 마지막 칸의 그림 버튼 뒤에 이어 붙인다.
    final overviewByPage = <String, List<ScienceFigure>>{};
    for (final row in _mapList(
      root['overviewFigures'],
      '$source.overviewFigures',
    )) {
      final id = _requiredText(
        row['figureId'],
        '$source.overviewFigures.figureId',
      );
      if (figures.containsKey(id)) {
        throw FormatException('$source: 중복 그림 id $id');
      }
      final figure = await _figureFromRow(row, id, includeFigureAssets);
      figures[id] = figure;
      final topicId = _requiredText(row['afterTopicId'], '$id.afterTopicId');
      final sectionNo = _integer(row['afterSectionNo'], '$id.afterSectionNo');
      (overviewByPage['$topicId#$sectionNo'] ??= []).add(figure);
    }

    final pagesByTopic = <String, List<ScienceDualPage>>{};
    final seenTopicIds = <String>{};
    for (final topic in _mapList(root['topics'], '$source.topics')) {
      final topicId = _requiredText(topic['topicId'], '$source.topics.topicId');
      if (!seenTopicIds.add(topicId)) {
        throw FormatException('$source: 중복 토픽 id $topicId');
      }
      final pages = <ScienceDualPage>[];
      for (final section in _mapList(topic['sections'], '$topicId.sections')) {
        final sectionNo = _integer(section['sectionNo'], '$topicId.sectionNo');
        final pageKey = '$topicId#$sectionNo';
        pages.add(
          _pageFromSection(
            topicId,
            section,
            figures,
            overviewFigures: overviewByPage.remove(pageKey) ?? const [],
          ),
        );
      }
      pagesByTopic[topicId] = List.unmodifiable(pages);
    }

    if (overviewByPage.isNotEmpty) {
      throw FormatException(
        '$source: 개념도를 붙일 칸이 없습니다 ${overviewByPage.keys.join(', ')}',
      );
    }

    final practice = _itemsByTopic(
      root['practiceMc'],
      '$source.practiceMc',
      figures,
    );
    final exam = _itemsByTopic(root['exam'], '$source.exam', figures);
    final advanced = _itemsByTopic(
      root['advanced'],
      '$source.advanced',
      figures,
    );
    final statements = _statementsByTopic(
      root['statements'],
      '$source.statements',
      figures,
    );

    _validateUniqueContentIds(
      source,
      practice: practice,
      exam: exam,
      advanced: advanced,
      statements: statements,
    );
    return ScienceHigh1UnitContent(
      unitId: unitId,
      unitNo: unitNo,
      title: title,
      pagesByTopic: Map.unmodifiable(pagesByTopic),
      practiceByTopic: Map.unmodifiable(practice),
      examByTopic: Map.unmodifiable(exam),
      advancedByTopic: Map.unmodifiable(advanced),
      statementsByTopic: Map.unmodifiable(statements),
      figuresById: Map.unmodifiable(figures),
    );
  }

  static Future<ScienceFigure> _figureFromRow(
    Map<String, dynamic> row,
    String id,
    bool includeFigureAssets,
  ) async {
    final excluded = excludedFigureIds.contains(id) || !includeFigureAssets;
    final labelData = excluded ? null : await _loadLabels(id);
    return ScienceFigure(
      asset: excluded ? '' : '$_assetRoot/infographics/$id.webp',
      placeholder: _text(row['slot']).isNotEmpty
          ? _text(row['slot'])
          : _text(row['title']),
      caption: _text(row['title']),
      canvasWidth: labelData?.width,
      canvasHeight: labelData?.height,
      labels: labelData?.labels ?? const [],
    );
  }

  static ScienceDualPage _pageFromSection(
    String topicId,
    Map<String, dynamic> section,
    Map<String, ScienceFigure> figures, {
    List<ScienceFigure> overviewFigures = const [],
  }) {
    final sectionNo = _integer(section['sectionNo'], '$topicId.sectionNo');
    final point = _requiredText(section['point'], '$topicId#$sectionNo.point');
    final figureId = _text(section['figureId']);
    final sourceFigure = figures[figureId];
    final figureExplain = _text(section['figureExplain']);
    final pageFigures = <ScienceFigure>[];
    if (sourceFigure != null) {
      pageFigures.add(
        ScienceFigure(
          asset: sourceFigure.asset,
          remotePath: sourceFigure.remotePath,
          placeholder: sourceFigure.placeholder,
          caption: sourceFigure.caption,
          notes: sourceFigure.notes,
          takeaway: figureExplain,
          canvasWidth: sourceFigure.canvasWidth,
          canvasHeight: sourceFigure.canvasHeight,
          labels: sourceFigure.labels,
        ),
      );
    }
    pageFigures.addAll(overviewFigures);
    final checks = <ScienceShortCheck>[];
    final rawChecks = section['checks'];
    if (rawChecks is List) {
      for (var i = 0; i < rawChecks.length; i++) {
        final pair = rawChecks[i];
        if (pair is! List || pair.length < 2) {
          throw FormatException(
            '$topicId#$sectionNo.checks[$i]: 문제·정답 쌍이 아닙니다.',
          );
        }
        checks.add(
          ScienceShortCheck(
            id: '$topicId-SC-$sectionNo-${i + 1}',
            question: _requiredText(
              pair[0],
              '$topicId#$sectionNo.checks[$i][0]',
            ),
            answer: _requiredText(pair[1], '$topicId#$sectionNo.checks[$i][1]'),
            explanation: point,
          ),
        );
      }
    }
    final tables = <ScienceTheoryTable>[];
    final exampleTable = _tableFrom(section['examplesTable']);
    if (exampleTable != null) tables.add(exampleTable);
    return ScienceDualPage(
      title: _requiredText(section['title'], '$topicId#$sectionNo.title'),
      points: point,
      story: _strings(section['story']).join('\n\n'),
      glossary: _joinedOrNull([
        ..._strings(section['remember']),
        ..._strings(section['examples']),
        ..._strings(section['formulas']),
      ]),
      additionalExplanation: _joinedOrNull([
        ..._strings(section['why']),
        ..._strings(section['caution']),
      ]),
      tables: tables,
      figures: pageFigures,
      shortChecks: checks,
    );
  }

  static Map<String, List<SciencePredictItem>> _itemsByTopic(
    dynamic raw,
    String path,
    Map<String, ScienceFigure> figures,
  ) {
    final out = <String, List<SciencePredictItem>>{};
    for (final row in _mapList(raw, path)) {
      final topicId = _requiredText(row['topicId'], '$path.topicId');
      (out[topicId] ??= []).add(_itemFromJson(row, path, figures));
    }
    return {
      for (final entry in out.entries)
        entry.key: List.unmodifiable(entry.value),
    };
  }

  static SciencePredictItem _itemFromJson(
    Map<String, dynamic> row,
    String path,
    Map<String, ScienceFigure> figures,
  ) {
    final id = _requiredText(row['itemId'], '$path.itemId');
    final options = _mapList(row['options'], '$id.options');
    if (options.length != 5) {
      throw FormatException('$id: 보기가 ${options.length}개입니다.');
    }
    final answers = [
      for (var i = 0; i < options.length; i++)
        if (options[i]['isAnswer'] == true) i,
    ];
    if (answers.length != 1) {
      throw FormatException('$id: 정답 보기가 ${answers.length}개입니다.');
    }
    final choices = [
      for (final option in options)
        _requiredText(option['text'], '$id.options.text'),
    ];
    if (choices.toSet().length != choices.length) {
      throw FormatException('$id: 중복 보기가 있습니다.');
    }
    final declared = row['answerIndex'];
    if (declared is num && declared.toInt() != answers.single) {
      throw FormatException('$id: answerIndex와 isAnswer가 다릅니다.');
    }
    final tables = <ScienceTheoryTable>[];
    tables.addAll(_materialTables(row['material']));
    final materialText = _materialText(row['material']);
    // `materials`: 해설 칸의 「자료」 탭에 두는 자료(글·표). 문제 칸에는 쓰지 않는다.
    final materials = row['materials'] is List
        ? [
            for (final m in _mapList(row['materials'], '$id.materials'))
              ScienceMaterial(
                text: _text(m['text']),
                table: _tableFrom(m['table']),
              ),
          ]
        : const <ScienceMaterial>[];
    final figureRequired = row['figureRequired'] == true;
    final boxes = row['boxes'];
    if (boxes is List && boxes.isNotEmpty) {
      tables.add(
        ScienceTheoryTable(
          headers: const ['보기', '내용'],
          rows: [
            for (final value in boxes)
              if (value is Map) [_text(value['label']), _text(value['text'])],
          ],
          columnFlex: ScienceTheoryTable.boxColumnFlex,
        ),
      );
    }
    final figureId = _text(row['figureId']);
    final figure = figures[figureId];
    final commentary = row['commentary'];
    final solution = commentary is Map
        ? _strings(commentary['solution'])
        : const <String>[];
    return SciencePredictItem(
      id: id,
      question: _questionText(
        _requiredText(row['stem'], '$id.stem'),
        materialText,
        figureRequired,
      ),
      choices: choices,
      correctIndex: answers.single,
      why: _requiredText(
        options[answers.single]['reason'],
        '$id.correct.reason',
      ),
      whyPoints: _joinedOrNull(solution),
      // 그림이 문제 풀이에 꼭 필요한 문항(figureRequired: true)만 그림을 붙인다.
      // 나머지 그림은 단원의 '인포그래픽 모아보기'에서 본다.
      imageAsset: figureRequired && figure != null && figure.asset.isNotEmpty
          ? figure.asset
          : null,
      tables: tables,
      materials: materials,
      wrongReasons: [
        for (var i = 0; i < options.length; i++)
          i == answers.single ? null : _text(options[i]['reason']),
      ],
      keepChoiceOrder: true,
    );
  }

  static Map<String, List<ScienceStatement>> _statementsByTopic(
    dynamic raw,
    String path,
    Map<String, ScienceFigure> figures,
  ) {
    final out = <String, List<ScienceStatement>>{};
    for (final row in _mapList(raw, path)) {
      final id = _requiredText(row['statementId'], '$path.statementId');
      final topicId = _requiredText(row['topicId'], '$id.topicId');
      final figureId = _text(row['figureId']);
      if (figureId.isNotEmpty && !figures.containsKey(figureId)) {
        throw FormatException('$id: 없는 그림 $figureId를 참조합니다.');
      }
      (out[topicId] ??= []).add(
        ScienceStatement(
          id: id,
          topicId: topicId,
          figureId: figureId.isEmpty ? null : figureId,
          problemTypeId: _nullableText(row['problemTypeId']),
          text: _requiredText(row['text'], '$id.text'),
          isTrue: row['isTrue'] == true,
          correction: _text(row['correction']),
          reason: _requiredText(row['reason'], '$id.reason'),
          difficulty: _text(row['difficulty']),
        ),
      );
    }
    return {
      for (final entry in out.entries)
        entry.key: List.unmodifiable(entry.value),
    };
  }

  static Future<_FigureLabelData?> _loadLabels(String id) async {
    final path = '$_assetRoot/labels/$id.json';
    try {
      final decoded = jsonDecode(await rootBundle.loadString(path));
      if (decoded is! Map<String, dynamic>) {
        throw FormatException('$path: 라벨 JSON 최상위가 객체가 아닙니다.');
      }
      final canvas = decoded['canvas'];
      if (canvas is! List || canvas.length < 2) {
        throw FormatException('$path: canvas가 [가로, 세로] 형식이 아닙니다.');
      }
      final labels = <ScienceFigureLabel>[];
      for (final row in _mapList(decoded['labels'], '$path.labels')) {
        labels.add(
          ScienceFigureLabel(
            text: _requiredText(row['text'], '$path.labels.text'),
            x: _number(row['x'], '$path.labels.x'),
            y: _number(row['y'], '$path.labels.y'),
            size: _number(row['size'], '$path.labels.size'),
            colorValue: _colorValue(_text(row['color'])),
            horizontalAlign: _text(row['ha']),
            verticalAlign: _text(row['va']),
            bold: row['bold'] == true,
          ),
        );
      }
      return _FigureLabelData(
        width: _number(canvas[0], '$path.canvas[0]'),
        height: _number(canvas[1], '$path.canvas[1]'),
        labels: List.unmodifiable(labels),
      );
    } catch (error, stack) {
      // 사용자 화면에는 영향이 없다(라벨 없이 그림만 보인다). 개발자가 볼 수 있게 앱의 오류 보고 경로로 넘긴다.
      _reportLabelError(path, error, stack);
      return null;
    }
  }

  static final Set<String> _reportedLabelPaths = <String>{};

  /// 라벨 읽기 실패를 FlutterError.onError(main.dart의 전역 오류 처리)로 한 번만 보낸다.
  /// 보고 중 예외가 나도 화면은 그대로 둔다.
  static void _reportLabelError(String path, Object error, StackTrace stack) {
    if (!_reportedLabelPaths.add(path)) return;
    try {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'science_high1_json',
          context: ErrorDescription('고1 통합과학2 그림 라벨을 읽지 못해 라벨 없이 표시합니다: $path'),
        ),
      );
    } catch (_) {}
  }

  @visibleForTesting
  static void resetLabelErrorReports() => _reportedLabelPaths.clear();

  @visibleForTesting
  static Future<int?> debugLoadLabelCount(String figureId) async =>
      (await _loadLabels(figureId))?.labels.length;

  static int _colorValue(String raw) {
    if (raw.toLowerCase() == 'white') return 0xFFFFFFFF;
    final hex = raw.replaceFirst('#', '');
    if (hex.length == 6) {
      return 0xFF000000 | (int.tryParse(hex, radix: 16) ?? 0x1F2937);
    }
    return 0xFF1F2937;
  }

  static void _validateUniqueContentIds(
    String source, {
    required Map<String, List<SciencePredictItem>> practice,
    required Map<String, List<SciencePredictItem>> exam,
    required Map<String, List<SciencePredictItem>> advanced,
    required Map<String, List<ScienceStatement>> statements,
  }) {
    final ids = <String>{};
    for (final item in [
      for (final list in practice.values) ...list,
      for (final list in exam.values) ...list,
      for (final list in advanced.values) ...list,
    ]) {
      if (!ids.add(item.id)) {
        throw FormatException('$source: 중복 문항 id ${item.id}');
      }
    }
    for (final statement in [for (final list in statements.values) ...list]) {
      if (!ids.add(statement.id)) {
        throw FormatException('$source: 중복 지문 id ${statement.id}');
      }
    }
  }

  static void _validateGlobalIds(List<ScienceHigh1UnitContent> units) {
    final ids = <String>{};
    for (final unit in units) {
      for (final id in [
        ...unit.pagesByTopic.keys,
        for (final list in unit.practiceByTopic.values)
          ...list.map((e) => e.id),
        for (final list in unit.examByTopic.values) ...list.map((e) => e.id),
        for (final list in unit.advancedByTopic.values)
          ...list.map((e) => e.id),
        for (final list in unit.statementsByTopic.values)
          ...list.map((e) => e.id),
      ]) {
        if (!ids.add(id)) throw FormatException('고1 JSON 전체 중복 id: $id');
      }
    }
  }

  /// 문항의 `material`은 표(목록), 그래프 자료(객체), 글 상자(문자열) 세 가지다.
  /// 그림 없이도 풀 수 있도록 자료의 수치와 글을 모두 화면에 옮긴다.
  static List<ScienceTheoryTable> _materialTables(dynamic raw) {
    if (raw is List) {
      final table = _tableFrom(raw);
      return table == null ? const [] : [table];
    }
    if (raw is Map) {
      return [
        for (final key in const ['data', 'extraTable']) ?_tableFrom(raw[key]),
      ];
    }
    return const [];
  }

  static String _materialText(dynamic raw) {
    if (raw is! String) return '';
    return raw.trim().replaceAll(RegExp(r'\s{2,}(?=\()'), '\n');
  }

  /// 그림을 보여 주지 않는 문항은 "[쉬움 · 그림 9]"의 그림 번호를 지운다.
  static String _stemWithoutFigureTag(String stem) => stem.replaceFirstMapped(
    RegExp(r'^\[([^\]]*?)\s*·\s*그림\s*\d+\s*\]'),
    (m) => '[${m.group(1)}]',
  );

  static String _questionText(String stem, String materialText, bool figure) {
    final text = figure ? stem : _stemWithoutFigureTag(stem);
    return materialText.isEmpty ? text : '$text\n\n$materialText';
  }

  static ScienceTheoryTable? _tableFrom(dynamic raw) {
    if (raw is! List || raw.length < 2 || raw.any((row) => row is! List)) {
      return null;
    }
    final rows = [
      for (final row in raw) [for (final cell in row as List) _text(cell)],
    ];
    return ScienceTheoryTable(headers: rows.first, rows: rows.skip(1).toList());
  }

  static String _topicFromLevel(String levelId) =>
      RegExp(r'-(?:T|P|X|A)$').hasMatch(levelId)
      ? levelId.substring(0, levelId.length - 2)
      : levelId;

  static Map<String, dynamic> _map(dynamic value, String path) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return value.map((key, value) => MapEntry(key.toString(), value));
    }
    throw FormatException('$path: 객체가 아닙니다.');
  }

  static List<Map<String, dynamic>> _mapList(dynamic value, String path) {
    if (value == null) return const [];
    if (value is! List) throw FormatException('$path: 목록이 아닙니다.');
    return [for (var i = 0; i < value.length; i++) _map(value[i], '$path[$i]')];
  }

  static List<String> _strings(dynamic value) {
    if (value is! List) return const [];
    return [for (final item in value) _text(item)];
  }

  static String _text(dynamic value) => value?.toString().trim() ?? '';

  static String? _nullableText(dynamic value) {
    final text = _text(value);
    return text.isEmpty ? null : text;
  }

  static String _requiredText(dynamic value, String path) {
    final text = _text(value);
    if (text.isEmpty) throw FormatException('$path: 빈 문자열입니다.');
    return text;
  }

  static String? _joinedOrNull(List<String> values) {
    final nonEmpty = values.where((value) => value.trim().isNotEmpty).toList();
    return nonEmpty.isEmpty ? null : nonEmpty.join('\n\n');
  }

  static int _integer(dynamic value, String path) {
    if (value is num) return value.toInt();
    throw FormatException('$path: 정수가 아닙니다.');
  }

  static double _number(dynamic value, String path) {
    if (value is num) return value.toDouble();
    throw FormatException('$path: 숫자가 아닙니다.');
  }
}

class _FigureLabelData {
  const _FigureLabelData({
    required this.width,
    required this.height,
    required this.labels,
  });

  final double width;
  final double height;
  final List<ScienceFigureLabel> labels;
}
