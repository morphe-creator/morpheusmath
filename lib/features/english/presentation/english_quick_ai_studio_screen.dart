import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/services/cloud_ai_provider_utils.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/wallet_star_gate.dart';
import 'package:morpheusmath/core/widgets/document_saved_dialog.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/english/domain/english_models.dart';
import 'package:morpheusmath/features/english/domain/quick_english_ai_models.dart';
import 'package:morpheusmath/features/english/domain/quick_english_ai_prompts.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/features/english/services/quick_ai_daily_limit.dart';
import 'package:morpheusmath/features/english/services/quick_ai_photo_reader.dart';
import 'package:morpheusmath/features/english/services/quick_english_ai_docx_builder.dart';
import 'package:morpheusmath/features/english/services/quick_english_ai_pdf_builder.dart';
import 'package:morpheusmath/features/english/services/quick_english_ai_generator.dart';
import 'package:morpheusmath/features/horong_orb/data/horong_orb_wallet.dart';
import 'package:morpheusmath/features/korean/domain/quick_nonfiction_ai_postprocess.dart';
import 'package:morpheusmath/features/korean/services/quick_nonfiction_ai_generator.dart';
import 'package:morpheusmath/features/settings/presentation/gemini_api_key_screen.dart';
import 'package:morpheusmath/features/social/data/cloud_sync_service.dart';

/// 「빠른 AI 분석소」: 지문 붙여넣기 → 유형·난이도 선택 → 딸깍 한 번에
/// 지문 분석 + 문제세트/학원형 워크북 + 프리미엄 Word.
///
/// 기존 AI 지문 분석실(문제데이터 생산소·문제 생산소)과 별개로 동작한다.
///
/// [subject]가 비문학이면 같은 화면·같은 Word/PDF 빌더로 「빠른 비문학 분석」이 된다
/// (문단 단위 분석 · 노랑 별 [QuickNonfictionAiConfig.yellowCost]개).
class EnglishQuickAiStudioScreen extends ConsumerStatefulWidget {
  const EnglishQuickAiStudioScreen({super.key, this.subject = QuickAiSubject.english});

  final QuickAiSubject subject;

  @override
  ConsumerState<EnglishQuickAiStudioScreen> createState() =>
      _EnglishQuickAiStudioScreenState();
}

enum _PreviewTab { analysis, problems, answers }

class _EnglishQuickAiStudioScreenState
    extends ConsumerState<EnglishQuickAiStudioScreen> {
  static const _accent = Color(0xFFFFD54F);

  final _titleCtrl = TextEditingController();
  final _passageCtrl = TextEditingController();

  QuickAiOutputType _type = QuickAiOutputType.problemSet;
  QuickAiLevel _level = QuickAiLevel.mid;
  CloudAIProvider _provider = CloudAIProvider.openai;

  bool _running = false;
  List<QuickAiPartSpec> _specs = const [];
  final Map<String, QuickAiStageStatus> _partStatus = {};
  QuickAiStageStatus _review = QuickAiStageStatus.pending;
  QuickAiStageStatus _word = QuickAiStageStatus.pending;
  QuickAiStageStatus? _photoStage;
  final Stopwatch _watch = Stopwatch();
  Timer? _ticker;

  QuickAiResult? _result;
  String? _error;
  _PreviewTab _tab = _PreviewTab.analysis;

  @override
  void initState() {
    super.initState();
    _passageCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _titleCtrl.dispose();
    _passageCtrl.dispose();
    super.dispose();
  }

  bool get _isKo => widget.subject == QuickAiSubject.nonfiction;
  QuickAiLabels get _lb => QuickAiLabels.of(widget.subject);

  /// 노랑 별 비용 — 영어 20 · 비문학 30 (StarEconomy 에서 따로 조절).
  int get _cost => _isKo ? QuickNonfictionAiConfig.yellowCost : QuickEnglishAiConfig.yellowCost;

  List<String> get _sentences =>
      EnglishPassage.splitSentences(_passageCtrl.text.trim())
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();

  /// 분석 단위: 영어는 문장, 비문학은 문단.
  List<String> get _units =>
      _isKo ? QuickNonfictionPassage.paragraphs(_passageCtrl.text) : _sentences;

  int get _koSentenceCount => QuickNonfictionPassage.sentences(_passageCtrl.text).length;

  bool get _adminFree => ref.read(horongOrbAdminBypassProvider);

  QuickAiDailyLimit _limit() {
    String? uid;
    try {
      uid = ref.read(cloudSyncServiceProvider).currentUid;
    } catch (_) {}
    return QuickAiDailyLimit(ref.read(sharedPreferencesProvider), uid: uid);
  }

  /// 오늘 실패가 한도에 닿았으면 안내 팝업을 띄우고 true.
  Future<bool> _blockedToday() async {
    if (!_limit().isBlocked) return false;
    await _notice(QuickAiDailyLimit.blockedMessage);
    return true;
  }

  Future<void> _notice(String message, {String? extra}) async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(extra == null ? message : '$message\n\n$extra'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('확인')),
        ],
      ),
    );
  }

  /// 입력 검사. 문제가 있으면 안내 문구, 없으면 null.
  String? _inputProblem(List<String> units) {
    if (_isKo) {
      if (units.length < QuickNonfictionAiConfig.minParagraphs) {
        return '비문학 지문을 ${QuickNonfictionAiConfig.minParagraphs}문단 이상 붙여넣어 주세요.';
      }
      if (units.length > QuickNonfictionAiConfig.maxParagraphs ||
          _koSentenceCount > QuickNonfictionAiConfig.maxSentences) {
        return '지문은 최대 ${QuickNonfictionAiConfig.maxParagraphs}문단·'
            '${QuickNonfictionAiConfig.maxSentences}문장까지 한 번에 만들 수 있어요. '
            '(지금 ${units.length}문단 · $_koSentenceCount문장)';
      }
      return null;
    }
    if (units.length < QuickEnglishAiConfig.minSentences) {
      return '영어 지문을 ${QuickEnglishAiConfig.minSentences}문장 이상 붙여넣어 주세요.';
    }
    if (units.length > QuickEnglishAiConfig.maxSentences) {
      return '지문은 최대 ${QuickEnglishAiConfig.maxSentences}문장까지 한 번에 만들 수 있어요. '
          '(지금 ${units.length}문장)';
    }
    return null;
  }

  /// 카메라 · 갤러리 사진으로 만들기: 사진을 고르면 같은 비용·확인·실패 처리로 한 번에 돈다.
  Future<void> _generateFromPhoto(ImageSource source) async {
    if (_running) return;
    if (await _blockedToday()) return;
    XFile? photo;
    try {
      photo = await QuickAiPhotoReader.pick(source);
    } catch (e) {
      _snack('$e'.replaceFirst('Bad state: ', ''));
      return;
    }
    if (photo == null || !mounted) return;
    await _generate(photo: photo);
  }

  Future<void> _generate({XFile? photo}) async {
    FocusScope.of(context).unfocus();
    if (await _blockedToday() || !mounted) return;
    var units = _units;
    if (photo == null) {
      final problem = _inputProblem(units);
      if (problem != null) {
        _snack(problem);
        return;
      }
    }
    if (!isServerAiAvailable()) {
      _snack('서버 AI를 쓰려면 로그인이 필요합니다. 설정에서 로그인 후 다시 시도해 주세요.');
      return;
    }

    final cost = _cost;
    final label = _isKo
        ? '빠른 비문학 분석 (${_level.labelKo})'
        : '빠른 AI 분석소 (${_type.labelKo} · ${_level.labelKo})';
    final free = _adminFree;
    if (!free) {
      final ok = await WalletStarGate.trySpend(
        context: context,
        ref: ref,
        cost: cost,
        actionLabel: label,
        kind: StarKind.yellow,
        requireConfirm: true,
        category: _isKo ? StarLedgerCategory.koAnalyze : StarLedgerCategory.enAnalyze,
      );
      if (!ok || !mounted) return;
    }

    setState(() {
      _running = true;
      _result = null;
      _error = null;
      _specs = const [];
      _partStatus.clear();
      _review = QuickAiStageStatus.pending;
      _word = QuickAiStageStatus.pending;
      _tab = _PreviewTab.analysis;
      _photoStage = photo == null ? null : QuickAiStageStatus.running;
    });
    _watch
      ..reset()
      ..start();
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });

    try {
      if (photo != null) {
        // 사진 → 지문 옮겨 적기(앱이 이미 쓰는 비전 AI). 못 읽으면 QuickAiUnreadableImageException.
        final read = await QuickAiPhotoReader.read(
          ref,
          photo,
          subject: widget.subject,
          provider: _provider,
        );
        if (!mounted) return;
        _passageCtrl.text = read.passage;
        if (_titleCtrl.text.trim().isEmpty && read.title.isNotEmpty) _titleCtrl.text = read.title;
        units = _units;
        final problem = _inputProblem(units);
        if (problem != null) throw StateError(problem);
        setState(() => _photoStage = QuickAiStageStatus.done);
      }

      final title = _titleCtrl.text.trim().isEmpty
          ? _autoTitle(units.first)
          : _titleCtrl.text.trim();
      final QuickAiResult result;
      List<QuickAiPartSpec> specs;
      Future<QuickAiResult> Function(List<QuickAiPartSpec>) run;
      Future<String> complete(QuickAiPartSpec spec, String prompt) => generateCloudText(
            ref,
            provider: _provider,
            prompt: prompt,
            maxTokens: spec.maxTokens,
            preferJsonObject: true,
          );
      void onPart(QuickAiPartSpec spec, QuickAiStageStatus status) {
        if (mounted) setState(() => _partStatus[spec.key] = status);
      }

      if (_isKo) {
        final g = QuickNonfictionAiGenerator(complete: complete);
        specs = g.plan(level: _level, title: title, paragraphs: units);
        run = (sp) => g.generate(
              level: _level,
              title: title,
              paragraphs: units,
              specs: sp,
              onPart: onPart,
            );
      } else {
        final g = QuickEnglishAiGenerator(complete: complete);
        specs = g.plan(type: _type, level: _level, title: title, sentences: units);
        run = (sp) => g.generate(
              type: _type,
              level: _level,
              title: title,
              sentences: units,
              specs: sp,
              onPart: onPart,
            );
      }
      setState(() {
        _specs = specs;
        _partStatus
          ..clear()
          ..addEntries(specs.map((sp) => MapEntry(sp.key, QuickAiStageStatus.pending)));
      });
      result = await run(specs);
      if (!mounted) return;
      setState(() => _review = QuickAiStageStatus.running);
      await Future<void>.delayed(const Duration(milliseconds: 150));
      if (!mounted) return;
      setState(() {
        _review = QuickAiStageStatus.done;
        _word = QuickAiStageStatus.running;
      });
      // 미리 한 번 조립해 깨지지 않는지 확인한다(저장은 버튼에서).
      QuickEnglishAiDocxBuilder.build(result);
      if (!mounted) return;
      setState(() {
        _word = QuickAiStageStatus.done;
        _result = result;
      });
    } catch (e) {
      // 실패한 실행은 별을 돌려주고, 하루 실패 횟수(영어·비문학 합산)에 센다.
      if (!free) {
        await WalletStarGate.refundStars(
          ref,
          StarKind.yellow,
          cost,
          labelKo: '$label 실패 환급',
        );
      }
      await _limit().recordFailure();
      final refundNote = free ? null : '사용한 노랑 별 $cost개는 돌려드렸어요.';
      if (!mounted) return;
      setState(() {
        if (_photoStage == QuickAiStageStatus.running) _photoStage = QuickAiStageStatus.failed;
        if (_review == QuickAiStageStatus.running) _review = QuickAiStageStatus.failed;
        if (_word == QuickAiStageStatus.running) _word = QuickAiStageStatus.failed;
        _error = e is QuickAiUnreadableImageException
            ? QuickAiPhotoReader.unreadableMessage
            : '${e is QuickAiGenerationException ? e : '생성 중 오류: $e'}'
                '${refundNote == null ? '' : '\n$refundNote'}';
      });
      if (e is QuickAiUnreadableImageException) {
        await _notice(QuickAiPhotoReader.unreadableMessage, extra: refundNote);
      } else if (_limit().isBlocked) {
        await _notice(QuickAiDailyLimit.blockedMessage);
      }
    } finally {
      _watch.stop();
      _ticker?.cancel();
      if (mounted) setState(() => _running = false);
    }
  }

  static String _autoTitle(String first) {
    if (RegExp(r'[가-힣]').hasMatch(first)) {
      final t = first.trim();
      return t.length > 18 ? '${t.substring(0, 18)} ...' : t;
    }
    final words = first.split(RegExp(r'\s+'));
    final head = words.take(6).join(' ');
    return words.length > 6 ? '$head ...' : head;
  }

  List<String> _savedBullets(QuickAiResult r, {required bool pdf}) => [
        if (pdf) '태블릿 필기용 PDF · 한글 글꼴을 파일에 담았어요',
        if (r.type == QuickAiOutputType.problemSet) ...[
          r.subject == QuickAiSubject.nonfiction
              ? '문단별 핵심 문장·요약 + 어휘 풀이'
              : '단어장 · 전 문장 끊어 읽기 직독직해',
          '좌우 2단 문제지 ${r.allQuestions.length}문항 + 빠른 정답표·해설',
          if (r.hasAdvanced) '보라 테마 심화 파트(변형 지문·킬러 서술형)',
        ] else ...[
          'STEP 1~7 학원형 워크북 (반·번호·이름·날짜)',
          '필기 칸·밑줄 + 마지막 빠른 정답지',
        ],
      ];

  Future<void> _saveWord() => _saveFile(pdf: false);

  Future<void> _savePdf() => _saveFile(pdf: true);

  Future<void> _saveFile({required bool pdf}) async {
    final r = _result;
    if (r == null) return;
    try {
      final file = pdf
          ? await QuickAiPdfBuilder.save(r)
          : await QuickEnglishAiDocxBuilder.save(r);
      if (!mounted) return;
      await showDocumentSavedDialog(
        context: context,
        filePath: file.path,
        shareText: '${r.title} · ${r.type.labelKo} (${r.level.badgeKo})',
        shareSubject: '${r.title} · ${r.labels.studioName}',
        accentColor: _accent,
        bullets: _savedBullets(r, pdf: pdf),
      );
    } catch (e) {
      _snack('${pdf ? 'PDF' : 'Word'} 만들기에 실패했습니다: $e');
    }
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  // ───────────── UI ─────────────

  @override
  Widget build(BuildContext context) {
    final free = ref.watch(horongOrbAdminBypassProvider);
    final count = _units.length;
    final maxCount = _isKo ? QuickNonfictionAiConfig.maxParagraphs : QuickEnglishAiConfig.maxSentences;
    final unitWord = _isKo ? '문단' : '문장';
    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(_isKo ? '빠른 비문학 분석' : '빠른 AI 분석소'),
          actions: const [WalletStarAppBarAction(focus: StarKind.yellow)],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: responsivePadding(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                _intro(free),
                const SizedBox(height: 14),
                _field(_titleCtrl, '지문 제목 (선택)', maxLines: 1),
                const SizedBox(height: 10),
                _field(
                  _passageCtrl,
                  _isKo
                      ? '비문학 지문을 붙여넣으세요 (줄바꿈으로 문단 구분, 2~${QuickNonfictionAiConfig.maxParagraphs}문단)'
                      : '영어 지문을 붙여넣으세요 (2~${QuickEnglishAiConfig.maxSentences}문장)',
                  maxLines: 9,
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 4, right: 4),
                  child: Text(
                    '$count$unitWord 인식'
                    '${count > maxCount ? ' · 최대 $maxCount$unitWord' : ''}',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: count > maxCount
                          ? Colors.redAccent
                          : Colors.white60,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                if (!_isKo) ...[
                  _label('생성 유형'),
                  _segmented<QuickAiOutputType>(
                    values: QuickAiOutputType.values,
                    selected: _type,
                    label: (t) => t.labelKo,
                    onChanged: (t) => setState(() => _type = t),
                  ),
                  const SizedBox(height: 12),
                ],
                _label('난이도'),
                _segmented<QuickAiLevel>(
                  values: QuickAiLevel.values,
                  selected: _level,
                  label: (l) => '${l.labelKo} · ${_isKo ? _lb.style(l) : l.styleKo(_type)}',
                  onChanged: (l) => setState(() => _level = l),
                ),
                const SizedBox(height: 8),
                _levelDetail(),
                const SizedBox(height: 12),
                _label('분석 방식'),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final p in const [CloudAIProvider.openai, CloudAIProvider.grok])
                      ChoiceChip(
                        key: ValueKey('quick-ai-mode-${p.name}'),
                        label: Text(
                          p == CloudAIProvider.openai ? '정밀 분석' : '빠른 분석',
                        ),
                        selected: _provider == p,
                        onSelected: _running ? null : (_) => setState(() => _provider = p),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _running ? null : () => _generate(),
                  style: FilledButton.styleFrom(
                    backgroundColor: _accent,
                    foregroundColor: Colors.black87,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  icon: const Icon(Icons.bolt),
                  label: Text(
                    _running
                        ? '만드는 중... ${_watch.elapsed.inSeconds}초'
                        : free
                            ? '딸깍! 한 번에 만들기 (관리자 무료)'
                            : '딸깍! 한 번에 만들기 (노랑 별 $_cost개)',
                  ),
                ),
                const SizedBox(height: 10),
                _photoButtons(free),
                if (_specs.isNotEmpty || _photoStage != null) ...[
                  const SizedBox(height: 16),
                  _progressPanel(),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  _errorCard(_error!),
                ],
                if (_result != null) ...[
                  const SizedBox(height: 16),
                  _resultPanel(_result!),
                ],
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _introText(bool free) {
    final what = _isKo
        ? '지문을 붙여넣거나 사진으로 찍고 난이도만 고르면 문단별 분석 + 문제세트 + '
        : '지문을 붙여넣거나 사진으로 찍고 유형·난이도만 고르면 지문 분석 + 문제세트(또는 학원형 워크북) + ';
    return '${what}Word · PDF 파일까지 한 번에 만들어요. 여러 파트를 동시에 요청해 보통 30~60초 걸려요.\n'
        '1회 ${free ? '관리자 무료' : '노랑 별 $_cost개'} · 실패하면 별은 돌려드려요. '
        '하루 실패 ${QuickAiDailyLimit.maxFailuresPerDay}번이면 그날은 쉬어요(영어·비문학 합산). '
        '기존 AI 지문 분석실과는 별개로 저장되지 않는 1회성 생성이에요.';
  }

  Widget _intro(bool free) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _accent.withValues(alpha: 0.5)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.bolt, color: _accent, size: 30),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _introText(free),
                style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.45),
              ),
            ),
          ],
        ),
      );

  Widget _field(TextEditingController c, String hint, {required int maxLines}) => TextField(
        controller: c,
        enabled: !_running,
        maxLines: maxLines,
        minLines: maxLines > 1 ? 5 : 1,
        style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.4),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white38),
          filled: true,
          fillColor: Colors.black.withValues(alpha: 0.3),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.white24),
          ),
        ),
      );

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(t, style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700)),
      );

  Widget _segmented<T>({
    required List<T> values,
    required T selected,
    required String Function(T) label,
    required ValueChanged<T> onChanged,
  }) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final v in values)
          ChoiceChip(
            label: Text(label(v)),
            selected: v == selected,
            selectedColor: _accent.withValues(alpha: 0.85),
            labelStyle: TextStyle(
              color: v == selected ? Colors.black87 : Colors.white,
              fontWeight: FontWeight.w700,
            ),
            backgroundColor: Colors.white.withValues(alpha: 0.08),
            onSelected: _running ? null : (_) => onChanged(v),
          ),
      ],
    );
  }

  /// 사진으로 만들기: 카메라 / 갤러리. 비용 · 확인 · 실패 처리는 붙여넣기와 같다.
  Widget _photoButtons(bool free) {
    final cost = free ? '관리자 무료' : '노랑 별 $_cost개';
    Widget btn(String label, IconData icon, ImageSource src, Key key) => Expanded(
          child: OutlinedButton.icon(
            key: key,
            onPressed: _running ? null : () => _generateFromPhoto(src),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: BorderSide(color: _accent.withValues(alpha: 0.7)),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            icon: Icon(icon, size: 20),
            label: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            btn('사진 찍어서 만들기', Icons.photo_camera_outlined, ImageSource.camera,
                const ValueKey('quick-ai-photo-camera')),
            const SizedBox(width: 8),
            btn('앨범에서 골라 만들기', Icons.photo_library_outlined, ImageSource.gallery,
                const ValueKey('quick-ai-photo-gallery')),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            '사진 속 글자를 AI가 읽어 그대로 분석해요 · 1회 $cost',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white54, fontSize: 11.5),
          ),
        ),
      ],
    );
  }

  Widget _levelDetail() => Text(
        _isKo
            ? '비문학 문제세트 · 문단별 분석 + 문제 + 해설\n${_lb.detail(_level)}'
            : '${_type.descriptionKo}\n${_level.detailKo(_type)}',
        style: const TextStyle(color: Colors.white60, fontSize: 12.5, height: 1.4),
      );

  Widget _statusIcon(QuickAiStageStatus s) => switch (s) {
        QuickAiStageStatus.pending =>
          const Icon(Icons.radio_button_unchecked, color: Colors.white38, size: 20),
        QuickAiStageStatus.running => const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2.4, color: _accent),
          ),
        QuickAiStageStatus.done =>
          const Icon(Icons.check_circle, color: Colors.lightGreenAccent, size: 20),
        QuickAiStageStatus.failed => const Icon(Icons.error, color: Colors.redAccent, size: 20),
      };

  QuickAiStageStatus _groupStatus(Iterable<QuickAiPartSpec> specs) {
    final list = specs.map((s) => _partStatus[s.key] ?? QuickAiStageStatus.pending).toList();
    if (list.isEmpty) return QuickAiStageStatus.done;
    if (list.any((s) => s == QuickAiStageStatus.failed)) return QuickAiStageStatus.failed;
    if (list.every((s) => s == QuickAiStageStatus.done)) return QuickAiStageStatus.done;
    if (list.any((s) => s != QuickAiStageStatus.pending)) return QuickAiStageStatus.running;
    return QuickAiStageStatus.pending;
  }

  Widget _progressPanel() {
    final analysis = _specs.where((s) => s.group == QuickAiPartGroup.analysis);
    final problems = _specs.where((s) => s.group != QuickAiPartGroup.analysis);
    final rows = <(String, QuickAiStageStatus, Iterable<QuickAiPartSpec>)>[
      if (_photoStage != null) ('⓪ 사진에서 지문 읽기', _photoStage!, const <QuickAiPartSpec>[]),
      (_isKo ? '① 문단·어휘 분석' : '① 구문·어휘 분석', _groupStatus(analysis), analysis),
      (
        _type == QuickAiOutputType.workbook ? '② 워크북 생성' : '② 문제 생성',
        _groupStatus(problems),
        problems,
      ),
      ('③ 자동 검수 (정답 번호 균등·번호·배점)', _review, const []),
      ('④ Word · PDF 문서 조립', _word, const []),
    ];
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '진행 상황 · ${_watch.elapsed.inSeconds}초 (동시 요청 ${_specs.length}개)',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          for (final (label, status, subs) in rows) ...[
            Row(
              children: [
                _statusIcon(status),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 14)),
                ),
              ],
            ),
            for (final s in subs)
              Padding(
                padding: const EdgeInsets.only(left: 30, top: 4),
                child: Row(
                  children: [
                    Transform.scale(
                      scale: 0.75,
                      child: _statusIcon(_partStatus[s.key] ?? QuickAiStageStatus.pending),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        s.label,
                        style: const TextStyle(color: Colors.white60, fontSize: 12.5),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }

  Widget _errorCard(String message) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.redAccent.withValues(alpha: 0.6)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(message, style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.4)),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                onPressed: _running ? null : () => _generate(),
                icon: const Icon(Icons.refresh),
                label: const Text('다시 시도'),
              ),
            ),
          ],
        ),
      );

  Widget _resultPanel(QuickAiResult r) {
    final isWb = r.type == QuickAiOutputType.workbook;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _accent.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${r.title} · ${r.type.labelKo} · ${r.level.badgeKo}',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15),
          ),
          const SizedBox(height: 4),
          Text(
            isWb
                ? 'STEP 1~7 · 항목 ${r.workbookSteps.fold<int>(0, (a, s) => a + s.items.length)}개'
                : '문항 ${r.allQuestions.length}개 · 정답 분포 ${_answerSpread(r)}',
            style: const TextStyle(color: Colors.white60, fontSize: 12.5),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _saveWord,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF7DD3FC),
              foregroundColor: Colors.black87,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            icon: const Icon(Icons.description_outlined),
            label: const Text('Word(.docx) 저장 · 공유', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            key: const ValueKey('quick-ai-save-pdf'),
            onPressed: _savePdf,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFFCA5A5),
              foregroundColor: Colors.black87,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            icon: const Icon(Icons.picture_as_pdf_outlined),
            label: const Text('PDF 저장 · 공유 (태블릿 필기용)', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 12),
          SegmentedButton<_PreviewTab>(
            segments: [
              const ButtonSegment(value: _PreviewTab.analysis, label: Text('분석')),
              ButtonSegment(value: _PreviewTab.problems, label: Text(isWb ? '워크북' : '문제')),
              ButtonSegment(value: _PreviewTab.answers, label: Text(isWb ? '정답지' : '정답·해설')),
            ],
            selected: {_tab},
            showSelectedIcon: false,
            onSelectionChanged: (s) => setState(() => _tab = s.first),
          ),
          const SizedBox(height: 12),
          ...switch (_tab) {
            _PreviewTab.analysis => _analysisPreview(r),
            _PreviewTab.problems => isWb ? _workbookPreview(r) : _questionPreview(r),
            _PreviewTab.answers => isWb ? _workbookAnswerPreview(r) : _answerPreview(r),
          },
        ],
      ),
    );
  }

  static String _answerSpread(QuickAiResult r) {
    final counts = List<int>.filled(5, 0);
    for (final q in r.allQuestions) {
      if (q.isMc && q.answerIndex >= 0) counts[q.answerIndex]++;
    }
    return [for (var i = 0; i < 5; i++) '${QaQuestion.markers[i]}${counts[i]}'].join(' ');
  }

  static const _h = TextStyle(color: _accent, fontWeight: FontWeight.w800, fontSize: 14);
  static const _b = TextStyle(color: Colors.white, fontSize: 13.5, height: 1.45);
  static const _m = TextStyle(color: Colors.white60, fontSize: 12.5, height: 1.4);

  Widget _gap() => const SizedBox(height: 10);

  List<Widget> _analysisPreview(QuickAiResult r) => [
        if (r.topic.isNotEmpty) Text('주제: ${r.topic}', style: _b),
        if (r.gist.isNotEmpty) Text('요지: ${r.gist}', style: _b),
        if (r.suggestedTitle.isNotEmpty) Text('제목: ${r.suggestedTitle}', style: _b),
        for (final f in r.flow) Text('· ${f.key}: ${f.value}', style: _m),
        _gap(),
        Text('${r.subject == QuickAiSubject.nonfiction ? '어휘' : '단어장'} ${r.vocab.length}개', style: _h),
        for (final v in r.vocab)
          Text(
            '${v.word}${v.pron.isNotEmpty ? ' [${v.pron}]' : ''} — ${v.meaning}'
            '${v.synonyms.isNotEmpty ? ' (≒ ${v.synonyms})' : ''}',
            style: _m,
          ),
        _gap(),
        Text(r.labels.part2.replaceFirst(RegExp(r'^Part \d\. '), ''), style: _h),
        for (final s in r.sentences) ...[
          Text('${s.no}. ${s.chunked}', style: _b),
          if (s.direct.isNotEmpty) Text('   ${r.labels.rowDirect}: ${s.direct}', style: _m),
          if (s.ko.isNotEmpty) Text('   ${r.labels.rowKo}: ${s.ko}', style: _m),
          if (s.tip.isNotEmpty) Text('   ${r.labels.rowTip}: ${s.tip}', style: _m),
          const SizedBox(height: 4),
        ],
        if (r.lexicon.isNotEmpty) ...[
          _gap(),
          const Text('심화 · 유의어/패러프레이징', style: _h),
          for (final l in r.lexicon) Text('${l.word}: ${l.synonyms} / ${l.paraphrase}', style: _m),
        ],
        if (r.traps.isNotEmpty) ...[
          _gap(),
          const Text('심화 · 문법 함정', style: _h),
          for (final t in r.traps) Text('☐ ${t.point} — ${t.trap}', style: _m),
        ],
      ];

  List<Widget> _questionPreview(QuickAiResult r) {
    final out = <Widget>[];
    String? section;
    for (final q in r.allQuestions) {
      if (q.section != section) {
        section = q.section;
        out
          ..add(_gap())
          ..add(Text('■ ${q.section}', style: _h));
      }
      out.add(Text('${q.number}. ${q.stem}', style: _b));
      if (q.passage.isNotEmpty) {
        out.add(Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(border: Border.all(color: Colors.white24)),
          child: Text(q.passage, style: _m),
        ));
      }
      for (var i = 0; i < q.options.length; i++) {
        if (q.options[i] == QaQuestion.markers[i]) continue;
        out.add(Text('  ${QaQuestion.markers[i]} ${q.options[i]}', style: _m));
      }
      out.add(const SizedBox(height: 6));
    }
    return out;
  }

  List<Widget> _answerPreview(QuickAiResult r) => [
        for (final q in r.allQuestions) ...[
          Text('${q.number}. 정답 ${q.answerLabel}', style: _b),
          if (q.explanation.isNotEmpty) Text(q.explanation, style: _m),
          const SizedBox(height: 6),
        ],
      ];

  List<Widget> _workbookPreview(QuickAiResult r) => [
        for (final step in r.workbookSteps.where((s) => s.step >= 3)) ...[
          _gap(),
          Text('STEP ${step.step}. ${step.title}', style: _h),
          Text(step.instruction, style: _m),
          for (final i in step.items) ...[
            Text('${i.number}. ${i.prompt}', style: _b),
            if (i.chunks.isNotEmpty) Text('   [ ${i.chunks.join(' / ')} ]', style: _m),
            if (i.sub.isNotEmpty) Text('   ${step.step == 7 ? '힌트' : '조건'}: ${i.sub}', style: _m),
          ],
        ],
      ];

  List<Widget> _workbookAnswerPreview(QuickAiResult r) => [
        for (final step in r.workbookSteps.where((s) => s.step >= 2)) ...[
          _gap(),
          Text('STEP ${step.step}. ${step.title}', style: _h),
          for (final i in step.items)
            Text(
              '${i.number}. ${step.step == 2 ? '${i.prompt} = ' : ''}${i.answer}'
              '${i.explanation.isNotEmpty ? '  — ${i.explanation}' : ''}',
              style: _m,
            ),
        ],
      ];
}
