import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:morpheusmath/features/science/data/science_middle1_curriculum.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/domain/science_statement.dart';

class ScienceMiddle1UnitContent {
  const ScienceMiddle1UnitContent({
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

/// 중1 U01~U07 JSON을 기존 과학 개념·문항·O/X 모델로 옮긴다.
class ScienceMiddle1Json {
  ScienceMiddle1Json._();

  static const supportedSchemaVersion = '1.0';
  static const _assetRoot = 'assets/science/middle1';

  static const Map<String, String> _topicAssets = {
    'S-INQ-01': '$_assetRoot/data/U01.json',
    'S-INQ-02': '$_assetRoot/data/U01.json',
    'S-LIFE-01': '$_assetRoot/data/U01.json',
    'S-LIFE-02': '$_assetRoot/data/U01.json',
    'B-CELL-01': '$_assetRoot/data/U02.json',
    'B-CELL-02': '$_assetRoot/data/U02.json',
    'B-CELL-03': '$_assetRoot/data/U02.json',
    'B-CELL-04': '$_assetRoot/data/U02.json',
    'B-DIV-01': '$_assetRoot/data/U02.json',
    'B-DIV-02': '$_assetRoot/data/U02.json',
    'B-DIV-03': '$_assetRoot/data/U02.json',
    'B-CONS-01': '$_assetRoot/data/U02.json',
    'P-TH-01': '$_assetRoot/data/U03.json',
    'P-TH-02': '$_assetRoot/data/U03.json',
    'P-TH-03': '$_assetRoot/data/U03.json',
    'P-TH-04': '$_assetRoot/data/U03.json',
    'C-MOT-01': '$_assetRoot/data/U04.json',
    'C-ST-01': '$_assetRoot/data/U04.json',
    'C-ST-02': '$_assetRoot/data/U04.json',
    'C-ST-03': '$_assetRoot/data/U04.json',
    'C-ST-04': '$_assetRoot/data/U04.json',
    'P-ME-C1-05': '$_assetRoot/data/U05.json',
    'P-ME-C1-01': '$_assetRoot/data/U05.json',
    'P-ME-C1-07': '$_assetRoot/data/U05.json',
    'P-ME-C1-02': '$_assetRoot/data/U05.json',
    'P-ME-C1-03': '$_assetRoot/data/U05.json',
    'P-ME-C1-04': '$_assetRoot/data/U05.json',
    'P-FL-03': '$_assetRoot/data/U05.json',
    'P-ME-C1-06': '$_assetRoot/data/U05.json',
    'P-ME-C1-08': '$_assetRoot/data/U05.json',
    'P-ME-C1-09': '$_assetRoot/data/U05.json',
    'P-FL-02': '$_assetRoot/data/U06.json',
    'P-FL-04': '$_assetRoot/data/U06.json',
    'P-FL-05': '$_assetRoot/data/U06.json',
    'P-FL-06': '$_assetRoot/data/U06.json',
    'E-SUN-01': '$_assetRoot/data/U07.json',
    'E-SUN-04': '$_assetRoot/data/U07.json',
    'E-SUN-05': '$_assetRoot/data/U07.json',
    'E-SUN-02': '$_assetRoot/data/U07.json',
    'E-SUN-03': '$_assetRoot/data/U07.json',
    'E-SUN-06': '$_assetRoot/data/U07.json',
  };

  static final Map<String, Future<ScienceMiddle1UnitContent>> _loads = {};
  static final Map<String, ScienceMiddle1UnitContent> _completed = {};

  static bool isMiddle1Topic(String topicId) =>
      ScienceMiddle1Curriculum.topicIds.contains(topicId);

  static bool isMiddle1Level(String levelId) =>
      isMiddle1Topic(_topicFromLevel(levelId));

  static Future<ScienceMiddle1UnitContent> loadTopic(String topicId) {
    final asset = _topicAssets[topicId];
    if (asset == null) {
      throw ArgumentError.value(topicId, 'topicId', '중1 과학 토픽이 아닙니다.');
    }
    return _loads.putIfAbsent(asset, () => _loadAsset(asset));
  }

  /// 단원(1~7)의 인포그래픽 목록. '인포그래픽 모아보기' 화면이 쓴다.
  /// 그림 파일이 없는 그림(심화 보충 등)은 뺀다.
  static Future<List<ScienceFigure>> figuresForUnit(int unitNo) async {
    final asset = '$_assetRoot/data/U${unitNo.toString().padLeft(2, '0')}.json';
    if (!_topicAssets.containsValue(asset)) {
      throw ArgumentError.value(unitNo, 'unitNo', '중1 과학 단원이 아닙니다.');
    }
    final unit = await _loads.putIfAbsent(asset, () => _loadAsset(asset));
    return [
      for (final figure in unit.figuresById.values)
        if (figure.asset.isNotEmpty) figure,
    ];
  }

  static Future<void> loadForLevel(String levelId) async {
    await loadTopic(_topicFromLevel(levelId));
  }

  static Future<List<ScienceMiddle1UnitContent>> loadAll() async {
    final assets = _topicAssets.values.toSet().toList()..sort();
    final units = <ScienceMiddle1UnitContent>[];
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

  static List<SciencePredictItem> itemsForLevel(String levelId) {
    final topic = _topicFromLevel(levelId);
    final unit = _loadedUnit(topic);
    if (unit == null) return const [];
    if (levelId.endsWith('-X')) return unit.examByTopic[topic] ?? const [];
    if (levelId.endsWith('-A')) {
      return unit.advancedByTopic[topic] ?? const [];
    }
    return unit.practiceByTopic[topic] ?? const [];
  }

  static ScienceMiddle1UnitContent? _loadedUnit(String topicId) {
    final asset = _topicAssets[topicId];
    return asset == null ? null : _completed[asset];
  }

  static Future<ScienceMiddle1UnitContent> _loadAsset(String asset) async {
    final decoded = jsonDecode(await rootBundle.loadString(asset));
    if (decoded is! Map<String, dynamic>) {
      throw FormatException('$asset: JSON 최상위가 객체가 아닙니다.');
    }
    final unit = await _parseUnit(decoded, source: asset);
    _completed[asset] = unit;
    return unit;
  }

  static Future<ScienceMiddle1UnitContent> _parseUnit(
    Map<String, dynamic> root, {
    required String source,
  }) async {
    final schema = _text(root['schemaVersion']);
    if (schema != supportedSchemaVersion) {
      throw FormatException('$source: 지원하지 않는 schemaVersion $schema');
    }
    final unitMap = _map(root['unit'], '$source.unit');
    final unitId = _requiredText(unitMap['unitId'], '$source.unit.unitId');
    final unitNo = _integer(unitMap['unitNo'], '$source.unit.unitNo');
    final title = _requiredText(unitMap['title'], '$source.unit.title');

    final figures = <String, ScienceFigure>{};
    for (final row in _mapList(root['figures'], '$source.figures')) {
      final id = _requiredText(row['figureId'], '$source.figures.figureId');
      if (figures.containsKey(id)) {
        throw FormatException('$source: 중복 그림 id $id');
      }
      final imageWebp = _requiredText(row['imageWebp'], '$id.imageWebp');
      if (!imageWebp.toLowerCase().endsWith('.webp')) {
        throw FormatException('$id: WebP가 아닌 그림 경로입니다.');
      }
      final fileName = imageWebp.split('/').last;
      figures[id] = ScienceFigure(
        // 완성 WebP 안에 설명 글자가 이미 들어 있으므로 별도 라벨을 올리지 않는다.
        asset: '$_assetRoot/infographics/$fileName',
        placeholder: _text(row['slot']).isNotEmpty
            ? _text(row['slot'])
            : _text(row['title']),
        caption: _text(row['title']),
      );
    }

    final pagesByTopic = <String, List<ScienceDualPage>>{};
    for (final topic in _mapList(root['topics'], '$source.topics')) {
      final topicId = _requiredText(topic['topicId'], '$source.topics.topicId');
      if (!isMiddle1Topic(topicId)) {
        throw FormatException('$source: 등록되지 않은 중1 토픽 $topicId');
      }
      if (pagesByTopic.containsKey(topicId)) {
        throw FormatException('$source: 중복 토픽 id $topicId');
      }
      pagesByTopic[topicId] = List.unmodifiable([
        for (final section in _mapList(topic['sections'], '$topicId.sections'))
          _pageFromSection(topicId, section, figures),
      ]);
    }

    final practice = _itemsByTopic(root['practiceMc'], '$source.practiceMc');
    final exam = _itemsByTopic(root['exam'], '$source.exam');
    final advanced = _itemsByTopic(root['advanced'], '$source.advanced');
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
    return ScienceMiddle1UnitContent(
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

  static ScienceDualPage _pageFromSection(
    String topicId,
    Map<String, dynamic> section,
    Map<String, ScienceFigure> figures,
  ) {
    final sectionNo = _integer(section['sectionNo'], '$topicId.sectionNo');
    final point = _requiredText(section['point'], '$topicId#$sectionNo.point');
    final figureId = _text(section['figureId']);
    final sourceFigure = figures[figureId];
    if (figureId.isNotEmpty && sourceFigure == null) {
      throw FormatException('$topicId#$sectionNo: 없는 그림 $figureId를 참조합니다.');
    }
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
            question: _requiredText(pair[0], '$topicId.checks[$i][0]'),
            answer: _requiredText(pair[1], '$topicId.checks[$i][1]'),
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
      figures: sourceFigure == null
          ? const []
          : [
              ScienceFigure(
                asset: sourceFigure.asset,
                remotePath: sourceFigure.remotePath,
                placeholder: sourceFigure.placeholder,
                caption: sourceFigure.caption,
                takeaway: _text(section['figureExplain']),
                canvasWidth: sourceFigure.canvasWidth,
                canvasHeight: sourceFigure.canvasHeight,
                labels: sourceFigure.labels,
              ),
            ],
      shortChecks: checks,
    );
  }

  static Map<String, List<SciencePredictItem>> _itemsByTopic(
    dynamic raw,
    String path,
  ) {
    final out = <String, List<SciencePredictItem>>{};
    for (final row in _mapList(raw, path)) {
      final topicId = _requiredText(row['topicId'], '$path.topicId');
      (out[topicId] ??= []).add(_itemFromJson(row, path));
    }
    return {for (final e in out.entries) e.key: List.unmodifiable(e.value)};
  }

  static SciencePredictItem _itemFromJson(
    Map<String, dynamic> row,
    String path,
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
      // 중1 문항은 그림을 붙이지 않는다. 그림이 꼭 필요한 문항이 생기면
      // figureRequired: true와 함께 imageAsset을 연결한다.
      tables: tables,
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
    return {for (final e in out.entries) e.key: List.unmodifiable(e.value)};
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

  static void _validateGlobalIds(List<ScienceMiddle1UnitContent> units) {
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
        if (!ids.add(id)) throw FormatException('중1 JSON 전체 중복 id: $id');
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
}
