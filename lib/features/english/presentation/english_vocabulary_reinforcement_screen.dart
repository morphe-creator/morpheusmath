import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/services/mlkit_translation_service.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/english/domain/english_models.dart';
import 'package:morpheusmath/features/english/presentation/widgets/english_content_scaler.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/word_training/data/word_repository.dart';
import 'package:morpheusmath/features/word_training/domain/word_models.dart';
import 'package:morpheusmath/features/word_training/presentation/word_quiz_screen.dart';

/// 지문생산에서 새로 추가된 "어휘력 강화" 문제 유형
/// 
/// - 지문 전체 단어 추출 → 중복 제거
/// - 간단한 오프라인 품사 분류 (휴리스틱 + 규칙)
/// - 품사 칩 선택 → 해당 단어 목록 (체크박스/선택 가능)
/// - 사용자가 직접 암기할 단어 선택
/// - "암기단어목록 만들기" → 선택된 단어 + (가능한 경우) 유의어/반의어 표시
///   (고등 rich group 데이터 우선; 없으면 별도 방법으로 지문 내 관련어(같은 theme/passage peers) fallback)
/// 
/// 데이터 소스: assets/words/high*.json 등의 'groups' (curated essential+syn/ant clusters per Day/Passage).
///   WordRepository.loadThemes() 파싱 → WordTheme.groups + global index.
///   groupForWord / getContextualRelated 로 매칭.
///   저장 시(나의 단어장)에도 groups carry-over 적용.
/// POS는 완벽한 linguistic tagger가 아니지만 학습용으로는 충분한 수준의 휴리스틱.
class EnglishVocabularyReinforcementScreen extends ConsumerStatefulWidget {
  const EnglishVocabularyReinforcementScreen({
    super.key,
    required this.passage,
    required this.sentences,
    this.targetDifficulty = GradeBand.high,
  });

  final EnglishPassage passage;
  final List<String> sentences;
  final GradeBand targetDifficulty;  // 지문 생산 시 선택한 난이도 (초/중/고)

  @override
  ConsumerState<EnglishVocabularyReinforcementScreen> createState() =>
      _EnglishVocabularyReinforcementScreenState();
}

class _EnglishVocabularyReinforcementScreenState
    extends ConsumerState<EnglishVocabularyReinforcementScreen> {
  late List<String> _allUniqueWords;
  Map<String, List<String>> _posGroups = {};
  final Set<String> _selectedWords = {};

  String _currentPos = '전체';
  bool _loading = true;
  bool _showingMemorizationList = false;

  List<_EnrichedWord> _memorizationList = [];
  var _speechSerial = 0;

  // ML Kit 버튼으로 번역된 의미만 저장/표시 (기존 DB 자동 제공 제거)
  // 어휘력 강화 진입 → 단어 목록에 ML Kit 아이콘 버튼 나타남 → 누르면 단어 번역 입력
  Map<String, String> _wordMeanings = {};

  // For visible "from the very beginning" ML Kit readiness UX
  bool _mlPreparing = false;
  bool _mlReady = false;

  final List<String> _posOrder = ['전체', '명사', '동사', '형용사', '부사', '기타'];

  String _difficultyLabel(GradeBand band) {
    switch (band) {
      case GradeBand.elementary: return '초등';
      case GradeBand.middle: return '중등';
      case GradeBand.high: return '고등';
    }
  }

  double _fs(double base) =>
      vocabReinforcementFontSize(context, ref, base);

  late final void Function() _mlDownloadListener;

  @override
  void initState() {
    super.initState();
    _analyzePassage();

    // Listen to the service's download notifier so the banner and ML chips
    // update in real time even when the early preload (or a tap) flips
    // the "isDownloading" state. This makes long downloads clearly visible.
    _mlDownloadListener = () {
      if (mounted) setState(() {});
    };
    MlKitTranslationService().downloadingNotifier.addListener(_mlDownloadListener);
  }

  @override
  void dispose() {
    _speechSerial++;
    unawaited(ref.read(wordTtsServiceProvider).stop());
    MlKitTranslationService().downloadingNotifier.removeListener(_mlDownloadListener);
    super.dispose();
  }

  Future<void> _speakEssentialVocab(String en, String? ko) async {
    final word = en.trim();
    if (word.isEmpty) return;
    final serial = ++_speechSerial;
    final tts = ref.read(wordTtsServiceProvider);
    await tts.speakEnglish(word);
    final meaning = ko?.trim() ?? '';
    if (meaning.isEmpty) return;
    await Future<void>.delayed(const Duration(milliseconds: 180));
    if (!mounted || serial != _speechSerial) return;
    await tts.speakKorean(meaning);
  }

  Future<void> _analyzePassage() async {
    setState(() => _loading = true);

    final fullText = widget.passage.displayText.isNotEmpty
        ? widget.passage.displayText
        : widget.sentences.join(' ');

    // 1. 기본 content word 추출 + 중복 제거
    final rawWords = _extractAndDedupContentWords(fullText);

    // 2. 난이도에 따른 하위 레벨 단어 제외 (사용자 요청)
    //   - 초등: 기본 content word만 (추가 제외 거의 없음)
    //   - 중등: 초등 단어 제외
    //   - 고등: 초등 + 중등 단어 제외
    final lowerLevelExclude = await _getLowerLevelExcludeWords(widget.targetDifficulty);

    final filtered = rawWords.where((w) => !lowerLevelExclude.contains(w.toLowerCase())).toList();

    _allUniqueWords = filtered;

    // 3. 품사별 그룹화 (오프라인 휴리스틱)
    _posGroups = _groupByPos(_allUniqueWords);

    // Early ML Kit model preparation (the design the user requested):
    // Install/start the on-device models as soon as we enter the English vocab feature
    // so the "ML" buttons in the word list are instantly usable (no per-tap download delay).
    _ensureMlModelsEarly();

    // Meanings are populated ONLY when the user explicitly taps the ML button in the list
    // (per previous request: remove automatic DB interpretation provision in this screen).
    _wordMeanings = {};

    setState(() => _loading = false);
  }

  /// target 난이도보다 낮은 레벨의 단어들을 수집하여 제외 세트 반환
  Future<Set<String>> _getLowerLevelExcludeWords(GradeBand target) async {
    final repo = WordRepository();
    final allThemes = await repo.loadThemes();
    final exclude = <String>{};

    for (final theme in allThemes) {
      final band = theme.gradeBand;
      bool shouldExclude = false;

      if (target == GradeBand.middle && band == GradeBand.elementary) {
        shouldExclude = true;
      } else if (target == GradeBand.high && (band == GradeBand.elementary || band == GradeBand.middle)) {
        shouldExclude = true;
      }
      // elementary: 아무것도 추가 제외하지 않음 (기본 stopword만)

      if (shouldExclude) {
        for (final w in theme.words) {
          exclude.add(w.en.toLowerCase());
        }
      }
    }
    return exclude;
  }

  List<String> _extractAndDedupContentWords(String text) {
    const stops = {
      'the', 'a', 'an', 'is', 'are', 'was', 'were', 'be', 'been', 'have', 'has', 'had',
      'do', 'does', 'did', 'to', 'of', 'and', 'or', 'but', 'in', 'on', 'at', 'for', 'with',
      'by', 'from', 'as', 'that', 'this', 'it', 'its', 'he', 'she', 'they', 'we', 'you', 'i',
      'me', 'my', 'his', 'her', 'very', 'much', 'more', 'some', 'any', 'all', 'each', 'other',
      'than', 'then', 'now', 'here', 'there', 'so', 'if', 'because', 'will', 'would', 'can',
      'could', 'should', 'may', 'might', 'must', 'shall', 'about', 'into', 'through', 'during',
      'before', 'after', 'above', 'below', 'between', 'under', 'again', 'further', 'once'
    };

    final cleaned = text.toLowerCase().replaceAll(RegExp(r"[^a-zA-Z\s]"), ' ');
    final parts = cleaned
        .split(RegExp(r'\s+'))
        .where((w) => w.length > 3 && !stops.contains(w))
        .toList();

    final freq = <String, int>{};
    for (final p in parts) {
      freq[p] = (freq[p] ?? 0) + 1;
    }

    final sorted = freq.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return sorted.map((e) => e.key).toList();
  }

  /// 매우 가벼운 오프라인 품사 분류기 (규칙 기반 + 간단 사전)
  /// 완벽한 정확도를 목표로 하지 않음. 학습용으로 "대략적인" 그룹핑.
  String _classifyPos(String word) {
    final w = word.toLowerCase();

    // 불규칙 복수형 및 흔한 명사 (children 등 명백한 명사가 '기타'로 나오는 문제 보강)
    const irregularNouns = {
      'children', 'child', 'men', 'man', 'women', 'woman',
      'feet', 'foot', 'teeth', 'tooth', 'mice', 'mouse',
      'geese', 'goose', 'sheep', 'deer', 'fish', 'species',
      'series', 'means', 'data', 'phenomena', 'criteria'
    };
    if (irregularNouns.contains(w)) return '명사';

    // 부사 (가장 명확한 규칙)
    if (w.endsWith('ly') || w.endsWith('ward') || w.endsWith('wise')) {
      return '부사';
    }

    // 형용사 흔한 접미사
    if (w.endsWith('ous') ||
        w.endsWith('ful') ||
        w.endsWith('able') ||
        w.endsWith('ible') ||
        w.endsWith('ive') ||
        w.endsWith('less') ||
        w.endsWith('ish') ||
        w.endsWith('al') && w.length > 5) {
      return '형용사';
    }

    // 명사 흔한 접미사 (er/or 추가)
    if (w.endsWith('tion') ||
        w.endsWith('sion') ||
        w.endsWith('ment') ||
        w.endsWith('ness') ||
        w.endsWith('ity') ||
        w.endsWith('ance') ||
        w.endsWith('ence') ||
        w.endsWith('ship') ||
        w.endsWith('hood') ||
        w.endsWith('dom') ||
        w.endsWith('er') && w.length > 4 ||
        w.endsWith('or')) {
      return '명사';
    }

    // 동사 흔한 패턴 (과거/현재분사/3인칭)
    if (w.endsWith('ing') ||
        w.endsWith('ed') && !w.endsWith('ied') ||
        w.endsWith('es') ||
        w.endsWith('ize') ||
        w.endsWith('ise')) {
      return '동사';
    }

    // 매우 흔한 동사/명사/형용사 하드코딩 (학습 지문에서 자주 나오는 것)
    const verbHints = {'make', 'take', 'give', 'get', 'go', 'come', 'see', 'know', 'think', 'say', 'tell', 'ask', 'use', 'work', 'play', 'study', 'learn', 'teach', 'help', 'need', 'want', 'like', 'love', 'hate', 'feel', 'look', 'find', 'keep', 'let', 'put', 'run', 'walk', 'sit', 'stand', 'become'};
    if (verbHints.contains(w)) return '동사';

    const nounHints = {'time', 'way', 'day', 'year', 'work', 'life', 'world', 'school', 'home', 'family', 'friend', 'person', 'place', 'thing', 'idea', 'problem', 'question', 'answer', 'result', 'effect', 'change', 'development', 'information', 'knowledge', 'experience', 'child', 'children', 'man', 'men', 'woman', 'women'};
    if (nounHints.contains(w)) return '명사';

    const adjHints = {'good', 'bad', 'big', 'small', 'new', 'old', 'high', 'low', 'great', 'important', 'different', 'similar', 'possible', 'difficult', 'easy', 'strong', 'weak', 'happy', 'sad', 'beautiful', 'interesting', 'special', 'general', 'public', 'private', 'natural', 'social', 'economic', 'political'};
    if (adjHints.contains(w)) return '형용사';

    return '기타';
  }

  Map<String, List<String>> _groupByPos(List<String> words) {
    final groups = <String, List<String>>{
      '명사': [],
      '동사': [],
      '형용사': [],
      '부사': [],
      '기타': [],
    };

    for (final w in words) {
      final pos = _classifyPos(w);
      groups[pos]!.add(w);
    }

    // 전체도 별도로 유지
    return {
      '전체': words,
      ...groups,
    };
  }

  List<String> get _currentWords {
    if (_currentPos == '전체') return _allUniqueWords;
    return _posGroups[_currentPos] ?? [];
  }

  Future<void> _buildMemorizationList() async {
    if (_selectedWords.isEmpty) return;

    setState(() => _loading = true);

    final result = <_EnrichedWord>[];

    for (final word in _selectedWords) {
      // 문맥 문장 찾기 (예시용, 뜻으로는 사용하지 않음)
      String context = widget.sentences.firstWhere(
        (s) => s.toLowerCase().contains(word),
        orElse: () => widget.sentences.isNotEmpty ? widget.sentences.first : '',
      );
      if (context.length > 85) {
        context = '${context.substring(0, 82)}...';
      }

      // ML Kit 버튼(이 화면 단어 목록)으로 요청한 의미 우선.
      // (사용자 요청: 기존 DB 자동 해석 제공 제거 — 목록에서는 ML 버튼으로만 채움)
      // 암기 목록 만들기 시 ML 의미 없으면 DB fallback.
      String? meaning = _wordMeanings[word];
      if (meaning == null || meaning.trim().isEmpty) {
        meaning = await wordRepository.getPrioritizedMeaning(word);
      }

      // WordGroup 매칭 (유의어/반의어, 고등 rich 데이터) — 이제 repo index 사용 (별도 robust 방법)
      WordGroup? group = wordRepository.groupForWord(word);

      List<String> syns = [];
      List<String> ants = [];
      String? diff;

      if (group != null) {
        syns = group.synonyms.map((s) => '${s.en} (${s.ko})').toList();
        ants = group.antonyms.map((a) => '${a.en} (${a.ko})').toList();
        diff = group.difference.isNotEmpty ? group.difference : null;
      }

      // 별도의 fallback 방법: rich group가 없으면 같은 theme/passage 의 다른 단어들을 "지문 관련어"로 제공
      // (데이터 sparsity 해결: curated groups가 sparse하므로 contextual peers로 보완)
      List<String> related = [];
      if (syns.isEmpty && ants.isEmpty) {
        related = await wordRepository.getContextualRelated(word, max: 3);
      }

      result.add(_EnrichedWord(
        word: word,
        context: context,
        pos: _classifyPos(word),
        meaning: meaning,  // 이미 ' / ' 로 합쳐진 모든 DB 의미
        synonyms: syns,
        antonyms: ants,
        difference: diff,
        relatedWords: related,
      ));
    }

    // 자동 ML Kit 번역으로 뜻 보강 (사용자 요청: 단어 암기 선택 시 자동으로 ML Kit 돌려 **단어 자체**의 뜻 제공)
    // DB에 의미가 없는 단어들에 대해 **단어 단독**을 ML Kit로 번역 (지문 문장 번역이 아님!)
    // DB에서 여러 의미를 ' / ' 로 합쳐서 모든 뜻 표시.
    Map<String, String> mlMeanings = {};
    final needsMlItems = result.where((e) => e.meaning == null || e.meaning!.trim().isEmpty).toList();
    if (needsMlItems.isNotEmpty) {
      try {
        // 모델 다운로드/번역이 오래 걸릴 수 있으므로 타임아웃으로 버퍼링 방지
        mlMeanings = await _getMlKitWordMeanings(needsMlItems)
            .timeout(const Duration(seconds: 8), onTimeout: () => {});
      } catch (_) {
        // ML Kit 실패/타임아웃 시 조용히 넘어감 (DB 의미만 사용)
      }
    }

    // ML 의미로 재구성 (final 필드이므로 새 객체 생성) — relatedWords 등 기존 정보 유지
    // DB 의미는 이미 여러 뜻이 ' / ' 로 합쳐져 있음. ML은 DB 없을 때만 단어 번역으로 보강.
    final finalList = <_EnrichedWord>[];
    for (final item in result) {
      final mlMeaning = mlMeanings[item.word];
      finalList.add(_EnrichedWord(
        word: item.word,
        context: item.context,
        pos: item.pos,
        meaning: item.meaning?.isNotEmpty == true ? item.meaning : mlMeaning,
        synonyms: item.synonyms,
        antonyms: item.antonyms,
        difference: item.difference,
        relatedWords: item.relatedWords,
      ));
    }

    setState(() {
      _memorizationList = finalList;
      _showingMemorizationList = true;
      _loading = false;
    });
  }

  /// Batch ML Kit word translation (used when building the memorization list).
  /// Delegates to the shared service so the early ensureModelsDownloaded() pays off.
  Future<Map<String, String>> _getMlKitWordMeanings(List<_EnrichedWord> items) async {
    final service = MlKitTranslationService();
    final words = items.map((e) => e.word).toList();
    return service.translateWords(words);
  }

  // Early ML Kit model download using the shared service (called from _analyzePassage).
  // "애초에 ML Kit를 설치하고 시작되도록" — proactively kick off the model download
  // the moment we enter the vocab feature (which shows the per-word ML buttons).
  // We track preparing/ready state so we can surface a small banner and update the ML chips.
  void _ensureMlModelsEarly() {
    if (_mlReady || _mlPreparing) return;

    setState(() => _mlPreparing = true);

    MlKitTranslationService().ensureModelsDownloaded(wifiOnly: false).then((success) {
      if (mounted) {
        setState(() {
          _mlPreparing = false;
          _mlReady = success;
        });
      }
    });
  }

  /// ML Kit 단일 단어 번역 (어휘력 강화 목록에서 "ML" 버튼으로 사용)
  /// Delegates to the shared service (which will trigger ensure if needed).
  ///
  /// Immediate feedback is critical: when download is still happening (long first-time
  /// 30-50MB buffer), we instantly show a "다운로드 중..." placeholder in the meaning slot
  /// so the user sees the app is working and does not think it is frozen or errored.
  Future<void> _mlTranslateWord(String word) async {
    if (word.trim().isEmpty) return;

    final service = MlKitTranslationService();

    // Instant visible response on tap — prevents "nothing happens for a long time" perception.
    setState(() {
      _wordMeanings[word] = '⏳ ML Kit 모델 다운로드/번역 중...\n(최초 1회, 30~50MB, 잠시만 기다려 주세요)';
    });

    try {
      final meaning = await service.translateWord(word.trim());
      if (meaning.isNotEmpty) {
        setState(() {
          _wordMeanings[word] = meaning;
        });
      } else {
        // Fallback clear the placeholder if empty result
        setState(() {
          _wordMeanings.remove(word);
        });
      }
    } catch (e) {
      if (mounted) {
        // Clear the temporary message and show error
        setState(() {
          _wordMeanings.remove(word);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('ML Kit 번역 실패: $e')),
        );
      }
    }
  }

  void _toggleWord(String word) {
    setState(() {
      if (_selectedWords.contains(word)) {
        _selectedWords.remove(word);
      } else {
        _selectedWords.add(word);
      }
    });
  }

  void _resetSelection() {
    setState(() {
      _selectedWords.clear();
      _showingMemorizationList = false;
      _memorizationList.clear();
      _currentPos = '전체';
      _inStudy = false;
      _studyIndex = 0;
      _studyShowBack = false;
    });
  }

  // 학습 모드 (기존 단어장/플래시카드 스타일)
  bool _inStudy = false;
  int _studyIndex = 0;
  bool _studyShowBack = false;

  void _startStudyMode() {
    if (_memorizationList.isEmpty) return;
    setState(() {
      _inStudy = true;
      _studyIndex = 0;
      _studyShowBack = false;
    });
  }

  /// 어휘력 강화에서 선택한 단어들을 "나의 단어장"으로 저장하고, 단어 테스트(퀴즈)를 시작한다.
  Future<void> _saveToMyWordbookAndStartTest() async {
    if (_memorizationList.isEmpty) return;

    final passageTitle = widget.passage.title.isNotEmpty ? widget.passage.title : '지문';
    final themeTitle = '$passageTitle 단어';

    // WordEntry 목록 생성 (의미가 있으면 사용, 없으면 단어 자체)
    final entries = _memorizationList.map((item) {
      final ko = (item.meaning != null && item.meaning!.trim().isNotEmpty)
          ? item.meaning!.trim()
          : item.word;
      return WordEntry(
        en: item.word,
        ko: ko,
        pos: item.pos,
      );
    }).toList();

    final themeId = 'my_${DateTime.now().millisecondsSinceEpoch}';

    // 별도의 방법 적용: 저장 시 asset high rich groups를 cross-reference 해서 포함
    // (user theme이 항상 groups:[] 였던 문제 해결 — syn/ant가 "나의 단어장"에도 잘 반영되도록)
    final wordListForGroups = _memorizationList.map((i) => i.word).toList();
    final carriedGroups = wordRepository.collectGroupsForWords(wordListForGroups);

    final userTheme = WordTheme(
      id: themeId,
      gradeBand: GradeBand.high, // my 탭에서 id prefix로 필터
      nameKo: themeTitle,
      nameEn: '$passageTitle Words',
      words: entries,
      groups: carriedGroups,
    );

    try {
      await wordRepository.saveUserWordTheme(userTheme);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('"$themeTitle" 이(가) 나의 단어장에 저장되었습니다.')),
      );

      // 단어 테스트 시작 (기존 단어 퀴즈 시스템 사용)
      // 적당한 개수 (최대 15개 정도)
      final testCount = _memorizationList.length.clamp(5, 15);

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => WordQuizScreen(
            themeId: themeId,
            count: testCount,
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('저장 중 오류: $e')),
        );
      }
    }
  }

  void _nextStudyCard() {
    setState(() {
      if (_studyIndex < _memorizationList.length - 1) {
        _studyIndex++;
        _studyShowBack = false;
      } else {
        // 마지막 카드 후 종료
        _inStudy = false;
        _studyIndex = 0;
        _studyShowBack = false;
      }
    });
  }

  void _flipStudyCard() {
    setState(() {
      _studyShowBack = !_studyShowBack;
    });
  }

  @override
  Widget build(BuildContext context) {
    final totalWords = _allUniqueWords.length;

    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('어휘력 강화 - 지문 단어 암기 선택'),
          actions: [
            const Padding(
              padding: EdgeInsets.only(right: 4),
              child: VocabReinforcementFontScaleControls(),
            ),
            if (_showingMemorizationList)
              TextButton(
                onPressed: _resetSelection,
                child: const Text('다시 선택'),
              ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: responsivePadding(context),
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _inStudy
                    ? _buildStudyView()
                    : _showingMemorizationList
                        ? _buildMemorizationView()
                        : _buildSelectionView(totalWords),
          ),
        ),
      ),
    );
  }

  Widget _buildSelectionView(int totalWords) {
    final currentList = _currentWords;
    final scale = ref.watch(vocabReinforcementFontScaleProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '지문 단어 (난이도: ${_difficultyLabel(widget.targetDifficulty)} • $totalWords개)',
          style: TextStyle(
            color: Colors.amberAccent,
            fontSize: _fs(15),
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '품사 선택 후 단어 탭으로 암기할 단어 선택 (4열 그리드, 단어 아래 뜻 표시)',
          style: TextStyle(color: Colors.white70, fontSize: _fs(12)),
        ),
        const SizedBox(height: 8),

        // Visible ML Kit download progress banner.
        // Shown while the (one-time) on-device model download is active, whether started
        // early at English maker/training entry or triggered by an explicit "ML" tap.
        // Strong reassuring message + spinner because the first download (30-50MB) can take
        // a long time on slow networks; users must not mistake it for a freeze or error.
        if (_mlPreparing || MlKitTranslationService().isDownloading)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.orange.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.orangeAccent.withValues(alpha: 0.5)),
            ),
            child: Row(
              children: const [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.orangeAccent),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'ML Kit (온디바이스 번역) 모델 다운로드 중입니다.\n'
                    '• 최초 1회만 (EN + KO 모델, 약 30~50MB)\n'
                    '• 네트워크 속도에 따라 20초 ~ 몇 분 걸릴 수 있습니다.\n'
                    '• 이 과정은 정상이며 앱이 멈춘 게 아닙니다. 기다려 주세요!\n'
                    '준비 완료되면 "ML" 버튼이 즉시 동작합니다.',
                    style: TextStyle(color: Colors.orangeAccent, fontSize: 11, height: 1.25),
                  ),
                ),
              ],
            ),
          ),

        // POS 칩들 (컴팩트하게 유지, 슬라이드)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _posOrder.map((pos) {
              final count = pos == '전체' ? totalWords : (_posGroups[pos]?.length ?? 0);
              final isSelected = _currentPos == pos;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text('$pos ($count)', style: const TextStyle(fontSize: 12)),
                  selected: isSelected,
                  onSelected: (_) {
                    setState(() => _currentPos = pos);
                  },
                  selectedColor: Colors.tealAccent.withValues(alpha: 0.3),
                  labelPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 0),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),

        // 단어 선택: 4열 그리드 (보이는 개수 대폭 증가, 불필요한 카드 여백 줄임)
        Expanded(
          child: currentList.isEmpty
              ? const Center(child: Text('해당 품사에 단어가 없습니다.', style: TextStyle(color: Colors.white54)))
              : GridView.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 6,
                    mainAxisSpacing: 6,
                    childAspectRatio: 1.85 / scale.clamp(0.75, 1.2),
                  ),
                  itemCount: currentList.length,
                  itemBuilder: (context, index) {
                    final word = currentList[index];
                    final isSelected = _selectedWords.contains(word);
                    final pos = _classifyPos(word);

                    final meaning = _wordMeanings[word];
                    return GestureDetector(
                      onTap: () {
                        unawaited(_speakEssentialVocab(word, meaning));
                        _toggleWord(word);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSelected 
                              ? Colors.teal.withValues(alpha: 0.22) 
                              : Colors.white.withValues(alpha: 0.035),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected ? Colors.tealAccent : Colors.white24,
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // 단어 + ML Kit 버튼 (어휘력 강화 진입 시 단어 목록에서 항상 보이도록)
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    word,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: _fs(12),
                                      fontWeight: FontWeight.w600,
                                    ),
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                // 명시적 ML Kit 버튼 (어휘력 강화 진입 시 단어 목록에서 항상 보이도록)
                                // While the early ensure is still downloading models, show a tiny spinner
                                // so the user sees that "ML" is being prepared from entry ("애초에 설치").
                                GestureDetector(
                                  onTap: () => _mlTranslateWord(word),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                    decoration: BoxDecoration(
                                      color: Colors.cyan.withValues(alpha: 0.18),
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                    child: (_mlPreparing || MlKitTranslationService().isDownloading)
                                        ? const SizedBox(
                                            width: 12,
                                            height: 10,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 1.8,
                                              color: Colors.cyanAccent,
                                            ),
                                          )
                                        : const Text(
                                            'ML',
                                            style: TextStyle(
                                              fontSize: 8,
                                              color: Colors.cyanAccent,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 1),
                            Text(
                              pos,
                              style: TextStyle(color: Colors.white54, fontSize: _fs(9)),
                            ),
                            // ML Kit로 번역한 의미만 표시 (기존 DB 자동 해석 제공 제거)
                            if (meaning != null && meaning.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 1),
                                child: Text(
                                  meaning,
                                  style: TextStyle(
                                    color: Colors.lightGreenAccent,
                                    fontSize: _fs(9),
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            if (isSelected)
                              const Icon(Icons.check_circle, size: 12, color: Colors.tealAccent),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: Text(
                '선택된 단어: ${_selectedWords.length}개',
                style: const TextStyle(color: Colors.white70),
              ),
            ),
            ElevatedButton.icon(
              onPressed: _selectedWords.isEmpty ? null : _buildMemorizationList,
              icon: const Icon(Icons.playlist_add_check),
              label: const Text('암기단어목록 만들기'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          '※ 품사 분류는 학습용 휴리스틱입니다.',
          style: TextStyle(color: Colors.white38, fontSize: 10),
        ),
      ],
    );
  }

  Widget _buildStudyView() {
    if (_memorizationList.isEmpty) return const Center(child: Text('학습할 단어가 없습니다.'));

    final current = _memorizationList[_studyIndex];
    final front = current.word;
    final back = [
      if (current.meaning != null && current.meaning!.isNotEmpty) '뜻: ${current.meaning}',
      if (current.synonyms.isNotEmpty) '유의어: ${current.synonyms.join(", ")}',
      if (current.antonyms.isNotEmpty) '반의어: ${current.antonyms.join(", ")}',
      if (current.difference != null) '구분: ${current.difference}',
      if (current.relatedWords.isNotEmpty) '지문 관련어 (참고): ${current.relatedWords.join(", ")}',
      if (current.context.isNotEmpty) '예문: ${current.context}',
    ].join('\n');

    return Column(
      children: [
        Text(
          '암기 학습 (${_studyIndex + 1} / ${_memorizationList.length})',
          style: TextStyle(color: Colors.amberAccent, fontSize: _fs(16)),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: GestureDetector(
            onTap: _flipStudyCard,
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.tealAccent.withValues(alpha: 0.4)),
              ),
              child: Center(
                child: SingleChildScrollView(
                  child: Text(
                    _studyShowBack ? back : front,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: _studyShowBack ? _fs(16) : _fs(32),
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
        ),
        Text(
          _studyShowBack ? '탭하여 앞면 보기' : '탭하여 뜻/유의반의어 보기',
          style: const TextStyle(color: Colors.white54),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: _nextStudyCard,
          icon: const Icon(Icons.arrow_forward),
          label: Text(_studyIndex < _memorizationList.length - 1 ? '다음 단어' : '학습 종료'),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => setState(() {
            _inStudy = false;
            _studyShowBack = false;
          }),
          child: const Text('목록으로 돌아가기'),
        ),
      ],
    );
  }

  Widget _buildMemorizationView() {
    if (_memorizationList.isEmpty) {
      return const Center(child: Text('선택된 단어가 없습니다.'));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '암기 단어 목록',
          style: TextStyle(
            color: Colors.amberAccent,
            fontSize: _fs(20),
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '총 ${_memorizationList.length}개 선택됨 • 뜻은 DB/ML로 자동 제공. 유의/반의어는 rich 데이터 있을 때만, 없으면 지문 관련어(참고)로 표시.',
          style: TextStyle(color: Colors.white70, fontSize: _fs(12)),
        ),
        const SizedBox(height: 12),

        Expanded(
          child: ListView.separated(
            itemCount: _memorizationList.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = _memorizationList[index];
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.tealAccent.withValues(alpha: 0.25)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          item.word,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: _fs(18),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.teal.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            item.pos,
                            style: TextStyle(color: Colors.tealAccent, fontSize: _fs(11)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    // Word DB 뜻 우선 표시 (사용자 요청)
                    if (item.meaning != null && item.meaning!.isNotEmpty)
                      Text(
                        '뜻: ${item.meaning}',
                        style: TextStyle(color: Colors.lightGreenAccent, fontSize: _fs(14)),
                      ),
                    const SizedBox(height: 6),
                    if (item.context.isNotEmpty)
                      Text(
                        '지문 예: ${item.context}',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: _fs(13),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    const SizedBox(height: 10),

                    // 유의어
                    if (item.synonyms.isNotEmpty) ...[
                      Text(
                        '유의어',
                        style: TextStyle(
                          color: Colors.lightGreenAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: _fs(12),
                        ),
                      ),
                      Wrap(
                        spacing: 6,
                        children: item.synonyms.map((s) => Chip(
                          label: Text(s, style: TextStyle(fontSize: _fs(12))),
                          backgroundColor: Colors.green.withValues(alpha: 0.15),
                          labelStyle: const TextStyle(color: Colors.white),
                        )).toList(),
                      ),
                      const SizedBox(height: 6),
                    ],

                    // 반의어
                    if (item.antonyms.isNotEmpty) ...[
                      Text(
                        '반의어',
                        style: TextStyle(
                          color: Colors.pinkAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: _fs(12),
                        ),
                      ),
                      Wrap(
                        spacing: 6,
                        children: item.antonyms.map((s) => Chip(
                          label: Text(s, style: TextStyle(fontSize: _fs(12))),
                          backgroundColor: Colors.pink.withValues(alpha: 0.15),
                          labelStyle: const TextStyle(color: Colors.white),
                        )).toList(),
                      ),
                    ],

                    if (item.difference != null && item.difference!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        '구분: ${item.difference}',
                        style: TextStyle(color: Colors.amberAccent, fontSize: _fs(12)),
                      ),
                    ],

                    if (item.synonyms.isEmpty && item.antonyms.isEmpty)
                      if (item.relatedWords.isNotEmpty)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '지문 관련어 (유의/반의어 데이터 없을 때 참고)',
                              style: TextStyle(
                                color: Colors.amberAccent,
                                fontWeight: FontWeight.bold,
                                fontSize: _fs(11),
                              ),
                            ),
                            Wrap(
                              spacing: 4,
                              children: item.relatedWords.map((s) => Chip(
                                label: Text(s, style: TextStyle(fontSize: _fs(10))),
                                backgroundColor: Colors.amber.withValues(alpha: 0.12),
                                labelStyle: const TextStyle(color: Colors.white),
                                padding: EdgeInsets.symmetric(horizontal: 4, vertical: 0),
                              )).toList(),
                            ),
                          ],
                        )
                      else
                        Text(
                          '(이 단어는 현재 단어 DB에 상세 유의/반의어 정보가 없습니다)',
                          style: TextStyle(color: Colors.white38, fontSize: _fs(11)),
                        ),
                  ],
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 12),
        Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _resetSelection,
                    child: const Text('단어 다시 선택하기'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _startStudyMode,
                    icon: const Icon(Icons.school),
                    label: const Text('암기용 플립카드 학습'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _saveToMyWordbookAndStartTest,
                    icon: const Icon(Icons.quiz),
                    label: const Text('나의 단어장에 저장 + 테스트'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _EnrichedWord {
  _EnrichedWord({
    required this.word,
    required this.context,
    required this.pos,
    this.meaning,
    this.synonyms = const [],
    this.antonyms = const [],
    this.difference,
    this.relatedWords = const [],
  });

  final String word;
  final String context;            // 지문 예시 (항상 별도 표시)
  final String pos;
  final String? meaning;           // 단어사전(DB) or ML Kit 단어 번역
  final List<String> synonyms;     // rich group from high data
  final List<String> antonyms;
  final String? difference;
  final List<String> relatedWords; // 별도 방법: same-theme contextual peers as fallback
}
