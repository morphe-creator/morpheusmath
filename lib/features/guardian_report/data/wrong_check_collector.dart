import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/english/data/english_exam_wrong_repository.dart';
import 'package:morpheusmath/features/english/data/english_wrong_repository.dart';
import 'package:morpheusmath/features/history/data/history_wrong_repository.dart';
import 'package:morpheusmath/features/korean/data/korean_exam_wrong_repository.dart';
import 'package:morpheusmath/features/korean/data/korean_hangul_wrong_note.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_study_record.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_training.dart';
import 'package:morpheusmath/features/math_training/data/math_wrong_repository.dart';
import 'package:morpheusmath/features/math_training/data/skill_levels.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_catalog.dart';
import 'package:morpheusmath/features/nonfiction/data/nonfiction_wrong_repository.dart';
import 'package:morpheusmath/features/social/domain/social_models.dart';
import 'package:morpheusmath/features/word_training/data/word_wrong_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 오답 체크 화면에 보여 주는 틀린 문제 한 개(이 기기에 저장된 오답노트에서 읽음).
class WrongCheckProblem {
  const WrongCheckProblem({
    required this.key,
    required this.subjectKo,
    required this.typeId,
    required this.typeTitle,
    required this.question,
    this.answer = '',
    this.choices = const [],
    this.at,
    this.wrongCount = 1,
  });

  /// 과목·유형·문제를 합친 고유 키. 여러 학생이 같은 문제를 틀렸는지 묶을 때 쓴다.
  final String key;
  final String subjectKo;
  final String typeId;
  final String typeTitle;
  final String question;
  final String answer;
  final List<String> choices;
  final DateTime? at;
  final int wrongCount;

  String get typeKey => '$subjectKo|$typeId';

  WrongCheckProblem copyWith({String? question, String? answer}) =>
      WrongCheckProblem(
        key: key,
        subjectKo: subjectKo,
        typeId: typeId,
        typeTitle: typeTitle,
        question: question ?? this.question,
        answer: answer ?? this.answer,
        choices: choices,
        at: at,
        wrongCount: wrongCount,
      );
}

/// 동기화된 진도 요약에서 점수가 낮은 단원(문항별 오답이 아님).
class WrongCheckWeakUnit {
  const WrongCheckWeakUnit({
    required this.subjectKo,
    required this.levelId,
    required this.titleKo,
    required this.score,
  });

  final String subjectKo;
  final String levelId;
  final String titleKo;
  final int score;

  String get key => '$subjectKo|$levelId';
}

const int kWrongCheckWeakScore = 70;

String _mathTitle(String levelId) => findSkillLevel(levelId)?.titleKo ?? levelId;

/// 이 기기(현재 학습 기록)의 오답노트에서 틀린 문제를 모은다.
/// 저장된 내용을 읽기만 하고 바꾸지 않는다.
class LocalWrongCheckCollector {
  LocalWrongCheckCollector(this._prefs);

  final SharedPreferences _prefs;

  List<WrongCheckProblem> collect() {
    final out = <WrongCheckProblem>[];
    void safe(void Function() run) {
      try {
        run();
      } catch (_) {
        // 한 과목의 기록이 깨져도 나머지 과목은 보여 준다.
      }
    }

    safe(() {
      for (final w in MathWrongRepository(_prefs).loadAll()) {
        out.add(WrongCheckProblem(
          key: 'math|${w.key}',
          subjectKo: '수학',
          typeId: w.levelId,
          typeTitle: _mathTitle(w.levelId),
          question: w.problem.question,
          answer: w.problem.answer,
          at: w.createdAt,
        ));
      }
    });
    safe(() {
      for (final w in WordWrongRepository(_prefs).loadAll()) {
        out.add(WrongCheckProblem(
          key: 'word|${w.problemKey}',
          subjectKo: '영어 단어',
          typeId: w.themeId,
          typeTitle: w.themeId == 'practice_test' ? '실전 테스트' : '단어 학습',
          question: w.en,
          answer: w.ko,
        ));
      }
    });
    safe(() {
      for (final w in EnglishWrongRepository(_prefs).loadAll()) {
        out.add(WrongCheckProblem(
          key: 'eng-reorder|${w.key}',
          subjectKo: '영어',
          typeId: 'reorder',
          typeTitle: '문장 순서 배열',
          question: '${w.passageTitle}\n${w.sentences.join(' / ')}',
          answer: w.sentences.join(' → '),
          at: w.timestamp,
        ));
      }
    });
    safe(() {
      for (final w in EnglishExamWrongRepository(_prefs).loadAll()) {
        final q = _examQuestion(w.question);
        out.add(WrongCheckProblem(
          key: 'eng-exam|${w.examQuestionId}',
          subjectKo: '영어',
          typeId: 'exam|${w.passageId}',
          typeTitle:
              w.passageTitle.trim().isEmpty ? '영어 실전 문제' : w.passageTitle,
          question: q.text.isEmpty ? w.passageTitle : q.text,
          answer: q.answer,
          choices: q.choices,
          at: w.timestamp,
        ));
      }
    });
    safe(() {
      for (final w in KoreanExamWrongRepository(_prefs).loadAll()) {
        final q = _examQuestion(w.question);
        out.add(WrongCheckProblem(
          key: 'kor-exam|${w.examQuestionId}',
          subjectKo: '국어',
          typeId: 'exam|${w.passageId}',
          typeTitle:
              w.passageTitle.trim().isEmpty ? '국어 실전 문제' : w.passageTitle,
          question: q.text.isEmpty ? w.passageTitle : q.text,
          answer: q.answer,
          choices: q.choices,
          at: w.timestamp,
        ));
      }
    });
    safe(() {
      for (final w in KoreanHangulWrongNote(_prefs).loadAll()) {
        out.add(WrongCheckProblem(
          key: 'hangul|${w.ageId}|${w.questionId}',
          subjectKo: '국어 한글',
          typeId: '${w.ageId}|${w.source}',
          typeTitle: KoreanHangulWrongSource.label(w.source),
          question: w.prompt,
          answer: w.correctIndex >= 0 && w.correctIndex < w.choices.length
              ? w.choices[w.correctIndex]
              : '',
          choices: w.choices,
        ));
      }
    });
    safe(() {
      for (final w in KoreanVocabularyStudyRecord(_prefs).wrongItems()) {
        out.add(WrongCheckProblem(
          key: 'kor-vocab|${w.id}',
          subjectKo: '국어 어휘',
          typeId: 'vocab',
          typeTitle: '어휘 학습',
          question: w.id,
        ));
      }
    });
    safe(() {
      for (final w in HistoryWrongRepository(_prefs).loadAll()) {
        out.add(WrongCheckProblem(
          key: 'history|${w.itemId}',
          subjectKo: '역사',
          typeId: w.topicId,
          typeTitle: '${w.classroom.titleKo} · ${w.topicTitleKo}',
          question: w.question,
          answer: w.correctIndex >= 0 && w.correctIndex < w.choices.length
              ? w.choices[w.correctIndex]
              : '',
          choices: w.choices,
          at: w.lastWrongAt,
          wrongCount: w.wrongCount,
        ));
      }
    });
    safe(() {
      for (final w in NonfictionWrongRepository(_prefs).load()) {
        final unit = NonfictionCatalog.byId(w.unitId);
        out.add(WrongCheckProblem(
          key: 'nonfiction|${w.key}',
          subjectKo: '비문학',
          typeId: w.unitId,
          typeTitle: unit?.title ?? w.unitId,
          question: w.prompt,
          answer: w.answerIndex >= 0 && w.answerIndex < w.choices.length
              ? w.choices[w.answerIndex]
              : '',
          choices: w.choices,
          at: DateTime.fromMillisecondsSinceEpoch(w.savedAtMs),
        ));
      }
    });
    safe(() => out.addAll(_studyWrongNotes()));
    return out;
  }

  /// [collect] 결과에서 국어 어휘 오답의 낱말 번호를 실제 낱말로 바꾼다.
  Future<List<WrongCheckProblem>> collectResolved() async {
    final items = collect();
    if (!items.any((p) => p.key.startsWith('kor-vocab|'))) return items;
    Map<String, KoreanVocabularyTrainingEntry> byId = const {};
    try {
      final entries = await KoreanVocabularyTrainingRepository.load();
      byId = {for (final e in entries) e.id: e};
    } catch (_) {
      byId = const {};
    }
    return [
      for (final p in items)
        if (!p.key.startsWith('kor-vocab|'))
          p
        else
          () {
            final id = p.key.substring('kor-vocab|'.length);
            final e = byId[id];
            if (e == null || e.word.trim().isEmpty) {
              return p.copyWith(question: '어휘 낱말(목록에서 찾지 못함)');
            }
            final meaning = e.shortMeaning.trim();
            return p.copyWith(
              question: e.word.trim(),
              answer: meaning,
            );
          }(),
    ];
  }

  /// 과학·사회·정보·독서 등이 함께 쓰는 계정별 오답노트(study_wrong_v1).
  List<WrongCheckProblem> _studyWrongNotes() {
    String? uid;
    try {
      uid = FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      uid = null;
    }
    final accounts = <String>{
      base64Url.encode(utf8.encode(uid ?? 'local-guest')),
      if (uid == null) base64Url.encode(utf8.encode('local-guest')),
    };
    final out = <WrongCheckProblem>[];
    for (final k in _prefs.getKeys()) {
      if (!k.startsWith('study_wrong_v1.')) continue;
      final parts = k.substring('study_wrong_v1.'.length).split('.');
      if (parts.length < 3 || !accounts.contains(parts[0])) continue;
      String subject;
      try {
        subject = utf8.decode(base64Url.decode(base64Url.normalize(parts[1])));
      } catch (_) {
        continue;
      }
      try {
        final raw = _prefs.getString(k);
        if (raw == null) continue;
        final e = jsonDecode(raw) as Map<String, dynamic>;
        if (((e['streak'] as num?)?.toInt() ?? 0) >= 3) continue;
        final prompt = (e['prompt'] ?? '').toString().trim();
        if (prompt.isEmpty) continue;
        final options = <String>[
          for (final o in (e['options'] as List? ?? const [])) o.toString(),
        ];
        final ans = e['answer'];
        var answer = '';
        if (ans is num && ans >= 0 && ans < options.length) {
          answer = options[ans.toInt()];
        } else if (ans != null) {
          answer = ans.toString();
        }
        final unit = (e['unit'] ?? '').toString().trim();
        final id = (e['id'] ?? '').toString();
        final at = (e['at'] as num?)?.toInt();
        final label = studyWrongSubjectLabel(subject);
        out.add(WrongCheckProblem(
          key: 'study|$subject|$id|$prompt',
          subjectKo: label,
          typeId: '$subject|$unit',
          typeTitle: unit.isEmpty ? label : unit,
          question: prompt,
          answer: answer,
          choices: options,
          at: at == null ? null : DateTime.fromMillisecondsSinceEpoch(at),
        ));
      } catch (_) {
        // 깨진 항목은 건너뛴다.
      }
    }
    return out;
  }
}

({String text, String answer, List<String> choices}) _examQuestion(
  Map<String, dynamic> q,
) {
  final text =
      (q['question'] ?? q['prompt'] ?? q['stem'] ?? '').toString().trim();
  final rawChoices = (q['options'] ?? q['choices']);
  final choices = <String>[
    for (final o in (rawChoices is List ? rawChoices : const []))
      o.toString(),
  ];
  final raw = q['answer'] ?? q['answerIndex'] ?? q['correctIndex'];
  var answer = '';
  if (raw is num && raw >= 0 && raw < choices.length) {
    answer = choices[raw.toInt()];
  } else if (raw is String) {
    final idx = int.tryParse(raw);
    answer = idx != null && idx >= 0 && idx < choices.length
        ? choices[idx]
        : raw;
  }
  return (text: text, answer: answer, choices: choices);
}

/// 공용 오답노트 과목 키를 사람이 읽는 과목 이름으로 바꾼다.
String studyWrongSubjectLabel(String subject) {
  final s = subject.toLowerCase();
  final grade = RegExp(r'_g(\d)').firstMatch(s)?.group(1);
  final g = grade == null ? '' : ' ($grade학년)';
  if (s.startsWith('elem_sci')) {
    return '초등 과학${grade == null ? '' : ' (초$grade)'}';
  }
  if (s.startsWith('mid_sci')) {
    return '중등 과학${grade == null ? '' : ' (중$grade)'}';
  }
  if (s.startsWith('high_int_sci')) return '통합과학';
  if (s.startsWith('elem_soc')) {
    return '초등 사회${grade == null ? '' : ' (초$grade)'}';
  }
  if (s.startsWith('mid_soc')) return '중등 사회';
  if (s.startsWith('high_soc') || s.startsWith('social')) return '사회';
  if (s.startsWith('science')) return '과학';
  if (s.startsWith('staged-reading')) return '독서';
  if (s.startsWith('tech_home')) return '기술·가정';
  if (s.contains('korean')) return '국어';
  if (s.contains('info')) return '정보';
  if (s.contains('history')) return '역사';
  return g.isEmpty ? subject : subject;
}

/// 원격 학생·자녀의 동기화 진도에서 최고 점수 [kWrongCheckWeakScore]점 미만 단원.
List<WrongCheckWeakUnit> weakUnitsFromProgress(ProgressSummary? progress) {
  if (progress == null) return const [];
  final out = <WrongCheckWeakUnit>[];
  final seen = <String>{};
  void add(String subjectKo, List<RecentLevelEntry> entries) {
    for (final r in entries) {
      final score = r.score;
      if (score == null || score >= kWrongCheckWeakScore) continue;
      final key = '$subjectKo|${r.levelId}';
      if (!seen.add(key)) continue;
      final title = subjectKo == '수학' ? _mathTitle(r.levelId) : r.levelId;
      out.add(WrongCheckWeakUnit(
        subjectKo: subjectKo,
        levelId: r.levelId,
        titleKo: title,
        score: score,
      ));
    }
  }

  add('수학', [
    ...progress.math.recentLevels,
    if (progress.math.recentLevels.isEmpty) ...progress.recentLevels,
  ]);
  add('영단어', progress.word.recentLevels);
  add('영문법', progress.grammar.recentLevels);
  add('과학', progress.science.recentLevels);
  add('국어 문법', progress.korean.recentLevels);
  add('국어 어휘', progress.koreanVocab.recentLevels);
  add('역사', progress.history.recentLevels);
  add('사회', progress.social.recentLevels);
  out.sort((a, b) => a.score.compareTo(b.score));
  return out;
}

/// 기기 학습 기록의 소유 계정([StorageKeys.progressOwnerUid]).
String? localProgressOwnerUid(SharedPreferences prefs) {
  final v = prefs.getString(StorageKeys.progressOwnerUid)?.trim();
  return v == null || v.isEmpty ? null : v;
}
