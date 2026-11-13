import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/features/english/domain/english_models.dart';
import 'package:morpheusmath/features/english/domain/mc_question_utils.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/word_training/data/word_repository.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';

/// 생성 후 결과 보고 시점에서 호출.
/// "입력된 지문에서 유의어와 반의어까지 추가된 단어시험을 제작할 수 있는지 검토"
/// + "사용자의 선택(초/중/고등)에 따라 단어 수준 결정" 가능 여부 데모.
class EnglishWordTestFromPassageDialog extends ConsumerStatefulWidget {
  const EnglishWordTestFromPassageDialog({super.key, required this.passage});

  final EnglishPassage passage;

  @override
  ConsumerState<EnglishWordTestFromPassageDialog> createState() => _EnglishWordTestFromPassageDialogState();
}

class _EnglishWordTestFromPassageDialogState extends ConsumerState<EnglishWordTestFromPassageDialog> {
  GradeBand _selectedBand = GradeBand.elementary;
  List<_PassageWordQuestion> _questions = [];
  int _qIndex = 0;
  int _score = 0;
  bool _started = false;
  bool _finished = false;
  String? _lastAnswerFeedback;

  final Set<String> _stopwords = {
    'the','a','an','is','are','was','were','be','been','being','have','has','had','do','does','did',
    'to','of','and','or','but','in','on','at','for','with','about','into','by','from','up','down',
    'as','that','this','these','those','it','its','he','she','they','we','you','i','me','my','your',
    'his','her','their','our','what','which','who','whom','where','when','why','how','not','no','yes',
    'very','much','more','most','some','any','all','each','every','other','another','such','than',
    'then','now','here','there','so','if','because','while','although','though'
  };

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('지문 기반 단어시험 — 검토 및 프로토타입'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!_started) ...[
                const Text('【검토 결과 요약】', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.amber)),
                const SizedBox(height: 6),
                const Text(
                  '• 가능: 입력 지문에서 주요 단어를 추출 → 유의어/반의어/뜻 고르기 형태의 단어시험 제작 가능.\n'
                  '• 고등 rich 단어(hight_words.json)의 WordGroup(synonyms + antonyms + difference) 구조를 재사용하여 "유의어와 반의어까지 추가된" 느낌을 줄 수 있음.\n'
                  '• 초/중/고등 선택: GradeBand(enum) + WordTheme.gradeBand 로 이미 설계되어 있음. 선택한 band에 맞는 테마/단어 필터링 또는 난이도 조정된 distractor 생성이 가능.\n'
                  '• 제한: 완전 자동 "지문 단어 → 정확한 실시간 유의어"는 offline 환경에서 curated 사전이 없으면 한계. high_words groups에 매칭되는 단어는 풍부하게, 나머지는 passage 내 다른 단어로 distractor 처리 + 간단 뜻 매칭.',
                  style: TextStyle(fontSize: 12, height: 1.35),
                ),
                const SizedBox(height: 10),
                const Text('단어 수준 선택 (초·중·고등)', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  children: [
                    ChoiceChip(
                      label: const Text('초등'),
                      selected: _selectedBand == GradeBand.elementary,
                      onSelected: (_) => setState(() => _selectedBand = GradeBand.elementary),
                    ),
                    ChoiceChip(
                      label: const Text('중등'),
                      selected: _selectedBand == GradeBand.middle,
                      onSelected: (_) => setState(() => _selectedBand = GradeBand.middle),
                    ),
                    ChoiceChip(
                      label: const Text('고등'),
                      selected: _selectedBand == GradeBand.high,
                      onSelected: (_) => setState(() => _selectedBand = GradeBand.high),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text('※ 고등 선택 시 high_words.json의 synonym/antonym 그룹을 우선 사용합니다.', style: TextStyle(fontSize: 11, color: Colors.white70)),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _generateAndStart,
                  child: const Text('이 설정으로 단어시험 생성 & 시작'),
                ),
              ] else if (!_finished) ...[
                Text('문제 ${_qIndex + 1} / ${_questions.length}', style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(_questions[_qIndex].prompt, style: const TextStyle(fontSize: 15)),
                const SizedBox(height: 10),
                ..._questions[_qIndex].choices.asMap().entries.map((e) {
                  final idx = e.key;
                  final choice = e.value;
                  return ListTile(
                    title: Text(choice),
                    onTap: () => _answer(idx),
                    tileColor: Colors.white10,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  );
                }),
                if (_lastAnswerFeedback != null) ...[
                  const SizedBox(height: 8),
                  Text(_lastAnswerFeedback!, style: const TextStyle(color: Colors.amber)),
                ],
              ] else ...[
                Text('단어시험 완료 — 점수: $_score / ${_questions.length}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('실제 앱에서는 word_quiz_screen 스타일로 이어가거나, band별 정식 WordTheme으로 저장할 수 있습니다.'),
              ],
            ],
          ),
        ),
      ),
      actions: [
        if (_finished)
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('닫기'),
          )
        else if (_started)
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('중단'),
          )
        else
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('취소')),
      ],
    );
  }

  Future<void> _generateAndStart() async {
    final words = _extractContentWords(widget.passage.displayText);
    if (words.length < 4) {
      setState(() {
        _questions = [
          _PassageWordQuestion(
            prompt: '샘플: "beautiful" 의 유의어는?',
            choices: ['ugly', 'pretty', 'angry', 'quiet', 'calm'],
            correctIndex: 1,
          ),
        ];
      });
    } else {
      // 실제 WordRepository 로드해서 high group 매칭 시도 (고등 우선)
      final repo = WordRepository();
      final themes = await repo.loadThemes();
      final bandThemes = themes.where((t) => t.gradeBand == _selectedBand).toList();

      final qs = <_PassageWordQuestion>[];
      final used = <String>{};

      for (final w in words.take(8)) {
        if (used.contains(w)) continue;
        used.add(w);

        // high group 매칭 우선 (syn/ant 풍부)
        WordGroup? matchedGroup;
        for (final t in bandThemes) {
          matchedGroup = t.groupFor(w);
          if (matchedGroup != null) break;
        }

        if (matchedGroup != null && matchedGroup.synonyms.isNotEmpty) {
          // 유의어 고르기
          final syn = matchedGroup.synonyms.first;
          final distractors = <String>[];
          // 다른 passage 단어 + ant 중 일부
          for (final other in words) {
            if (other != w) distractors.add(other);
          }
          while (distractors.length < McQuestionUtils.distractorCount) {
            distractors.add(
              matchedGroup.antonyms.isNotEmpty
                  ? matchedGroup.antonyms.first.en
                  : 'ordinary',
            );
          }
          final built = McQuestionUtils.buildFiveChoices(
            correct: syn.en,
            distractorPool: distractors,
          );
          if (built == null) continue;
          qs.add(_PassageWordQuestion(
            prompt: '"$w" 의 유의어로 알맞은 것은? (고등 그룹 기반)',
            choices: built.options,
            correctIndex: built.correctIndex,
            note: matchedGroup.difference,
          ));
        } else {
          // 기본: passage 내 다른 단어로 "뜻/연관" MC (간단)
          final correct = w;
          final distr = words.where((x) => x != w).toList();
          while (distr.length < McQuestionUtils.distractorCount) {
            distr.add('example');
          }
          final built = McQuestionUtils.buildFiveChoices(
            correct: correct,
            distractorPool: distr,
          );
          if (built == null) continue;
          qs.add(_PassageWordQuestion(
            prompt: '지문에 나온 단어: "$w"  —  이 단어와 가장 가까운 것은?',
            choices: built.options,
            correctIndex: built.correctIndex,
          ));
        }
        if (qs.length >= 6) break;
      }

      setState(() {
        _questions = qs.isNotEmpty ? qs : [
          _PassageWordQuestion(
            prompt: '샘플 문제 (단어 부족)',
            choices: ['good', 'bad', 'fast', 'slow', 'calm'],
            correctIndex: 0,
          ),
        ];
        _started = true;
        _qIndex = 0;
        _score = 0;
        _lastAnswerFeedback = null;
      });
    }
  }

  List<String> _extractContentWords(String text) {
    final cleaned = text.toLowerCase().replaceAll(RegExp(r"[^a-zA-Z\s]"), ' ');
    final parts = cleaned.split(RegExp(r'\s+')).where((w) => w.length > 3 && !_stopwords.contains(w)).toList();
    final freq = <String, int>{};
    for (final p in parts) {
      freq[p] = (freq[p] ?? 0) + 1;
    }
    final sorted = freq.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return sorted.map((e) => e.key).toList();
  }

  void _answer(int choiceIdx) {
    final q = _questions[_qIndex];
    final correct = choiceIdx == q.correctIndex;
    if (correct) _score++;

    setState(() {
      _lastAnswerFeedback = correct
          ? '정답! ${q.note != null ? q.note : ""}'
          : '오답. 정답: ${q.choices[q.correctIndex]}';
    });

    Future.delayed(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      if (_qIndex + 1 < _questions.length) {
        setState(() {
          _qIndex++;
          _lastAnswerFeedback = null;
        });
      } else {
        setState(() {
          _finished = true;
        });
      }
    });
  }
}

class _PassageWordQuestion {
  _PassageWordQuestion({
    required this.prompt,
    required this.choices,
    required this.correctIndex,
    this.note,
  });

  final String prompt;
  final List<String> choices;
  final int correctIndex;
  final String? note;
}
