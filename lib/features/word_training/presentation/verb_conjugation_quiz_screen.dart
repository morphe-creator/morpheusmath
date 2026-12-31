import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/digital_ink_service.dart';
import 'package:morpheusmath/core/services/haptic_service.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/services/wallet_star_gate.dart';
import 'package:morpheusmath/core/widgets/star_burst_button.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/math_training/domain/grade_band.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/answer_confirm_button.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/answer_ink_control_bar.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/answer_ink_pad.dart';
import 'package:morpheusmath/features/word_training/presentation/widgets/verb_answer_ink_fields.dart';
import 'package:morpheusmath/features/word_training/data/verb_conjugation_repository.dart';
import 'package:morpheusmath/features/word_training/data/word_wrong_repository.dart';
import 'package:morpheusmath/features/word_training/domain/verb_conjugation_confusable.dart';
import 'package:morpheusmath/features/word_training/domain/verb_conjugation_models.dart';
import 'package:morpheusmath/features/word_training/domain/verb_conjugation_scoring.dart';
import 'package:morpheusmath/features/word_training/domain/word_quiz_mode.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';
import 'package:morpheusmath/features/word_training/presentation/word_library_theme.dart';

/// 주관식 입력 방식 (기본: 필기)
enum _SubjInputMode {
  /// 필기 인식 (기본)
  ink,

  /// 시스템 키보드 · 버튼식 텍스트 입력 (선택)
  keyboard,
}

/// 3단변화 테스트
/// - 객관식: 뜻 제시 → 원형·과거·분사 영어를 순서대로 선택 (혼동형 오답 포함)
/// - 주관식(단일): 예문 빈칸 1칸
/// - 주관식(종합): 뜻 보고 원형·과거·분사 모두 입력
class VerbConjugationQuizScreen extends ConsumerStatefulWidget {
  const VerbConjugationQuizScreen({
    super.key,
    required this.themeId,
    required this.count,
    this.testFormat = WordTestFormat.multipleChoice,
    this.themeIds = const [],
    this.comprehensive = false,
  });

  final String themeId;
  final List<String> themeIds;
  final int count;
  final WordTestFormat testFormat;
  final bool comprehensive;

  @override
  ConsumerState<VerbConjugationQuizScreen> createState() =>
      _VerbConjugationQuizScreenState();
}

class _McQuestion {
  _McQuestion({
    required this.entry,
    required this.promptTriple,
    required this.correctOrdered,
    required this.options,
  });

  final VerbConjugationEntry entry;
  final List<String> promptTriple; // 한글 뜻 3
  final List<String> correctOrdered; // 영어 3단
  final List<String> options; // 8
}

class _SubjQuestion {
  _SubjQuestion({
    required this.entry,
    required this.slot,
    required this.sentence,
    required this.exampleKo,
    required this.answer,
  });

  final VerbConjugationEntry entry;
  final VerbFormSlot slot;
  final String sentence;
  final String exampleKo;
  final String answer;
}

class _TripleSubjQuestion {
  _TripleSubjQuestion({
    required this.entry,
    required this.promptKo,
    required this.answers,
  });

  final VerbConjugationEntry entry;
  final String promptKo;
  final List<String> answers; // base, past, pp
}

class _VerbConjugationQuizScreenState
    extends ConsumerState<VerbConjugationQuizScreen> {
  final _rng = Random();
  final _inputCtrl = TextEditingController();
  final _baseCtrl = TextEditingController();
  final _pastCtrl = TextEditingController();
  final _ppCtrl = TextEditingController();
  final _inputFocus = FocusNode();
  final _baseFocus = FocusNode();
  final _pastFocus = FocusNode();
  final _ppFocus = FocusNode();

  /// 문항 안에서는 원형·과거·과거분사 필기를 각자 유지한다.
  List<GlobalKey<AnswerInkPadState>> _inkKeys = [];
  GlobalKey<AnswerInkPadState> get _inkKey =>
      _inkKeys[_useTripleSubj ? _activeTripleField : 0];

  VerbConjugationTheme? _theme;
  var _loadFailed = false;
  var _finished = false;
  var _index = 0;
  var _correctCount = 0;

  List<_McQuestion> _mc = [];
  List<_SubjQuestion> _subj = [];
  List<_TripleSubjQuestion> _tripleSubj = [];
  List<VerbConjugationEntry> _peerPool = [];

  final List<String?> _picked = [null, null, null];
  var _pickStep = 0;
  var _answered = false;
  var _lastOk = false;

  var _starCharged = false;
  var _starRefunded = false;
  var _blockedNoStars = false;

  /// 주관식 입력: 필기 기본, 키보드는 선택
  late _SubjInputMode _inputMode = digitalInkSupported
      ? _SubjInputMode.ink
      : _SubjInputMode.keyboard;

  /// 단일 주관식 필기 인식 결과
  var _inkAnswer = '';

  /// 마지막 필기 인식 후보들 (우선순위 순)
  List<String> _inkCandidates = [];

  /// 종합 주관식: 필기 대상 칸 (0 원형 · 1 과거 · 2 과거분사)
  var _activeTripleField = 0;

  /// 종합 주관식 칸별 인식 후보
  final List<List<String>> _tripleCandidates = [[], [], []];

  /// 종합 주관식 칸별 채점 결과 (확인 후)
  List<bool?>? _tripleSlotOk;

  bool get _useTripleSubj =>
      widget.comprehensive && widget.testFormat == WordTestFormat.subjective;

  @override
  void initState() {
    super.initState();
    _resetInkPad();
    _load();
    if (digitalInkSupported) {
      unawaited(DigitalInkService.instance.ensureReady());
    }
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _baseCtrl.dispose();
    _pastCtrl.dispose();
    _ppCtrl.dispose();
    _inputFocus.dispose();
    _baseFocus.dispose();
    _pastFocus.dispose();
    _ppFocus.dispose();
    super.dispose();
  }

  void _resetInkPad() {
    _inkKeys = List.generate(
      _useTripleSubj ? 3 : 1,
      (_) => GlobalKey<AnswerInkPadState>(),
    );
    _inkAnswer = '';
    _inkCandidates = [];
  }

  void _setInputMode(_SubjInputMode mode) {
    if (_answered || mode == _inputMode) return;
    // 키보드 모드 해제 시 포커스·키보드 내림
    FocusScope.of(context).unfocus();
    setState(() {
      _inputMode = mode;
      if (mode == _SubjInputMode.ink) {
        _resetInkPad();
      }
    });
  }

  void _showVoiceFeasibility() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          '음성 입력: 가능은 합니다. 현재 앱에는 TTS(읽어 주기)만 있고, '
          '말→글 인식(speech_to_text) 패키지·마이크 권한·영어 단어 인식 후처리가 필요합니다. '
          '짧은 동사 형태는 필기보다 오인식이 많을 수 있어, 다음 단계에서 푸시투톡으로 넣는 방안을 검토 중입니다.',
        ),
        duration: Duration(seconds: 6),
      ),
    );
  }

  MathGrade _gradeFromAccuracy(int correct, int total) {
    if (total <= 0) return MathGrade.c;
    final r = correct / total;
    if (r >= 1.0) return MathGrade.s;
    if (r >= 0.9) return MathGrade.a;
    if (r >= 0.75) return MathGrade.b;
    return MathGrade.c;
  }

  Future<void> _chargeStarForTest() async {
    if (_starCharged || _blockedNoStars) return;
    final ok = await WalletStarGate.spendForWordTest(
      ref,
      category: StarLedgerCategory.verbConjugation,
      labelKo: '동사 변화 테스트',
    );
    if (!mounted) return;
    if (!ok) {
      setState(() => _blockedNoStars = true);
      return;
    }
    setState(() => _starCharged = true);
  }

  Future<void> _exchangeThenEnter() async {
    final enter = await WalletStarGate.exchangeThenAskEnter(
      context: context,
      ref: ref,
      target: StarKind.blue,
    );
    if (!mounted) return;
    if (!enter) return;
    setState(() => _blockedNoStars = false);
    await _chargeStarForTest();
  }

  Future<void> _refundStarIfHighGrade(MathGrade grade) async {
    if (!_starCharged || _starRefunded) return;
    if (grade != MathGrade.s && grade != MathGrade.a) return;
    _starRefunded = true;
    await WalletStarGate.refundWordTestOnHighGrade(
      ref,
      labelKo: '동사 변화 A/S 환급',
    );
  }

  Future<void> _load() async {
    try {
      final ids = <String>{
        if (widget.themeIds.isNotEmpty) ...widget.themeIds else widget.themeId,
      }.where((id) => id.isNotEmpty).toList();

      final themes = <VerbConjugationTheme>[];
      final allEntries = <VerbConjugationEntry>[];
      for (final id in ids) {
        final t = await verbConjugationRepository.themeById(id);
        if (t == null || t.entries.isEmpty) continue;
        themes.add(t);
        allEntries.addAll(t.entries);
      }
      if (!mounted) return;
      if (themes.isEmpty || allEntries.isEmpty) {
        setState(() => _loadFailed = true);
        return;
      }

      _peerPool = List<VerbConjugationEntry>.from(allEntries);
      final pool = List<VerbConjugationEntry>.from(allEntries)..shuffle(_rng);
      final take = pool.take(widget.count.clamp(1, pool.length)).toList();

      final displayTheme = themes.length == 1
          ? themes.first
          : VerbConjugationTheme(
              id: 'conj_comprehensive',
              pattern: themes.first.pattern,
              nameKo: '3단변화 종합테스트',
              nameEn: 'Verb Forms Comprehensive',
              subtitleKo: '${themes.length}개 단어장 · ${take.length}문항',
              entries: take,
            );

      if (widget.testFormat == WordTestFormat.multipleChoice) {
        _mc = take.map(_buildMc).toList();
        _subj = [];
        _tripleSubj = [];
      } else if (_useTripleSubj) {
        _tripleSubj = take
            .map(
              (e) => _TripleSubjQuestion(
                entry: e,
                promptKo: '${e.baseKo} / ${e.pastKo} / ${e.ppKo}',
                answers: [e.base, e.past, e.pastParticiple],
              ),
            )
            .toList();
        _mc = [];
        _subj = [];
      } else {
        _subj = take.map(_buildSubj).toList();
        _mc = [];
        _tripleSubj = [];
      }

      setState(() {
        _theme = displayTheme;
        _loadFailed = false;
        _resetAnswerState();
      });
      await _chargeStarForTest();
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
    }
  }

  void _resetAnswerState() {
    _picked[0] = _picked[1] = _picked[2] = null;
    _pickStep = 0;
    _answered = false;
    _lastOk = false;
    _inputCtrl.clear();
    _baseCtrl.clear();
    _pastCtrl.clear();
    _ppCtrl.clear();
    _activeTripleField = 0;
    _tripleCandidates[0] = [];
    _tripleCandidates[1] = [];
    _tripleCandidates[2] = [];
    _tripleSlotOk = null;
    _resetInkPad();
    FocusScope.of(context).unfocus();
  }

  TextEditingController _tripleCtrlAt(int i) {
    switch (i) {
      case 0:
        return _baseCtrl;
      case 1:
        return _pastCtrl;
      default:
        return _ppCtrl;
    }
  }

  void _applyInk(int field, List<String> candidates) {
    if (candidates.isEmpty) return;
    if (_useTripleSubj) {
      if (_tripleSubj.isEmpty) return;
      final q = _tripleSubj[_index];
      final slot = VerbFormSlot.values[field];
      final chosen =
          VerbConjugationScoring.bestDisplay(
            candidates,
            q.answers[field],
            slot: slot,
          ) ??
          candidates.first;
      final cleaned = chosen.trim();
      if (cleaned.isEmpty) return;
      _tripleCtrlAt(field).text = cleaned;
      _tripleCandidates[field] = List<String>.from(candidates);
    } else {
      String chosen = candidates.first;
      if (_subj.isNotEmpty) {
        final q = _subj[_index];
        chosen =
            VerbConjugationScoring.bestDisplay(
              candidates,
              q.answer,
              slot: q.slot,
            ) ??
            candidates.first;
      }
      final cleaned = chosen.trim();
      if (cleaned.isEmpty) return;
      _inkAnswer = cleaned;
      _inputCtrl.text = cleaned;
      _inkCandidates = List<String>.from(candidates);
    }
  }

  void _markInkEdited(int field) {
    if (!mounted || _answered) return;
    setState(() {
      if (_useTripleSubj) {
        _tripleCandidates[field] = [];
        _tripleCtrlAt(field).clear();
      } else {
        _inkAnswer = '';
        _inkCandidates = [];
        _inputCtrl.clear();
      }
    });
  }

  /// 뜻 제시 → 영어 3단 + 혼동형 오답(cutted 등)
  _McQuestion _buildMc(VerbConjugationEntry e) {
    final built = VerbConjugationConfusable.buildMeaningToFormsMc(
      e,
      random: _rng,
      peerPool: _peerPool,
    );
    return _McQuestion(
      entry: e,
      promptTriple: built.promptMeanings,
      correctOrdered: built.correctForms,
      options: built.options,
    );
  }

  _SubjQuestion _buildSubj(VerbConjugationEntry e) {
    final slots = VerbFormSlot.values;
    final slot = slots[_rng.nextInt(slots.length)];
    final answer = e.formOf(slot);
    final full = e.exampleEnOf(slot);
    final re = RegExp(RegExp.escape(answer), caseSensitive: false);
    final sentence = full.contains(re)
        ? full.replaceFirst(re, '_____')
        : '_____ ${full.split(' ').skip(1).join(' ')}';
    return _SubjQuestion(
      entry: e,
      slot: slot,
      sentence: sentence,
      exampleKo: e.exampleKoOf(slot),
      answer: answer,
    );
  }

  Future<void> _onOptionTap(String opt) async {
    if (_answered || _pickStep >= 3) return;
    // 이미 고른 보기 재사용 허용 (cut-cut-cut 등)
    setState(() {
      _picked[_pickStep] = opt;
      _pickStep++;
    });
  }

  void _undoLastPick() {
    if (_answered || _pickStep <= 0) return;
    setState(() {
      _pickStep--;
      _picked[_pickStep] = null;
    });
  }

  Future<void> _confirmMc() async {
    if (_answered || _pickStep < 3) return;
    final q = _mc[_index];
    final ok = List.generate(
      3,
      (i) => _picked[i] == q.correctOrdered[i],
    ).every((e) => e);
    setState(() {
      _answered = true;
      _lastOk = ok;
      if (ok) _correctCount++;
    });
    await _feedback(ok);
    if (!ok) {
      await ref
          .read(wordWrongRepositoryProvider)
          .addWrong(
            themeId: widget.themeId,
            en: q.entry.tripleEn,
            ko: q.entry.tripleKo,
          );
      ref.read(wordWrongRefreshProvider.notifier).refresh();
    }
  }

  String get _singleTypedAnswer {
    final fromField = _inputCtrl.text.trim();
    if (fromField.isNotEmpty) return fromField;
    return _inkAnswer.trim();
  }

  List<String> get _singleCandidates {
    final out = <String>[..._inkCandidates];
    final typed = _singleTypedAnswer;
    if (typed.isNotEmpty &&
        !out.any((s) => s.toLowerCase() == typed.toLowerCase())) {
      out.add(typed);
    }
    return out;
  }

  List<List<String>> _tripleCandidatesForScoring() {
    return List.generate(3, (i) {
      final stored = List<String>.from(_tripleCandidates[i]);
      final typed = _tripleCtrlAt(i).text.trim();
      if (typed.isNotEmpty &&
          !stored.any((s) => s.toLowerCase() == typed.toLowerCase())) {
        stored.add(typed);
      }
      return stored;
    });
  }

  String _acceptedLabel(String canonical, VerbFormSlot slot) {
    final forms = VerbConjugationScoring.acceptedForms(canonical, slot: slot);
    if (forms.isEmpty) return canonical;
    final ordered = <String>[VerbConjugationScoring.normalize(canonical)];
    for (final f in forms) {
      if (!ordered.contains(f)) ordered.add(f);
    }
    return ordered.join(' / ');
  }

  Future<void> _confirmSubj() async {
    if (_answered) return;
    final q = _subj[_index];
    // 필기 모드: 미인식 시 한 번 인식 시도
    if (_inputMode == _SubjInputMode.ink &&
        _singleCandidates.isEmpty &&
        (_inkKey.currentState?.hasInk ?? false)) {
      await _inkKey.currentState?.recognizeNow();
      if (!mounted) return;
    }
    final candidates = _singleCandidates;
    if (candidates.isEmpty) return;
    final ok = VerbConjugationScoring.matchesAny(
      candidates,
      q.answer,
      slot: q.slot,
    );
    FocusScope.of(context).unfocus();
    setState(() {
      _answered = true;
      _lastOk = ok;
      if (ok) _correctCount++;
    });
    await _feedback(ok);
    if (!ok) {
      await ref
          .read(wordWrongRepositoryProvider)
          .addWrong(
            themeId: widget.themeId,
            en: q.entry.tripleEn,
            ko: q.entry.tripleKo,
          );
      ref.read(wordWrongRefreshProvider.notifier).refresh();
    }
  }

  Future<void> _confirmTripleSubj() async {
    if (_answered) return;
    final q = _tripleSubj[_index];
    final candidatesBySlot = _tripleCandidatesForScoring();
    if (candidatesBySlot.any((c) => c.isEmpty)) return;
    final slotOk = VerbConjugationScoring.scoreTriple(
      candidatesBySlot,
      q.answers,
    );
    final ok = slotOk.every((e) => e);
    FocusScope.of(context).unfocus();
    setState(() {
      _answered = true;
      _lastOk = ok;
      _tripleSlotOk = List<bool?>.from(slotOk);
      if (ok) _correctCount++;
    });
    await _feedback(ok);
    if (!ok) {
      await ref
          .read(wordWrongRepositoryProvider)
          .addWrong(
            themeId: widget.themeId,
            en: q.entry.tripleEn,
            ko: q.entry.tripleKo,
          );
      ref.read(wordWrongRefreshProvider.notifier).refresh();
    }
  }

  Future<void> _feedback(bool ok) async {
    if (ok) {
      await ref.read(hapticServiceProvider).correct();
      if (ref.read(soundEffectsEnabledProvider)) {
        unawaited(ref.read(quizSoundServiceProvider).playCorrect());
      }
    } else {
      await ref.read(hapticServiceProvider).wrong();
      if (ref.read(soundEffectsEnabledProvider)) {
        unawaited(ref.read(quizSoundServiceProvider).playWrong());
      }
    }
  }

  int get _total {
    if (widget.testFormat == WordTestFormat.multipleChoice) return _mc.length;
    if (_useTripleSubj) return _tripleSubj.length;
    return _subj.length;
  }

  void _next() {
    final total = _total;
    if (_index + 1 >= total) {
      final grade = _gradeFromAccuracy(_correctCount, total);
      unawaited(_refundStarIfHighGrade(grade));
      setState(() => _finished = true);
      return;
    }
    setState(() {
      _index++;
      _resetAnswerState();
    });
  }

  void _handleBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.wordTraining);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    ref.watch(gamificationRepositoryProvider);

    if (_blockedNoStars) {
      return WordLibraryBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => _handleBack(context),
            ),
            actions: const [WalletStarAppBarAction(focus: StarKind.blue)],
          ),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.star_rounded,
                    size: 64,
                    color: WordLibraryPalette.moon,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    '별이 모두 소진되었어요',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '3단 테스트는 시작 시 하늘 별 ${StarEconomy.wordTestAttemptCost}개가 필요합니다.\n'
                    '(정답률 90% 이상이면 환급 · 만능 1→하늘 ${StarEconomy.redToBlueRate})',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white70,
                      height: 1.4,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 24),
                  StarBurstButton(
                    onPressed: () => _exchangeThenEnter(),
                    child: const Text('만능별교환'),
                  ),
                  const SizedBox(height: 12),
                  StarBurstButton(
                    onPressed: () => context.push(AppRoutes.shop),
                    child: const Text('매점으로 이동'),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => _handleBack(context),
                    child: Text(l10n.back),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (_loadFailed) {
      return WordLibraryBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(backgroundColor: Colors.transparent),
          body: Center(
            child: Text(
              l10n.levelNotFound,
              style: const TextStyle(color: Colors.white70),
            ),
          ),
        ),
      );
    }
    if (_theme == null) {
      return const WordLibraryBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }
    if (_finished) {
      final total = _total;
      final grade = _gradeFromAccuracy(_correctCount, total);
      final isHigh = grade == MathGrade.s || grade == MathGrade.a;
      final starMsg = !_starCharged
          ? null
          : (isHigh
                ? '등급이 A또는 S임으로 하늘 별이 소진되지 않습니다!'
                : '등급이 B이하임으로 하늘 별이 1개 소모됩니다...');
      return WordLibraryBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            title: Text(_theme!.nameKo),
            actions: const [WalletStarAppBarAction(focus: StarKind.blue)],
          ),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (starMsg != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: (isHigh ? Colors.green : Colors.orange)
                            .withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: (isHigh ? Colors.green : Colors.orange)
                              .withValues(alpha: 0.5),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.star,
                            color: isHigh
                                ? Colors.amber
                                : Colors.orange.shade200,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              starMsg,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  Text(
                    '결과: $_correctCount / $total',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '등급 ${grade.label}',
                    style: TextStyle(
                      color: isHigh ? const Color(0xFF81C784) : Colors.white70,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  StarBurstButton(
                    onPressed: () => _handleBack(context),
                    child: Text(l10n.back),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final total = _total;
    // 키보드(버튼식 입력) 시 상단 오버플로우 방지: inset 반영 + 스크롤
    return WordLibraryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: Text(
            '${_theme!.nameKo}  ${_index + 1}/$total',
            style: const TextStyle(fontSize: 16),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => _handleBack(context),
          ),
          actions: const [WalletStarAppBarAction(focus: StarKind.blue)],
        ),
        body: widget.testFormat == WordTestFormat.multipleChoice
            ? _buildMcBody()
            : (_useTripleSubj ? _buildTripleSubjBody() : _buildSubjBody()),
      ),
    );
  }

  /// 필기 / 키보드 전환 (+ 음성 검토 안내)
  Widget _buildInputModeBar(BuildContext context) {
    final inkOk = digitalInkSupported;
    Widget modeChip({
      required String label,
      required IconData icon,
      required bool selected,
      required VoidCallback? onTap,
    }) {
      return FilterChip(
        selected: selected,
        showCheckmark: false,
        avatar: Icon(
          icon,
          size: 16,
          color: selected ? Colors.black87 : Colors.white70,
        ),
        label: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.black87 : Colors.white70,
          ),
        ),
        selectedColor: WordLibraryPalette.moon,
        backgroundColor: Colors.white.withValues(alpha: 0.08),
        side: BorderSide(
          color: selected ? const Color(0xFF4DD0E1) : Colors.white24,
        ),
        onSelected: onTap == null ? null : (_) => onTap(),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (inkOk)
          modeChip(
            label: '필기',
            icon: Icons.draw_rounded,
            selected: _inputMode == _SubjInputMode.ink,
            onTap: _answered ? null : () => _setInputMode(_SubjInputMode.ink),
          ),
        modeChip(
          label: '키보드',
          icon: Icons.keyboard_rounded,
          selected: _inputMode == _SubjInputMode.keyboard || !inkOk,
          onTap: _answered
              ? null
              : () => _setInputMode(_SubjInputMode.keyboard),
        ),
        ActionChip(
          avatar: const Icon(
            Icons.mic_none_rounded,
            size: 16,
            color: Colors.white54,
          ),
          label: const Text(
            '음성(검토)',
            style: TextStyle(fontSize: 12, color: Colors.white54),
          ),
          backgroundColor: Colors.white.withValues(alpha: 0.05),
          side: const BorderSide(color: Colors.white24),
          onPressed: _showVoiceFeasibility,
        ),
      ],
    );
  }

  Widget _buildMcBody() {
    final q = _mc[_index];
    final labels = ['원형', '과거', '과거분사'];
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;

    return LayoutBuilder(
      builder: (context, constraints) {
        // 글씨 크기에 맞춘 컴팩트 보기 칸 (가로모드 세로 낭비 최소화)
        final promptPad = isLandscape ? 4.0 : 8.0;
        final promptFont = isLandscape ? 11.5 : 13.5;
        final optFont = isLandscape ? 12.0 : 13.5;
        final gridGap = isLandscape ? 4.0 : 6.0;
        const cols = 4;
        final usableW = constraints.maxWidth - 24; // horizontal padding
        final cellW = (usableW - gridGap * (cols - 1)) / cols;
        // 한 줄 영어 단어 기준 높이: 폰트 + 패딩 (2줄 여유는 약간만)
        final cellH = isLandscape
            ? (optFont * 1.2 + 14).clamp(32.0, 42.0)
            : (optFont * 1.35 + 18).clamp(40.0, 52.0);
        final aspect = (cellW / cellH).clamp(2.2, 6.0);

        return Padding(
          padding: EdgeInsets.fromLTRB(
            12,
            isLandscape ? 6 : 12,
            12,
            isLandscape ? 6 : 12,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '뜻에 맞는 영어 형태를 순서대로 고르세요 (원형 → 과거 → 과거분사)\n'
                '※ cutted 같은 혼동 형태가 섞여 있습니다. 3개를 모두 고른 뒤 확인하세요.',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: isLandscape ? 11 : 12.5,
                  height: 1.3,
                ),
              ),
              SizedBox(height: isLandscape ? 6 : 10),
              Row(
                children: List.generate(3, (i) {
                  return Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      padding: EdgeInsets.symmetric(
                        vertical: promptPad,
                        horizontal: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: _pickStep == i && !_answered
                              ? Colors.amber
                              : Colors.white24,
                          width: _pickStep == i && !_answered ? 1.6 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            labels[i],
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: isLandscape ? 9 : 10,
                            ),
                          ),
                          SizedBox(height: isLandscape ? 1 : 2),
                          Text(
                            q.promptTriple[i],
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: promptFont,
                              height: 1.15,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: isLandscape ? 1 : 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: isLandscape ? 2 : 3),
                          Text(
                            _picked[i] ?? '—',
                            style: TextStyle(
                              color: _picked[i] == null
                                  ? Colors.white38
                                  : Colors.lightGreenAccent,
                              fontSize: isLandscape ? 11 : 12,
                              fontWeight: FontWeight.w700,
                              height: 1.1,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
              SizedBox(height: isLandscape ? 6 : 10),
              // 보기 그리드: 고정 비율로 세로 과대 확장 방지 (Expanded 제거)
              GridView.count(
                crossAxisCount: cols,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: gridGap,
                crossAxisSpacing: gridGap,
                childAspectRatio: aspect,
                children: [
                  for (final opt in q.options)
                    Material(
                      color: _optionBg(opt),
                      borderRadius: BorderRadius.circular(8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: _answered || _pickStep >= 3
                            ? null
                            : () => _onOptionTap(opt),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 2,
                            ),
                            child: Text(
                              opt,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: optFont,
                                fontWeight: FontWeight.w600,
                                height: 1.1,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const Spacer(),
              if (!_answered && _pickStep > 0)
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.primary,
                      side: BorderSide(
                        color: Theme.of(context).colorScheme.primary.withValues(
                          alpha: 0.72,
                        ),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      minimumSize: const Size(92, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      visualDensity: VisualDensity.standard,
                      tapTargetSize: MaterialTapTargetSize.padded,
                    ),
                    onPressed: _undoLastPick,
                    child: const Text('선택 취소'),
                  ),
                ),
              if (_answered) ...[
                Container(
                  padding: EdgeInsets.all(isLandscape ? 8 : 10),
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: (_lastOk ? Colors.green : Colors.red).withValues(
                      alpha: 0.2,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _lastOk
                        ? '정답!'
                        : '오답\n정답: ${q.correctOrdered.join(' · ')}\n'
                              '${q.entry.tripleEn}\n${q.entry.tripleKo}',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isLandscape ? 12 : 13,
                    ),
                  ),
                ),
                StarBurstButton(onPressed: _next, child: const Text('다음')),
              ] else
                StarBurstButton(
                  onPressed: _pickStep >= 3 ? _confirmMc : null,
                  child: Text(_pickStep >= 3 ? '확인' : '3개 선택 ($_pickStep/3)'),
                ),
            ],
          ),
        );
      },
    );
  }

  Color _optionBg(String opt) {
    if (!_answered) {
      final used = _picked.where((p) => p == opt).length;
      if (used > 0) {
        return const Color(0xFF7C3AED).withValues(alpha: 0.45);
      }
      return Colors.white.withValues(alpha: 0.1);
    }
    final q = _mc[_index];
    if (q.correctOrdered.contains(opt)) {
      return Colors.green.withValues(alpha: 0.35);
    }
    return Colors.white.withValues(alpha: 0.08);
  }

  Widget _buildFormStatusRow({
    required List<String> labels,
    required List<String> values,
    int highlightIndex = -1,
    List<bool?>? slotOk,
    ValueChanged<int>? onTap,
  }) {
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    return Row(
      children: List.generate(labels.length, (i) {
        final raw = values[i].trim();
        final filled = raw.isNotEmpty && raw != '—' && raw != '_____';
        final selected = highlightIndex == i && !_answered;
        Color border;
        Color fill;
        final marked =
            _answered &&
            slotOk != null &&
            i < slotOk.length &&
            slotOk[i] != null;
        if (marked) {
          final ok = slotOk[i]!;
          border = ok ? const Color(0xFF81C784) : const Color(0xFFE57373);
          fill = (ok ? Colors.green : Colors.red).withValues(alpha: 0.22);
        } else if (selected) {
          border = const Color(0xFF80CBC4);
          fill = const Color(0xFF26A69A).withValues(alpha: 0.35);
        } else if (filled) {
          border = Colors.lightGreenAccent.withValues(alpha: 0.5);
          fill = Colors.white.withValues(alpha: 0.08);
        } else {
          border = Colors.white24;
          fill = Colors.white.withValues(alpha: 0.08);
        }
        final child = Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: border, width: selected ? 1.6 : 1),
          ),
          child: Column(
            children: [
              Text(
                labels[i],
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: isLandscape ? 9 : 10,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                filled ? raw : '—',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: filled ? Colors.lightGreenAccent : Colors.white38,
                  fontWeight: FontWeight.w700,
                  fontSize: isLandscape ? 12 : 13,
                ),
              ),
            ],
          ),
        );
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(left: i == 0 ? 0 : 6),
            child: onTap == null
                ? child
                : Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: _answered ? null : () => onTap(i),
                      child: child,
                    ),
                  ),
          ),
        );
      }),
    );
  }

  Widget _buildSubjSplit({
    required Widget left,
    required bool useInk,
    required Widget bottom,
    Widget? rightKeyboard,
    String? recognizedLabel,
  }) {
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final viewInset = MediaQuery.viewInsetsOf(context).bottom;

    final inkPane = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (recognizedLabel != null && recognizedLabel.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              '인식: $recognizedLabel',
              style: const TextStyle(
                color: WordLibraryPalette.moon,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
        Expanded(
          child: VerbAnswerInkFields(
            padKeys: _inkKeys,
            activeSlot: _useTripleSubj ? _activeTripleField : 0,
            onCandidates: (field, list) {
              if (!mounted || _answered || list.isEmpty) return;
              setState(() => _applyInk(field, list));
            },
            onEdited: _markInkEdited,
            onStateChanged: () {
              if (mounted) setState(() {});
            },
          ),
        ),
      ],
    );

    final Widget right;
    if (useInk && !_answered) {
      right = inkPane;
    } else if (rightKeyboard != null) {
      right = rightKeyboard;
    } else {
      right = const SizedBox.shrink();
    }

    final leftScroll = SingleChildScrollView(
      padding: EdgeInsets.only(bottom: viewInset > 0 ? 8 : 0),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      child: left,
    );

    final content = (useInk && !_answered) || rightKeyboard != null
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 5, child: leftScroll),
              const SizedBox(width: 10),
              Expanded(flex: 6, child: right),
            ],
          )
        : leftScroll;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          isLandscape ? 12 : 16,
          isLandscape ? 8 : 12,
          isLandscape ? 12 : 16,
          isLandscape ? 8 : 12,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: content),
            bottom,
          ],
        ),
      ),
    );
  }

  Widget _buildSubjBody() {
    final q = _subj[_index];
    final answer = q.answer;
    final hint =
        '${answer[0].toUpperCase()}${'_' * (answer.length - 1)}  (${answer.length}글자)';
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final useInk = _inputMode == _SubjInputMode.ink && digitalInkSupported;
    final labels = [for (final s in VerbFormSlot.values) s.labelKo];
    final values = [
      for (final s in VerbFormSlot.values)
        s == q.slot
            ? (_answered
                  ? (_singleTypedAnswer.isEmpty ? '—' : _singleTypedAnswer)
                  : '_____')
            : q.entry.formOf(s),
    ];

    final left = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${q.slot.labelKo}만 쓰세요. 나머지 두 형태는 이미 적혀 있습니다.',
          style: TextStyle(
            color: Colors.white70,
            fontSize: isLandscape ? 12 : 13,
          ),
        ),
        SizedBox(height: isLandscape ? 6 : 10),
        _buildFormStatusRow(
          labels: labels,
          values: values,
          highlightIndex: q.slot.index,
          slotOk: _answered
              ? [
                  for (final s in VerbFormSlot.values)
                    s == q.slot ? _lastOk : null,
                ]
              : null,
        ),
        SizedBox(height: isLandscape ? 8 : 10),
        Text(
          q.sentence,
          style: TextStyle(
            color: Colors.white,
            fontSize: isLandscape ? 15 : 17,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          q.exampleKo,
          style: const TextStyle(color: Colors.white54, fontSize: 13),
        ),
        const SizedBox(height: 4),
        Text(
          '힌트: $hint',
          style: TextStyle(color: Colors.amber.shade200, fontSize: 13),
        ),
        if (!_answered) ...[
          SizedBox(height: isLandscape ? 8 : 10),
          _buildInputModeBar(context),
        ],
      ],
    );

    final keyboardField = TextField(
      controller: _inputCtrl,
      focusNode: _inputFocus,
      enabled: !_answered,
      style: const TextStyle(color: Colors.white),
      textInputAction: TextInputAction.done,
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.08),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 12,
          vertical: isLandscape ? 10 : 12,
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        hintText: '영어 스펠링 (키보드)',
        hintStyle: const TextStyle(color: Colors.white38),
      ),
      onChanged: (_) => setState(() {}),
      onSubmitted: (_) => _confirmSubj(),
    );

    final bottom = _answered
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: (_lastOk ? Colors.green : Colors.red).withValues(
                    alpha: 0.2,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _lastOk
                      ? '정답!'
                      : '오답 · 정답: ${_acceptedLabel(q.answer, q.slot)}\n'
                            '${q.entry.tripleEn}\n${q.entry.tripleKo}',
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                ),
              ),
              StarBurstButton(onPressed: _next, child: const Text('다음')),
            ],
          )
        : useInk
        ? AnswerInkControlBar(
            recognizing: _inkKey.currentState?.recognizing ?? false,
            hasInk: _inkKey.currentState?.hasInk ?? false,
            enabled: true,
            onRecognize: () async {
              await _inkKey.currentState?.recognizeNow();
              if (mounted) setState(() {});
            },
            onClear: () {
              _inkKey.currentState?.clear();
              setState(() {
                _inkAnswer = '';
                _inkCandidates = [];
                _inputCtrl.clear();
              });
            },
            trailing: AnswerConfirmButton(
              enabled:
                  !(_inkKey.currentState?.recognizing ?? false) &&
                  (_singleCandidates.isNotEmpty ||
                      (_inkKey.currentState?.hasInk ?? false)),
              onPressed: _confirmSubj,
              label: '확인',
              compact: true,
            ),
          )
        : StarBurstButton(
            onPressed: _singleCandidates.isEmpty ? null : _confirmSubj,
            child: const Text('확인'),
          );

    return _buildSubjSplit(
      left: left,
      useInk: useInk,
      bottom: bottom,
      rightKeyboard: (!useInk && !_answered) ? keyboardField : null,
      recognizedLabel: useInk ? _singleTypedAnswer : null,
    );
  }

  Widget _buildTripleSubjBody() {
    final q = _tripleSubj[_index];
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final useInk = _inputMode == _SubjInputMode.ink && digitalInkSupported;
    final labels = ['원형', '과거', '과거분사'];
    final ctrls = [_baseCtrl, _pastCtrl, _ppCtrl];
    final foci = [_baseFocus, _pastFocus, _ppFocus];
    final values = [for (final c in ctrls) c.text];
    final allFilled = ctrls.every((c) => c.text.trim().isNotEmpty);

    Widget keyboardFields() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            Text(
              labels[i],
              style: const TextStyle(color: Colors.white54, fontSize: 11),
            ),
            const SizedBox(height: 4),
            TextField(
              controller: ctrls[i],
              focusNode: foci[i],
              enabled: !_answered,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              textInputAction: i < 2
                  ? TextInputAction.next
                  : TextInputAction.done,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.08),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                isDense: true,
              ),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) {
                if (i < 2) {
                  foci[i + 1].requestFocus();
                } else {
                  _confirmTripleSubj();
                }
              },
            ),
          ],
        ],
      );
    }

    final left = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          '뜻에 맞는 원형 · 과거 · 과거분사를 칸마다 순서대로 쓰세요',
          style: TextStyle(color: Colors.white70, fontSize: 13),
        ),
        SizedBox(height: isLandscape ? 8 : 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.amber.withValues(alpha: 0.4)),
          ),
          child: Text(
            q.promptKo,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: isLandscape ? 15 : 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        SizedBox(height: isLandscape ? 10 : 12),
        if (useInk && !_answered)
          Text(
            '지금 칸: ${labels[_activeTripleField]} · 다 쓴 뒤 인식, 다음 칸을 눌러요.',
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
        if (useInk && !_answered) const SizedBox(height: 6),
        _buildFormStatusRow(
          labels: labels,
          values: [for (final v in values) v.trim().isEmpty ? '—' : v.trim()],
          highlightIndex: _activeTripleField,
          slotOk: _tripleSlotOk,
          onTap: useInk && !_answered
              ? (i) => setState(() => _activeTripleField = i)
              : null,
        ),
        if (!_answered) ...[
          SizedBox(height: isLandscape ? 8 : 10),
          _buildInputModeBar(context),
        ],
      ],
    );

    final bottom = _answered
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: (_lastOk ? Colors.green : Colors.red).withValues(
                    alpha: 0.2,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _lastOk
                      ? '정답!'
                      : '오답\n정답: ${[_acceptedLabel(q.answers[0], VerbFormSlot.base), _acceptedLabel(q.answers[1], VerbFormSlot.past), _acceptedLabel(q.answers[2], VerbFormSlot.pastParticiple)].join(' · ')}\n${q.entry.tripleKo}',
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                ),
              ),
              StarBurstButton(onPressed: _next, child: const Text('다음')),
            ],
          )
        : useInk
        ? AnswerInkControlBar(
            recognizing: _inkKey.currentState?.recognizing ?? false,
            hasInk: _inkKey.currentState?.hasInk ?? false,
            enabled: true,
            onRecognize: () async {
              await _inkKey.currentState?.recognizeNow();
              if (mounted) setState(() {});
            },
            onClear: () {
              _inkKey.currentState?.clear();
              setState(() {
                _tripleCtrlAt(_activeTripleField).clear();
                _tripleCandidates[_activeTripleField] = [];
              });
            },
            trailing: AnswerConfirmButton(
              enabled: allFilled,
              onPressed: _confirmTripleSubj,
              label: '확인',
              compact: true,
            ),
          )
        : StarBurstButton(
            onPressed: allFilled ? _confirmTripleSubj : null,
            child: Text(allFilled ? '확인' : '세 칸을 모두 입력'),
          );

    final recognized = useInk && !_answered
        ? ctrls[_activeTripleField].text.trim()
        : null;

    return _buildSubjSplit(
      left: left,
      useInk: useInk,
      bottom: bottom,
      rightKeyboard: (!useInk && !_answered) ? keyboardFields() : null,
      recognizedLabel: recognized,
    );
  }
}
