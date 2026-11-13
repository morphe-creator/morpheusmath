import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/features/english/domain/english_models.dart';
import 'package:morpheusmath/features/english/domain/mc_question_utils.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/chalkboard_frame.dart';
import 'package:morpheusmath/features/word_training/data/word_repository.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';

/// 지문을 선택한 후 "단어 학습모드" 진입 화면
/// - 단어 개수, 난이도(초/중/고등), 유의어/반의어 범위 선택 가능
/// - 적용 → 지문 단어 추출 + band/scope 로 enrich (high groups 재사용)
/// - 학습 카드 보기 (study)
/// - 테스트 시작 (quiz) + 결과 보고
class EnglishPassageWordLearningScreen extends ConsumerStatefulWidget {
  const EnglishPassageWordLearningScreen({
    super.key,
    required this.passage,
    this.initialCount = 10,
    this.initialBand = GradeBand.middle,
    this.initialScope = SynAntScope.synonymsAndAntonyms,
  });

  final EnglishPassage passage;
  final int initialCount;
  final GradeBand initialBand;
  final SynAntScope initialScope;

  @override
  ConsumerState<EnglishPassageWordLearningScreen> createState() =>
      _EnglishPassageWordLearningScreenState();
}

class _EnglishPassageWordLearningScreenState
    extends ConsumerState<EnglishPassageWordLearningScreen> {
  late int _count;
  late GradeBand _band;
  late SynAntScope _scope;

  List<PassageWordEntry> _entries = [];
  bool _loading = false;
  String? _error;

  // 테스트 상태
  bool _inTest = false;
  int _testIndex = 0;
  int _testCorrect = 0;
  late List<_WordMcQuestion> _testQuestions;
  bool _testAnswered = false;
  int? _testSelected;
  final List<bool> _testResults = [];

  @override
  void initState() {
    super.initState();
    _count = widget.initialCount;
    _band = widget.initialBand;
    _scope = widget.initialScope;
    // 자동으로 한 번 추출
    WidgetsBinding.instance.addPostFrameCallback((_) => _applyExtraction());
  }

  Future<void> _applyExtraction() async {
    setState(() {
      _loading = true;
      _error = null;
      _inTest = false;
    });

    try {
      final repo = WordRepository();
      final themes = await repo.loadThemes();
      final bandThemes = themes.where((t) => t.gradeBand == _band).toList();

      final allSents = widget.passage.sentences;
      final rawWords = _extractContentWords(widget.passage.displayText);

      // Band-aware candidate selection: 난이도에 맞게 최대 범위(풀)로 먼저 확보
      final List<String> bandCandidates = [];
      for (final w in rawWords) {
        bool hasGroup = false;
        for (final t in bandThemes) {
          if (t.groupFor(w) != null) {
            hasGroup = true;
            break;
          }
        }

        bool include = true;
        if (_band == GradeBand.elementary) {
          include = w.length <= 7; // 초등은 짧고 기본적인 단어 위주
        } else if (_band == GradeBand.high) {
          include = w.length >= 5 || hasGroup; // 고등은 길거나 rich group 매칭되는 단어 우선
        }
        // 중등은 대부분 허용 (rawWords 이미 기본 필터링됨)

        if (include && !bandCandidates.contains(w)) {
          bandCandidates.add(w);
        }
      }

      final result = <PassageWordEntry>[];
      final used = <String>{};

      for (final w in bandCandidates) {
        // count 제한을 여기서 하지 않음 → 난이도별 최대 풀을 먼저 만든 후 선택
        if (used.contains(w)) continue;
        used.add(w);

        // context sentence 찾기
        String context = allSents.firstWhere(
          (s) => s.toLowerCase().contains(w.toLowerCase()),
          orElse: () => allSents.isNotEmpty ? allSents.first : '',
        );
        if (context.length > 90) {
          context = '${context.substring(0, 87)}...';
        }

        // band + group 매칭 (고등 rich 데이터 우선 사용)
        WordGroup? group;
        for (final t in bandThemes) {
          group = t.groupFor(w);
          if (group != null) break;
        }

        List<String> syns = [];
        List<String> ants = [];
        String? ex;
        String? diff;

        if (group != null) {
          if (_scope.includeSynonyms) {
            syns = group.synonyms.map((s) => s.en).take(_scope == SynAntScope.full ? 4 : 2).toList();
          }
          if (_scope.includeAntonyms) {
            ants = group.antonyms.map((a) => a.en).take(2).toList();
          }
          ex = group.mainExample;
          diff = _scope.useFullDetail ? group.difference : null;
        } else {
          // 매칭 안 되면 간단 fallback (scope에 따라 최소 syn/ant 생성은 생략, context만)
        }

        result.add(PassageWordEntry(
          word: w,
          contextSentence: context,
          synonyms: syns,
          antonyms: ants,
          example: ex,
          difference: diff,
        ));
      }

      // 난이도에 맞게 최대 풀(result)에서 사용자가 선택한 개수만큼만 출력
      // (초/중/고등 필터링 후의 최대 후보군에서 count개 선택)
      final pool = List<PassageWordEntry>.from(result);
      pool.shuffle(); // 같은 설정이라도 약간의 다양성을 위해

      setState(() {
        _entries = pool.take(_count).toList();
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = '단어 추출 중 오류: $e';
        _loading = false;
      });
    }
  }

  List<String> _extractContentWords(String text) {
    const stops = {
      'the','a','an','is','are','was','were','be','been','have','has','had','do','does','did',
      'to','of','and','or','but','in','on','at','for','with','by','from','as','that','this',
      'it','its','he','she','they','we','you','i','me','my','his','her','very','much','more',
      'some','any','all','each','other','than','then','now','here','there','so','if','because'
    };
    final cleaned = text.toLowerCase().replaceAll(RegExp(r"[^a-zA-Z\s]"), ' ');
    final parts = cleaned.split(RegExp(r'\s+')).where((w) => w.length > 3 && !stops.contains(w)).toList();
    final freq = <String, int>{};
    for (final p in parts) {
      freq[p] = (freq[p] ?? 0) + 1;
    }
    final sorted = freq.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return sorted.map((e) => e.key).toList();
  }

  void _startTest() {
    if (_entries.isEmpty) return;

    final qs = <_WordMcQuestion>[];
    for (final e in _entries) {
      // scope에 따라 질문 유형 결정
      if (_scope.includeSynonyms && e.synonyms.isNotEmpty) {
        final correct = e.synonyms.first;
        final distractors = <String>[];
        // 다른 entry의 단어 + ant
        for (final other in _entries) {
          if (other.word != e.word) distractors.add(other.word);
          distractors.addAll(other.antonyms);
        }
        while (distractors.length < McQuestionUtils.distractorCount) {
          distractors.add('ordinary');
        }
        final built = McQuestionUtils.buildFiveChoices(
          correct: correct,
          distractorPool: distractors,
        );
        if (built == null) continue;
        final choices = built.options;
        qs.add(_WordMcQuestion(
          prompt: '"${e.word}" 의 유의어는?',
          choices: choices,
          correctIndex: built.correctIndex,
          wordEntry: e,
          type: 'syn',
        ));
      }

      if (_scope.includeAntonyms && e.antonyms.isNotEmpty) {
        final correct = e.antonyms.first;
        final distractors = <String>[];
        for (final other in _entries) {
          if (other.word != e.word) distractors.add(other.word);
          distractors.addAll(other.synonyms);
        }
        while (distractors.length < McQuestionUtils.distractorCount) {
          distractors.add('beautiful');
        }
        final built = McQuestionUtils.buildFiveChoices(
          correct: correct,
          distractorPool: distractors,
        );
        if (built == null) continue;
        final choices = built.options;
        qs.add(_WordMcQuestion(
          prompt: '"${e.word}" 의 반의어는?',
          choices: choices,
          correctIndex: built.correctIndex,
          wordEntry: e,
          type: 'ant',
        ));
      }
    }

    // count에 맞춰 자르기 + 셔플
    qs.shuffle();
    final finalQs = qs.take(_count.clamp(4, 20)).toList();

    setState(() {
      _testQuestions = finalQs;
      _testIndex = 0;
      _testCorrect = 0;
      _testResults.clear();
      _inTest = true;
      _testAnswered = false;
      _testSelected = null;
    });
  }

  void _answerTest(int idx) {
    if (_testAnswered) return;
    final q = _testQuestions[_testIndex];
    final correct = idx == q.correctIndex;

    setState(() {
      _testAnswered = true;
      _testSelected = idx;
      if (correct) _testCorrect++;
      _testResults.add(correct);
    });

    Future.delayed(const Duration(milliseconds: 850), () {
      if (!mounted) return;
      if (_testIndex + 1 < _testQuestions.length) {
        setState(() {
          _testIndex++;
          _testAnswered = false;
          _testSelected = null;
        });
      } else {
        // 테스트 종료 → 결과 화면으로 (간단히 현재 state로 결과 표시)
        setState(() {});
      }
    });
  }

  void _endTestAndShowResult() {
    setState(() {
      _inTest = false;
    });
  }

  void _retryTest() {
    _startTest();
  }

  void _backToConfig() {
    setState(() {
      _inTest = false;
      _entries = [];
    });
    _applyExtraction();
  }

  void _showStudyCardsDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('단어 학습 카드'),
        content: SizedBox(
          width: 480,
          height: 420,
          child: _entries.isEmpty
              ? const Center(child: Text('추출된 단어가 없습니다.'))
              : ListView.separated(
                  itemCount: _entries.length,
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (c, i) {
                    final e = _entries[i];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(e.word, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.amber)),
                        Text('지문: ${e.contextSentence}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                        if (e.synonyms.isNotEmpty) Text('유의어: ${e.synonyms.join(", ")}', style: const TextStyle(color: Colors.green)),
                        if (e.antonyms.isNotEmpty) Text('반의어: ${e.antonyms.join(", ")}', style: const TextStyle(color: Colors.red)),
                        if (e.difference != null && e.difference!.isNotEmpty)
                          Text('차이: ${e.difference}', style: const TextStyle(fontSize: 12)),
                      ],
                    );
                  },
                ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('닫기')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = '지문 단어 학습 · ${widget.passage.title}';

    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: responsivePadding(context),
            child: _inTest ? _buildTestView() : _buildMainView(),
          ),
        ),
      ),
    );
  }

  Widget _buildMainView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 설정 패널 (언제든 변경 가능)
        Card(
          color: Colors.white.withValues(alpha: 0.06),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('설정 (언제든 변경 후 "적용"하세요)', style: TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text('개수:', style: TextStyle(color: Colors.white70)),
                    ...[5, 10, 15, 20].map((c) => ChoiceChip(
                          label: Text('$c'),
                          selected: _count == c,
                          onSelected: (_) => setState(() => _count = c),
                        )),
                    const SizedBox(width: 12),
                    const Text('난이도:', style: TextStyle(color: Colors.white70)),
                    ChoiceChip(label: const Text('초등'), selected: _band == GradeBand.elementary, onSelected: (_) => setState(() => _band = GradeBand.elementary)),
                    ChoiceChip(label: const Text('중등'), selected: _band == GradeBand.middle, onSelected: (_) => setState(() => _band = GradeBand.middle)),
                    ChoiceChip(label: const Text('고등'), selected: _band == GradeBand.high, onSelected: (_) => setState(() => _band = GradeBand.high)),
                    const SizedBox(width: 12),
                    const Text('범위:', style: TextStyle(color: Colors.white70)),
                    ...SynAntScope.values.map((s) => ChoiceChip(
                          label: Text(s.labelKo, style: const TextStyle(fontSize: 12)),
                          selected: _scope == s,
                          onSelected: (_) => setState(() => _scope = s),
                        )),
                  ],
                ),
                const SizedBox(height: 8),
                StarBurstButton(
                  onPressed: _loading ? null : _applyExtraction,
                  child: Text(_loading ? '추출 중...' : '설정 적용 & 단어 다시 추출'),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 10),

        if (_loading)
          const Center(child: CircularProgressIndicator())
        else if (_error != null)
          Text(_error!, style: const TextStyle(color: Colors.redAccent))
        else if (_entries.isEmpty)
          const Text('조건에 맞는 단어가 충분하지 않습니다. 다른 설정을 시도해보세요.', style: TextStyle(color: Colors.white70))
        else ...[
          Text('추출된 단어 ${_entries.length}개 (난이도: ${_band.name}, 범위: ${_scope.labelKo})',
              style: const TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 8),

          // 학습 / 테스트 런처
          Row(
            children: [
              Expanded(
                child: StarBurstButton(
                  onPressed: _showStudyCardsDialog,
                  child: const Text('학습 카드 보기'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: StarBurstButton(
                  onPressed: _startTest,
                  child: const Text('테스트 시작'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 학습 카드 미리보기 (간단 리스트)
          Expanded(
            child: ListView.separated(
              itemCount: _entries.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (ctx, i) {
                final e = _entries[i];
                return Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(e.word, style: const TextStyle(color: Colors.amberAccent, fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      Text('지문: ${e.contextSentence}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      if (e.synonyms.isNotEmpty)
                        Text('유의어: ${e.synonyms.join(", ")}', style: const TextStyle(color: Color(0xFF81C784), fontSize: 13)),
                      if (e.antonyms.isNotEmpty)
                        Text('반의어: ${e.antonyms.join(", ")}', style: const TextStyle(color: Color(0xFFE57373), fontSize: 13)),
                      if (e.difference != null && e.difference!.isNotEmpty)
                        Text('차이점: ${e.difference}', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildTestView() {
    if (_testQuestions.isEmpty) {
      return const Center(child: Text('테스트 문제를 만들 수 없습니다.'));
    }
    final q = _testQuestions[_testIndex];
    final isLast = _testIndex == _testQuestions.length - 1;
    final finished = _testAnswered && isLast;

    return Column(
      children: [
        LinearProgressIndicator(
          value: (_testIndex + (_testAnswered ? 1 : 0)) / _testQuestions.length,
          color: Colors.orangeAccent,
        ),
        const SizedBox(height: 12),
        Text('단어 테스트  ${_testIndex + 1} / ${_testQuestions.length}', style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 8),

        Expanded(
          child: ChalkboardFrame(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(q.prompt, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                if (q.wordEntry.contextSentence.isNotEmpty)
                  Text('지문 예: ${q.wordEntry.contextSentence}', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                const SizedBox(height: 16),
                ...q.choices.asMap().entries.map((entry) {
                  final i = entry.key;
                  final text = entry.value;
                  final isSel = _testSelected == i;
                  final showCorrect = _testAnswered && i == q.correctIndex;
                  final showWrong = _testAnswered && isSel && i != q.correctIndex;

                  Color bg = Colors.white.withValues(alpha: 0.08);
                  if (showCorrect) bg = const Color(0xFF81C784).withValues(alpha: 0.35);
                  if (showWrong) bg = const Color(0xFFE57373).withValues(alpha: 0.35);

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: InkWell(
                      onTap: () => _answerTest(i),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: isSel ? Colors.amber : Colors.white24),
                        ),
                        child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 15)),
                      ),
                    ),
                  );
                }),
                const Spacer(),
                if (_testAnswered)
                  Text(
                    _testSelected == q.correctIndex ? '정답!' : '오답 (정답: ${q.choices[q.correctIndex]})',
                    style: TextStyle(
                      color: _testSelected == q.correctIndex ? const Color(0xFF81C784) : const Color(0xFFE57373),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 8),
        if (!finished)
          StarBurstButton(
            onPressed: _testAnswered ? () {
              if (isLast) {
                _endTestAndShowResult();
              } else {
                setState(() {
                  _testIndex++;
                  _testAnswered = false;
                  _testSelected = null;
                });
              }
            } : null,
            child: Text(isLast ? '결과 보기' : '다음 문제'),
          )
        else
          Row(
            children: [
              Expanded(
                child: StarBurstButton(onPressed: _retryTest, child: const Text('다시 테스트')),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: StarBurstButton(onPressed: _backToConfig, child: const Text('설정으로 돌아가기')),
              ),
            ],
          ),
        if (finished)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text('점수: $_testCorrect / ${_testQuestions.length}  (${(_testCorrect / _testQuestions.length * 100).round()}%)',
                style: const TextStyle(color: Colors.amberAccent, fontSize: 16, fontWeight: FontWeight.bold)),
          ),
      ],
    );
  }
}

class _WordMcQuestion {
  _WordMcQuestion({
    required this.prompt,
    required this.choices,
    required this.correctIndex,
    required this.wordEntry,
    required this.type,
  });

  final String prompt;
  final List<String> choices;
  final int correctIndex;
  final PassageWordEntry wordEntry;
  final String type; // 'syn' or 'ant'
}
