import 'package:morpheusmath/features/english/domain/irrelevant_quiz_builder.dart';
import 'package:morpheusmath/features/english/domain/sentence_db.dart';
import 'package:morpheusmath/features/english/domain/sentence_db_builders.dart';
import 'package:morpheusmath/features/english/domain/sentence_db_prompts.dart';

/// 문장 DB(섹션)를 기존 화면이 읽는 유형별 뱅크 모양으로 조립한다.
///
/// 반환 뱅크에는 bankVersion·sentenceHash·sentenceCount가 찍혀 있어 지문이 바뀌면 낡은 것으로 본다.
/// 만들 수 없으면(섹션 없음/문항 부족) null.
class SentenceDbMaterializer {
  SentenceDbMaterializer._();

  /// 이 유형이 쓰는 DB 섹션이 모두 있는가.
  static bool hasSectionsFor(String aiKey, Map<String, dynamic>? db) {
    final need = SentenceDb.sectionsForType[aiKey];
    if (need == null || need.isEmpty) return false;
    return need.every((s) => SentenceDb.hasSection(db, s));
  }

  /// 유형 키 → 뱅크(Map 또는 List). 작문 카드만 List.
  static dynamic bank(
    String aiKey,
    Map<String, dynamic> db,
    List<String> sentences, {
    ProblemDifficulty difficulty = ProblemDifficulty.high,
    int seed = 0,
  }) {
    switch (aiKey) {
      case 'title':
      case 'title_ko':
      case 'title_en':
        final titles = SentenceDb.section(db, SentenceDb.secTitles);
        if (titles == null) return null;
        final b = SentenceDbBuilders.titleBank(
          titles,
          isKorean: aiKey != 'title_en',
          seed: seed,
        );
        final good = b['good'] as List? ?? const [];
        final bad = b['bad'] as List? ?? const [];
        final qs = b['questions'] as List? ?? const [];
        if (good.isEmpty || bad.length < 3 || qs.isEmpty) return null;
        return SentenceDb.stampMap(b, sentences);
      case 'content_ko':
      case 'content_en':
        final content = SentenceDb.section(db, SentenceDb.secContent);
        if (content == null) return null;
        final b = SentenceDbBuilders.contentBank(
          content,
          sentences,
          isKorean: aiKey == 'content_ko',
          difficulty: difficulty,
          seed: seed,
        );
        if ((b['questions'] as List? ?? const []).isEmpty) return null;
        return SentenceDb.stampMap(b, sentences);
      case 'grammar':
        final g0 = SentenceDb.section(db, SentenceDb.secGrammar);
        if (g0 == null) return null;
        // 예전에 저장된 슬롯도 지금 규칙으로 다시 검증한다 (정답이 둘이 되는 오답 제거).
        final g = SentenceDb.parseGrammar({'slots': g0['slots'], 'suspicious': g0['suspicious']}, sentences);
        final b = SentenceDbBuilders.grammarBank(g, sentences);
        if ((b['pool'] as List? ?? const []).isEmpty) return null;
        return SentenceDb.stampMap(b, sentences);
      case 'vocab_transform':
        final v = SentenceDb.section(db, SentenceDb.secVocab);
        if (v == null) return null;
        final b = SentenceDbBuilders.vocabBank(v, sentences);
        if ((b['sentenceVariants'] as List? ?? const []).isEmpty) return null;
        return SentenceDb.stampMap(b, sentences);
      case 'writing_card':
        final c = SentenceDb.section(db, SentenceDb.secChunks);
        if (c == null) return null;
        final items = SentenceDbBuilders.writingCardItems(c, sentences);
        if (items.length < 3) return null;
        return SentenceDb.stampList(items, sentences, extra: {'cardVersion': SentenceDb.chunksVersion});
      case 'irrelevant_sentence':
        final u = SentenceDb.section(db, SentenceDb.secUnrelated);
        if (u == null) return null;
        final qs = IrrelevantQuizBuilder.build(
          sentences,
          u,
          difficulty: difficulty,
          count: 3,
          seed: seed,
        );
        if (qs.isEmpty) return null;
        return SentenceDb.stampMap({'questions': qs}, sentences);
    }
    return null;
  }

  /// 앱 난이도(GradeBand 이름)를 문제 난이도로. 고등 = 고난도.
  static ProblemDifficulty difficultyFromBandName(String bandName) =>
      bandName == 'high' ? ProblemDifficulty.high : ProblemDifficulty.normal;
}
/// DB 섹션 하나를 AI에서 받아 검증하는 순수 함수 묶음 (화면은 호출만 한다).
class SentenceDbFetch {
  SentenceDbFetch._();

  /// 섹션 → 프롬프트. 어휘는 문법에서 의심 문장으로 표시된 번호를 건너뛴다.
  static String prompt(
    String section,
    List<String> sentences, {
    Map<String, dynamic>? db,
    String hintLanguageName = 'Korean',
  }) {
    switch (section) {
      case SentenceDb.secContent:
        return SentenceDbPrompts.contentBundle(sentences);
      case SentenceDb.secTitles:
        return SentenceDbPrompts.titleBundle(sentences);
      case SentenceDb.secGrammar:
        return SentenceDbPrompts.grammarBundle(sentences);
      case SentenceDb.secVocab:
        return SentenceDbPrompts.vocabBundle(sentences, skip: suspiciousFrom(db));
      case SentenceDb.secUnrelated:
        return SentenceDbPrompts.unrelatedBundle(sentences);
      case SentenceDb.secChunks:
        return SentenceDbPrompts.chunkBundle(sentences, hintLanguageName: hintLanguageName);
    }
    throw ArgumentError('unknown section: $section');
  }

  /// 문법 섹션에서 의심 문장(1-based) 목록.
  static List<int> suspiciousFrom(Map<String, dynamic>? db) {
    final g = SentenceDb.section(db, SentenceDb.secGrammar);
    return [
      for (final n in (g?['suspicious'] as List? ?? const []))
        if (n is num) n.toInt(),
    ];
  }

  // ───────────── 긴 지문: 문장 묶음(청크)별 AI 호출 ─────────────

  /// 문장 번호가 문장 안에 들어 있어 청크로 나눠 받을 수 있는 섹션.
  /// (주제 찾기·무관한 문장은 지문 전체를 봐야 해서 한 번에 받는다.)
  static const chunkableSections = {
    SentenceDb.secContent,
    SentenceDb.secGrammar,
    SentenceDb.secVocab,
    SentenceDb.secChunks,
  };
  static const chunkSize = 5;

  /// [start, end) 0-based 문장 범위들. 한 호출당 최대 [chunkSize]문장, 길이는 고르게 나눈다.
  static List<(int, int)> ranges(String section, int total) {
    if (!chunkableSections.contains(section) || total <= chunkSize) {
      return [(0, total)];
    }
    final parts = (total / chunkSize).ceil();
    final base = total ~/ parts;
    final extra = total % parts;
    final out = <(int, int)>[];
    var s = 0;
    for (var i = 0; i < parts; i++) {
      final len = base + (i < extra ? 1 : 0);
      out.add((s, s + len));
      s += len;
    }
    return out;
  }

  /// 어휘 청크용: 전체 문법 의심 문장 번호를 청크 안 번호로 바꾼 가짜 DB.
  static Map<String, dynamic>? _localDb(
    String section,
    Map<String, dynamic>? db,
    int start,
    int end,
  ) {
    if (section != SentenceDb.secVocab) return db;
    final local = [
      for (final n in suspiciousFrom(db))
        if (n > start && n <= end) n - start,
    ];
    return {
      'sections': {
        SentenceDb.secGrammar: {'suspicious': local},
      },
    };
  }

  /// 한 청크의 프롬프트. [feedback]은 재시도 때 앞선 응답의 문제를 알려 주는 문장.
  static String promptRange(
    String section,
    List<String> sentences,
    int start,
    int end, {
    Map<String, dynamic>? db,
    String hintLanguageName = 'Korean',
    String? feedback,
  }) {
    final p = prompt(
      section,
      sentences.sublist(start, end),
      db: _localDb(section, db, start, end),
      hintLanguageName: hintLanguageName,
    );
    return feedback == null || feedback.isEmpty ? p : '$p\n\n$feedback';
  }

  /// 한 청크 응답을 검증하고 전체 지문 기준 문장 번호로 되돌린다. 통과 0개면 null.
  static Map<String, dynamic>? parseRange(
    String section,
    Map<String, dynamic>? json,
    List<String> sentences,
    int start,
    int end, {
    Map<String, dynamic>? db,
  }) {
    if (json == null) return null;
    final r = _run(section, json, sentences.sublist(start, end), _localDb(section, db, start, end));
    if (r == null) return null;
    if (((r['kept'] as num?) ?? 0) < 1) return null;
    return _shift(r, start);
  }

  static Map<String, dynamic> _shift(Map<String, dynamic> r, int offset) {
    if (offset == 0) return r;
    final out = <String, dynamic>{};
    for (final e in r.entries) {
      final v = e.value;
      if (v is List) {
        out[e.key] = [
          for (final x in v)
            if (x is Map && x['n'] is num)
              {...Map<String, dynamic>.from(x), 'n': (x['n'] as num).toInt() + offset}
            else if (x is num && e.key == 'suspicious')
              x.toInt() + offset
            else
              x,
        ];
      } else {
        out[e.key] = v;
      }
    }
    return out;
  }

  /// 청크 결과들을 하나로 합친다. 합친 통과 개수가 [minKept] 미만이면 null.
  static Map<String, dynamic>? merge(String section, List<Map<String, dynamic>> parts) {
    if (parts.isEmpty) return null;
    final out = <String, dynamic>{};
    var kept = 0;
    var rejected = 0;
    for (final p in parts) {
      kept += (p['kept'] as num?)?.toInt() ?? 0;
      rejected += (p['rejected'] as num?)?.toInt() ?? 0;
      for (final e in p.entries) {
        if (e.key == 'kept' || e.key == 'rejected') continue;
        if (e.value is List) {
          out[e.key] = [...(out[e.key] as List? ?? const []), ...(e.value as List)];
        } else {
          out.putIfAbsent(e.key, () => e.value);
        }
      }
    }
    if (out['suspicious'] is List) {
      out['suspicious'] = (out['suspicious'] as List).toSet().toList()
        ..sort((a, b) => (a as num).compareTo(b as num));
    }
    if (kept < minKept(section)) return null;
    return {...out, 'kept': kept, 'rejected': rejected};
  }
  /// 섹션별 최소 통과 개수.
  static int minKept(String section) => switch (section) {
        SentenceDb.secContent => 3,
        SentenceDb.secTitles => 4,
        SentenceDb.secGrammar => 2,
        SentenceDb.secVocab => 3,
        SentenceDb.secUnrelated => 1,
        SentenceDb.secChunks => 3,
        _ => 1,
      };

  /// AI 응답(JSON)을 파싱·검증한다. 검증을 통과한 항목이 최소 개수 미만이면 null.
  /// 반환 Map에는 kept/rejected 통계가 들어 있다.
  static Map<String, dynamic>? parse(
    String section,
    Map<String, dynamic>? json,
    List<String> sentences, {
    Map<String, dynamic>? db,
  }) {
    if (json == null) return null;
    final r = _run(section, json, sentences, db);
    if (r == null) return null;
    final kept = (r['kept'] as num?)?.toInt() ?? 0;
    if (kept < minKept(section)) return null;
    return r;
  }

  /// 개발자 진단용 한 줄 요약: 통과/제외 개수와 (문법이면) 의심 문장. minKept 와 무관하게 계산.
  static String diagnose(
    String section,
    Map<String, dynamic>? json,
    List<String> sentences, {
    Map<String, dynamic>? db,
  }) {
    if (json == null) return 'JSON 파싱 실패(객체 아님)';
    final keys = json.keys.join(',');
    final r = _run(section, json, sentences, db);
    if (r == null) return '알 수 없는 섹션';
    final sus = r['suspicious'];
    final slots = json['slots'];
    return 'JSON 키=[$keys] 슬롯원본=${slots is List ? slots.length : '-'} '
        '통과=${r['kept']} 제외=${r['rejected']} 최소=${minKept(section)}'
        '${sus is List ? ' 의심문장=$sus' : ''}';
  }

  /// 개발자 진단용 항목·함정별 거절 이유 (작문 카드만). 통과한 항목도 한 줄씩 나온다.
  static List<String> diagnoseDetail(String section, Map<String, dynamic>? json, List<String> sentences) {
    if (json == null || section != SentenceDb.secChunks) return const [];
    final log = <String>[];
    SentenceDb.parseChunks(json, sentences, log: log);
    return log;
  }

  static Map<String, dynamic>? _run(
    String section,
    Map<String, dynamic> json,
    List<String> sentences,
    Map<String, dynamic>? db,
  ) {
    final Map<String, dynamic> r;
    switch (section) {
      case SentenceDb.secContent:
        r = SentenceDb.parseContent(json, sentences);
      case SentenceDb.secTitles:
        r = SentenceDb.parseTitles(json, sentences);
      case SentenceDb.secGrammar:
        r = SentenceDb.parseGrammar(json, sentences);
      case SentenceDb.secVocab:
        r = SentenceDb.parseVocab(json, sentences, skip: suspiciousFrom(db).toSet());
      case SentenceDb.secUnrelated:
        r = SentenceDb.parseUnrelated(json, sentences);
      case SentenceDb.secChunks:
        r = SentenceDb.parseChunks(json, sentences);
      default:
        return null;
    }
    return r;
  }
}