/// 따라쓰기 · 획순 애니메이션 · 무가이드 필기 인식 코어 위젯.
///
/// - [StrokePracticeMode.guidedShadow]: 그림자/획순 가이드 위를 번호 순서대로 따라쓰기.
/// - [StrokePracticeMode.freehandRecognition]: 그림자 없이 자유 필기 후 필기 인식으로 판정.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:morpheusmath/features/second_language/domain/second_language_models.dart';
import 'package:morpheusmath/features/second_language/presentation/widgets/second_language_chrome.dart';
import 'package:morpheusmath/features/second_language/services/japanese_ink_hook.dart';

/// 필기 연습 단계 모드.
enum StrokePracticeMode {
  /// 그림자 + 획순 번호/화살표 위를 따라쓰는 모드.
  guidedShadow,

  /// 그림자 없이 빈 칸에 직접 쓰고 필기 인식으로 판정하는 모드.
  freehandRecognition,
}

/// Compares paths in board-normalized coordinates so precision is independent of
/// device size and sampling rate. Endpoints, net direction, and matched distances
/// along the path all matter; tracing a loop backwards is not a pass.
bool followsJapaneseStroke(List<Offset> attempt, List<Offset> guide) {
  if (attempt.length < 2 || guide.length < 2) return false;
  if (attempt.any((p) => !p.dx.isFinite || !p.dy.isFinite) ||
      guide.any((p) => !p.dx.isFinite || !p.dy.isFinite)) {
    return false;
  }
  List<double> distances(List<Offset> path) {
    final result = [0.0];
    for (var i = 1; i < path.length; i++) {
      result.add(result.last + (path[i] - path[i - 1]).distance);
    }
    return result;
  }

  final attemptDistances = distances(attempt);
  final guideDistances = distances(guide);
  final idealLength = guideDistances.last;
  final actualLength = attemptDistances.last;
  if (idealLength < 0.01 ||
      actualLength < idealLength * 0.48 ||
      actualLength > idealLength * 1.7 + 0.03) {
    return false;
  }
  final endpointLimit = (idealLength * 0.28).clamp(0.045, 0.12);
  if ((attempt.first - guide.first).distance > endpointLimit ||
      (attempt.last - guide.last).distance > endpointLimit) {
    return false;
  }

  final desiredDirection = guide.last - guide.first;
  final actualDirection = attempt.last - attempt.first;
  if (desiredDirection.distance > 0.07) {
    if (actualDirection.distance < 0.001) return false;
    final dot =
        desiredDirection.dx * actualDirection.dx +
        desiredDirection.dy * actualDirection.dy;
    if (dot < desiredDirection.distance * actualDirection.distance * 0.72) {
      return false;
    }
  }

  Offset sample(List<Offset> path, List<double> cumulative, double t) {
    final target = cumulative.last * t;
    for (var i = 1; i < path.length; i++) {
      final span = cumulative[i] - cumulative[i - 1];
      if (span > 0 && cumulative[i] >= target) {
        return Offset.lerp(
          path[i - 1],
          path[i],
          (target - cumulative[i - 1]) / span,
        )!;
      }
    }
    return path.last;
  }

  final pathLimit = (idealLength * 0.24).clamp(0.04, 0.11);
  var distanceSum = 0.0;
  for (var i = 1; i < 8; i++) {
    final t = i / 8;
    final delta =
        (sample(attempt, attemptDistances, t) -
                sample(guide, guideDistances, t))
            .distance;
    if (delta > pathLimit * 1.65) return false;
    distanceSum += delta;
  }
  return distanceSum / 7 <= pathLimit;
}

/// 그림자 없이 쓴 손글씨를 목표 글자의 획 가이드와 모양으로 비교한다.
///
/// 위치와 크기는 글자가 차지한 영역(가로·세로 중 긴 쪽)에 맞춰 정규화하므로
/// 칸의 구석에 작게 쓰거나 크게 써도 같은 모양이면 통과한다.
/// 획 수와 획 순서는 요구하지 않는다(손가락 필기에서 획을 잇거나 나누는 경우 허용).
/// 대신 양방향 거리(쓴 획 → 가이드, 가이드 → 쓴 획)를 함께 보아
/// 전혀 다른 글자, 빠진 획, 빈 낙서는 걸러 낸다.
bool matchesJapaneseFreehandShape(
  List<List<Offset>> attempt,
  List<StrokeGuide> guides, {
  double threshold = 0.12,
}) {
  final guideStrokes = <List<Offset>>[
    for (final g in guides)
      if (g.points.isNotEmpty) g.points,
  ];
  final userStrokes = <List<Offset>>[
    for (final s in attempt)
      if (s.isNotEmpty && s.every((p) => p.dx.isFinite && p.dy.isFinite)) s,
  ];
  if (guideStrokes.isEmpty || userStrokes.isEmpty) return false;
  if (userStrokes.length > guideStrokes.length * 3 + 3) return false;

  List<Offset> cloud(List<List<Offset>> strokes) {
    final pts = <Offset>[];
    for (final s in strokes) {
      if (s.length == 1) {
        pts.add(s.first);
        continue;
      }
      for (var i = 1; i < s.length; i++) {
        final a = s[i - 1];
        final b = s[i];
        final len = (b - a).distance;
        final n = math.max(1, (len / 0.02).ceil());
        if (i == 1) pts.add(a);
        for (var k = 1; k <= n; k++) {
          pts.add(Offset.lerp(a, b, k / n)!);
        }
      }
    }
    return pts;
  }

  double spanOf(List<Offset> pts) {
    var minX = double.infinity, minY = double.infinity;
    var maxX = -double.infinity, maxY = -double.infinity;
    for (final p in pts) {
      minX = math.min(minX, p.dx);
      maxX = math.max(maxX, p.dx);
      minY = math.min(minY, p.dy);
      maxY = math.max(maxY, p.dy);
    }
    return math.max(maxX - minX, maxY - minY);
  }

  List<Offset>? normalize(List<Offset> pts) {
    var minX = double.infinity, minY = double.infinity;
    var maxX = -double.infinity, maxY = -double.infinity;
    for (final p in pts) {
      minX = math.min(minX, p.dx);
      maxX = math.max(maxX, p.dx);
      minY = math.min(minY, p.dy);
      maxY = math.max(maxY, p.dy);
    }
    final span = math.max(maxX - minX, maxY - minY);
    if (span < 1e-6) return null;
    final cx = (minX + maxX) / 2;
    final cy = (minY + maxY) / 2;
    return [
      for (final p in pts)
        Offset(0.5 + (p.dx - cx) / span, 0.5 + (p.dy - cy) / span),
    ];
  }

  double pathLength(List<List<Offset>> strokes) {
    var total = 0.0;
    for (final s in strokes) {
      for (var i = 1; i < s.length; i++) {
        total += (s[i] - s[i - 1]).distance;
      }
    }
    return total;
  }

  final rawUser = cloud(userStrokes);
  // 점 하나짜리 낙서나 아주 작은 표시는 글자로 보지 않는다.
  if (rawUser.length < 4 || spanOf(rawUser) < 0.08) return false;

  final user = normalize(rawUser);
  final guide = normalize(cloud(guideStrokes));
  if (user == null || guide == null) return false;

  // 정규화 좌표계에서 잉크 길이를 비교해, 지나치게 짧거나 덧그린 낙서를 거른다.
  List<List<Offset>> renormalizeStrokes(List<List<Offset>> strokes) {
    final all = [for (final s in strokes) ...s];
    var minX = double.infinity, minY = double.infinity;
    var maxX = -double.infinity, maxY = -double.infinity;
    for (final p in all) {
      minX = math.min(minX, p.dx);
      maxX = math.max(maxX, p.dx);
      minY = math.min(minY, p.dy);
      maxY = math.max(maxY, p.dy);
    }
    final span = math.max(maxX - minX, maxY - minY);
    final cx = (minX + maxX) / 2;
    final cy = (minY + maxY) / 2;
    return [
      for (final s in strokes)
        [
          for (final p in s)
            Offset(0.5 + (p.dx - cx) / span, 0.5 + (p.dy - cy) / span),
        ],
    ];
  }

  final userLen = pathLength(renormalizeStrokes(userStrokes));
  final guideLen = pathLength(renormalizeStrokes(guideStrokes));
  if (guideLen <= 0) return false;
  final lengthRatio = userLen / guideLen;
  if (lengthRatio < 0.45 || lengthRatio > 2.1) return false;

  double nearest(Offset p, List<Offset> pts) {
    var best = double.infinity;
    for (final q in pts) {
      final d = (p - q).distanceSquared;
      if (d < best) best = d;
    }
    return math.sqrt(best);
  }

  List<double> distances(List<Offset> from, List<Offset> to) {
    final ds = [for (final p in from) nearest(p, to)]..sort();
    return ds;
  }

  double mean(List<double> ds) => ds.reduce((a, b) => a + b) / ds.length;
  double pct(List<double> ds, double q) =>
      ds[math.min(ds.length - 1, (q * (ds.length - 1)).round())];

  final forward = distances(user, guide);
  final backward = distances(guide, user);
  final metric =
      (mean(forward) + mean(backward)) / 2 +
      0.5 * math.max(pct(forward, 0.9), pct(backward, 0.9));
  return metric <= threshold;
}

/// ML Kit 후보 문자열과 목표 글자를 비교한다. 앞뒤 공백·사이 공백은 무시한다.
bool japaneseInkCandidatesContain(List<String> candidates, String target) {
  final t = target.replaceAll(RegExp(r'\s+'), '');
  if (t.isEmpty) return false;
  for (final c in candidates) {
    if (c.replaceAll(RegExp(r'\s+'), '') == t) return true;
  }
  return false;
}

class StrokeTracingCanvas extends StatefulWidget {
  const StrokeTracingCanvas({
    super.key,
    required this.character,
    required this.strokes,
    this.accentColor = SecondLanguageChrome.seal,
    this.inkRecognizer,
    this.onStrokeGoalReached,
    this.onRecognitionResult,
    this.onTracingActiveChanged,
    this.expand = false,
    this.compactControls = false,
    this.mode = StrokePracticeMode.guidedShadow,
    this.resetNonce = 0,
    this.allowHintPeek = false,
    this.recognitionButtonLabel = '필기 인식',
    this.statusOverride,
    this.showFeedbackPopup = true,
    this.onListen,
    this.listenLabel = '발음 듣기',
  });

  final String character;
  final List<StrokeGuide> strokes;
  final Color accentColor;
  final JapaneseInkRecognizer? inkRecognizer;
  final VoidCallback? onStrokeGoalReached;

  /// 무가이드 필기 인식 판정 결과 콜백.
  final void Function(bool matched, List<String> candidates)?
  onRecognitionResult;

  /// 손가락(펜)이 캔버스에 닿아 있는 동안 true, 떼면 false.
  final ValueChanged<bool>? onTracingActiveChanged;

  /// true면 부모가 준 높이 안에서 캔버스가 최대한 크게(정사각형) 늘어난다.
  final bool expand;

  /// true면 아래 버튼을 한 줄 고대비 툴바로 깔끔하게 배치한다.
  final bool compactControls;

  /// 그림자 따라쓰기 vs 무가이드 필기 인식 모드.
  final StrokePracticeMode mode;

  /// 값이 바뀌면 캔버스를 깨끗이 비우고 다음 회차 입력을 받는다.
  final int resetNonce;

  /// 무가이드 모드에서 막힐 때 잠깐 힌트 보기를 허용할지 여부.
  final bool allowHintPeek;

  /// 필기 인식 실행 버튼 문구.
  final String recognitionButtonLabel;

  /// 외부에서 안내 문구를 덮어쓸 때 사용(선택).
  final String? statusOverride;

  /// Hide transient tracing instructions after the learner completes a character.
  final bool showFeedbackPopup;

  /// 좌우 사이드 도구 배치([expand])에서 왼쪽 컬럼에 「발음 듣기」를 둘 때 사용.
  final VoidCallback? onListen;
  final String listenLabel;

  @override
  State<StrokeTracingCanvas> createState() => _StrokeTracingCanvasState();
}

class _StrokeTracingCanvasState extends State<StrokeTracingCanvas>
    with SingleTickerProviderStateMixin {
  final List<List<Offset>> _userStrokes = [];
  List<Offset>? _activeStroke;
  List<Offset>? _retryStroke;
  int _inkRevision = 0;
  late bool _showGuide;
  bool _goalNotified = false;
  String? _inkResult;
  bool? _inkMatched;
  bool _recognizing = false;
  Size _lastCanvasSize = const Size(260, 260);
  int? _activePointer;
  bool _tracingActive = false;
  late final EagerGestureRecognizer _eagerRecognizer;

  late final AnimationController _animController;

  /// 안내·피드백 팝업: 잠깐 보였다가 스스로 사라진다(반복 애니메이션 없음).
  Timer? _popupTimer;
  bool _popupVisible = true;
  String _popupText = '';
  _PopupTone _popupTone = _PopupTone.info;

  bool get _isFreehand => widget.mode == StrokePracticeMode.freehandRecognition;

  @override
  void initState() {
    super.initState();
    _showGuide = !_isFreehand;
    _animController = AnimationController(
      vsync: this,
      duration: _animationDuration(),
    );
    _eagerRecognizer = EagerGestureRecognizer(
      supportedDevices: const {
        PointerDeviceKind.touch,
        PointerDeviceKind.stylus,
        PointerDeviceKind.invertedStylus,
        PointerDeviceKind.mouse,
        PointerDeviceKind.unknown,
      },
    );
    _popupText = _feedbackText();
    _popupTone = _feedbackTone();
    _schedulePopupHide();
  }

  void _schedulePopupHide() {
    _popupTimer?.cancel();
    _popupTimer = Timer(const Duration(milliseconds: 2400), () {
      if (!mounted) return;
      // 숨김은 내부 setState로 처리해 팝업이 다시 뜨지 않게 한다.
      super.setState(() => _popupVisible = false);
    });
  }

  /// 안내 문구가 바뀌었으면 팝업을 다시 잠깐 띄운다.
  void _syncPopup() {
    final text = _feedbackText();
    if (text == _popupText) return;
    _popupText = text;
    _popupTone = _feedbackTone();
    _popupVisible = true;
    _schedulePopupHide();
  }

  _PopupTone _feedbackTone() {
    if (_inkMatched == true) return _PopupTone.success;
    if (_retryStroke != null || _inkMatched == false) return _PopupTone.retry;
    final expected = widget.strokes.length;
    if (!_isFreehand &&
        expected > 0 &&
        _userStrokes.length == expected &&
        widget.strokes.every((s) => s.points.length >= 2)) {
      return _PopupTone.success;
    }
    return _PopupTone.info;
  }

  void _setTracingActive(bool active) {
    if (_tracingActive == active) return;
    _tracingActive = active;
    widget.onTracingActiveChanged?.call(active);
  }

  void _onPointerDown(PointerDownEvent event) {
    if (_activePointer != null) return;
    _activePointer = event.pointer;
    _setTracingActive(true);
    _beginStroke(event.localPosition);
  }

  void _onPointerMove(PointerMoveEvent event) {
    if (event.pointer != _activePointer) return;
    _extendStroke(event.localPosition);
  }

  void _onPointerUp(PointerUpEvent event) {
    if (event.pointer != _activePointer) return;
    _activePointer = null;
    _finishStroke();
    _setTracingActive(false);
  }

  void _onPointerCancel(PointerCancelEvent event) {
    if (event.pointer != _activePointer) return;
    _activePointer = null;
    if (_activeStroke != null) {
      setState(() => _activeStroke = null);
    }
    _setTracingActive(false);
  }

  Duration _animationDuration() {
    final count = math.max(1, widget.strokes.length);
    return Duration(milliseconds: count * 900);
  }

  @override
  void didUpdateWidget(covariant StrokeTracingCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    final resetNeeded =
        oldWidget.character != widget.character ||
        oldWidget.strokes != widget.strokes ||
        oldWidget.inkRecognizer != widget.inkRecognizer ||
        oldWidget.mode != widget.mode ||
        oldWidget.resetNonce != widget.resetNonce;
    if (resetNeeded) {
      _activePointer = null;
      _showGuide = !_isFreehand;
      _userStrokes.clear();
      _activeStroke = null;
      _retryStroke = null;
      _goalNotified = false;
      _invalidateInkResult();
      _animController.duration = _animationDuration();
      _animController.reset();
      _popupText = _feedbackText();
      _popupTone = _feedbackTone();
      _popupVisible = true;
      _schedulePopupHide();
    }
  }

  @override
  void dispose() {
    if (_tracingActive) {
      _tracingActive = false;
      widget.onTracingActiveChanged?.call(false);
    }
    _popupTimer?.cancel();
    _eagerRecognizer.dispose();
    _animController.dispose();
    super.dispose();
  }

  @override
  void setState(VoidCallback fn) {
    super.setState(() {
      fn();
      _syncPopup();
    });
  }

  void _invalidateInkResult() {
    _inkRevision++;
    _recognizing = false;
    _inkResult = null;
    _inkMatched = null;
  }

  void _clear() {
    setState(() {
      _userStrokes.clear();
      _activeStroke = null;
      _retryStroke = null;
      _goalNotified = false;
      _invalidateInkResult();
    });
  }

  void _undo() {
    if (_userStrokes.isEmpty && _retryStroke == null) return;
    setState(() {
      if (_retryStroke != null) {
        _retryStroke = null;
      } else {
        _userStrokes.removeLast();
      }
      _invalidateInkResult();
      if (_userStrokes.length < widget.strokes.length) {
        _goalNotified = false;
      }
    });
  }

  void _playStrokeOrder() {
    if (widget.strokes.isEmpty) return;
    _animController.duration = _animationDuration();
    _animController.forward(from: 0);
  }

  bool get _hasInk => _userStrokes.isNotEmpty || _retryStroke != null;

  List<List<Offset>> get _freehandInk => [
    ..._userStrokes,
    ?_retryStroke,
  ];

  /// 그림자 없는 필기의 모양 보조 판정.
  bool _fallbackStrokeMatch({double threshold = 0.12}) {
    if (widget.strokes.isEmpty) return _userStrokes.isNotEmpty;
    return matchesJapaneseFreehandShape(
      _freehandInk,
      widget.strokes,
      threshold: threshold,
    );
  }

  Future<void> _runInkCheck() async {
    if (!_hasInk || _recognizing) return;
    final recognizer = widget.inkRecognizer;
    final target = widget.character;
    final size = _lastCanvasSize;
    final revision = ++_inkRevision;

    if (recognizer != null && recognizer.isSupported) {
      final snapshot = <List<Offset>>[
        for (final stroke in _userStrokes)
          [
            for (final p in stroke)
              Offset(p.dx * size.width, p.dy * size.height),
          ],
        if (_retryStroke case final retry?)
          [
            for (final p in retry)
              Offset(p.dx * size.width, p.dy * size.height),
          ],
      ];
      setState(() => _recognizing = true);
      List<String> candidates;
      try {
        candidates = await recognizer.recognizeCandidates(snapshot, size);
      } catch (_) {
        candidates = const [];
      }
      if (!mounted || revision != _inkRevision) return;
      var matched = japaneseInkCandidatesContain(candidates, target);
      // ML Kit이 아무 후보도 주지 못하면(모델 준비 실패 등) 모양 보조 판정으로
      // 확인한다. 다른 글자로 읽힌 경우에는 ML Kit 판정을 따른다.
      if (!matched && candidates.isEmpty && widget.strokes.isNotEmpty) {
        matched = _fallbackStrokeMatch();
      }
      setState(() {
        _recognizing = false;
        _inkMatched = matched;
        if (candidates.isEmpty) {
          _inkResult = '글자를 인식하지 못했어요. 지우고 조금 더 또박또박 써 보세요.';
        } else if (matched) {
          _inkResult = '인식 성공: "$target"로 정확히 읽었어요!';
        } else {
          _inkResult =
              '인식 후보: ${candidates.take(3).join(", ")} · 다시 써 보세요.';
        }
      });
      widget.onRecognitionResult?.call(matched, candidates);
      return;
    }

    // ML Kit 미지원 환경(데스크톱·웹 등)에서는 획 경로 기반 보조 판정으로 진행한다.
    final matched = _fallbackStrokeMatch();
    setState(() {
      _inkMatched = matched;
      _inkResult = matched
          ? '인식 성공: "$target" 모양이 정확해요!'
          : '모양이 조금 달라요. 지우고 천천히 다시 써 보세요.';
    });
    widget.onRecognitionResult?.call(matched, matched ? [target] : const []);
  }

  Offset _normalize(Offset p) =>
      Offset(p.dx / _lastCanvasSize.width, p.dy / _lastCanvasSize.height);

  void _beginStroke(Offset localPosition) {
    if (!_isFreehand &&
        widget.strokes.isNotEmpty &&
        _userStrokes.length >= widget.strokes.length) {
      return;
    }
    setState(() {
      _invalidateInkResult();
      _retryStroke = null;
      _activeStroke = [_normalize(localPosition)];
    });
  }

  void _extendStroke(Offset localPosition) {
    final active = _activeStroke;
    if (active == null) return;
    setState(() {
      active.add(_normalize(localPosition));
    });
  }

  void _finishStroke() {
    final active = _activeStroke;
    if (active == null) return;
    if (_isFreehand) {
      setState(() {
        if (active.length >= 2) {
          _userStrokes.add(List<Offset>.of(active));
        }
        _activeStroke = null;
      });
      return;
    }
    final index = _userStrokes.length;
    final hasGuide = widget.strokes.isNotEmpty;
    final guideIsAvailable =
        hasGuide && widget.strokes[index].points.length >= 2;
    setState(() {
      if (active.length >= 2 &&
          (!guideIsAvailable ||
              followsJapaneseStroke(active, widget.strokes[index].points))) {
        _userStrokes.add(List<Offset>.of(active));
      } else {
        _retryStroke = List<Offset>.of(active);
      }
      _activeStroke = null;
    });
    if (!_goalNotified &&
        hasGuide &&
        widget.strokes.every((s) => s.points.length >= 2) &&
        _userStrokes.length == widget.strokes.length) {
      _goalNotified = true;
      widget.onStrokeGoalReached?.call();
    }
  }

  String _feedbackText() {
    if (widget.statusOverride != null) return widget.statusOverride!;
    if (_inkResult != null) return _inkResult!;
    if (_isFreehand) {
      return _hasInk
          ? '다 썼다면 「${widget.recognitionButtonLabel}」을 눌러 확인하세요.'
          : '그림자 없이 빈 칸에 직접 써 보세요.';
    }
    final expected = widget.strokes.length;
    final drawn = _userStrokes.length;
    if (_retryStroke != null) {
      return '모양을 조금 더 천천히 따라 그려 봐요 · ${drawn + 1}번째 획 다시 쓰기';
    }
    if (expected == 0) {
      return drawn == 0 ? '캔버스에 자유롭게 써 보세요.' : '현재 $drawn획 작성 중';
    }
    if (drawn == 0) {
      return '번호 순서대로 그림자 위를 따라 써 보세요.';
    }
    if (drawn < expected) {
      final nextHint = widget.strokes[drawn].hint;
      return '$drawn / $expected획 작성 완료${nextHint != null ? " · 다음: $nextHint" : ""}';
    }
    if (drawn == expected) {
      return '따라쓰기 완료! 아주 깔끔하게 따라 썼어요.';
    }
    return '$drawn획 작성됨 (권장 $expected획 · 지우거나 되돌려 다시 써 볼 수 있어요)';
  }

  @override
  Widget build(BuildContext context) {
    final expected = widget.strokes.length;
    final guidedReached =
        !_isFreehand &&
        expected > 0 &&
        _userStrokes.length == expected &&
        widget.strokes.every((s) => s.points.length >= 2);
    final isSuccess = guidedReached || _inkMatched == true;
    final isWarn = _retryStroke != null || _inkMatched == false;

    final borderColor = isSuccess
        ? SecondLanguageChrome.doneInk
        : isWarn
        ? SecondLanguageChrome.warnInk
        : SecondLanguageChrome.line;

    final canvasBox = Center(
      child: ConstrainedBox(
        constraints: widget.expand
            ? const BoxConstraints()
            : const BoxConstraints(maxWidth: 300, maxHeight: 300),
        child: AspectRatio(
          aspectRatio: 1,
          child: LayoutBuilder(
            builder: (context, constraints) {
              _lastCanvasSize = constraints.biggest;
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: borderColor,
                    width: isSuccess || isWarn ? 2.2 : 1.5,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Listener(
                    key: const ValueKey('second-lang-tracing-pad'),
                    behavior: HitTestBehavior.opaque,
                    onPointerDown: _onPointerDown,
                    onPointerMove: _onPointerMove,
                    onPointerUp: _onPointerUp,
                    onPointerCancel: _onPointerCancel,
                    child: RawGestureDetector(
                      behavior: HitTestBehavior.opaque,
                      gestures: <Type, GestureRecognizerFactory>{
                        EagerGestureRecognizer:
                            GestureRecognizerFactoryWithHandlers<
                              EagerGestureRecognizer
                            >(() => _eagerRecognizer, (_) {}),
                      },
                      child: AnimatedBuilder(
                        animation: _animController,
                        builder: (context, _) {
                          return CustomPaint(
                            painter: _StrokeTracingPainter(
                              character: widget.character,
                              guideStrokes: widget.strokes,
                              userStrokes: _userStrokes,
                              activeStroke: _activeStroke,
                              retryStroke: _retryStroke,
                              showGuide: _showGuide,
                              animationValue:
                                  _animController.isAnimating ||
                                      _animController.value > 0
                                  ? _animController.value
                                  : null,
                              accentColor: widget.accentColor,
                            ),
                            size: constraints.biggest,
                          );
                        },
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );

    // 안내·피드백 팝업은 글씨판(캔버스) 위에 겹치지 않도록, 글씨판 바깥 위쪽에 둔다.
    final popupAboveBoard = SizedBox(
      height: 44,
      child: IgnorePointer(
        child: AnimatedOpacity(
          key: const ValueKey('second-lang-tracing-popup'),
          opacity: _popupVisible ? 1 : 0,
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOut,
          child: Center(child: _FeedbackPopup(text: _popupText, tone: _popupTone)),
        ),
      ),
    );

    if (widget.expand) {
      // 좌우 남는 공간에 도구 버튼을 세로로 두고, 가운데 정사각형 캔버스를 크게 쓴다.
      // 안내 팝업은 자리를 차지하지 않고, 글씨판 바깥 위쪽(진한 띠 위)에 잠깐 겹쳐 띄운다.
      return LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final sideWidth = w < 420 ? 92.0 : (w < 560 ? 96.0 : 100.0);
          const compactSide = true;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: sideWidth,
                      child: _sideColumn(_leftTools(compactSide)),
                    ),
                    const SizedBox(width: 6),
                    Expanded(child: canvasBox),
                    const SizedBox(width: 6),
                    SizedBox(
                      width: sideWidth,
                      child: _sideColumn(_rightTools(compactSide)),
                    ),
                  ],
              ),
              if (widget.showFeedbackPopup)
                Positioned(
                left: 4,
                right: 92,
                top: -42,
                height: 36,
                child: IgnorePointer(
                  child: AnimatedOpacity(
                    key: const ValueKey('second-lang-tracing-popup'),
                    opacity: _popupVisible ? 1 : 0,
                    duration: const Duration(milliseconds: 320),
                    curve: Curves.easeOut,
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: _FeedbackPopup(
                          text: _popupText,
                          tone: _popupTone,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.showFeedbackPopup) popupAboveBoard,
        const SizedBox(height: 4),
        canvasBox,
        const SizedBox(height: 10),
        _buildControls(),
      ],
    );
  }

  Widget _sideColumn(List<Widget> children) {
    return LayoutBuilder(
      builder: (context, c) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: c.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8),
                  children[i],
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _leftTools(bool compact) {
    return [
      if (!_isFreehand)
        _SideToolButton(
          key: const ValueKey('second-lang-play-stroke-order'),
          icon: Icons.play_arrow_rounded,
          label: '획순 보기',
          compact: compact,
          tone: _SideTone.tonal,
          onPressed: widget.strokes.isEmpty ? null : _playStrokeOrder,
        ),
      if (!_isFreehand || widget.allowHintPeek)
        _SideToolButton(
          key: const ValueKey('second-lang-toggle-guide'),
          icon: _showGuide ? Icons.visibility_rounded : Icons.visibility_off_rounded,
          label: _isFreehand
              ? (_showGuide ? '힌트 숨기기' : '잠깐 힌트')
              : (_showGuide ? '그림자 숨기기' : '그림자 보기'),
          compact: compact,
          tone: _SideTone.outlined,
          onPressed: () => setState(() => _showGuide = !_showGuide),
        ),
      if (widget.onListen != null)
        _SideToolButton(
          key: const ValueKey('second-lang-side-listen'),
          icon: Icons.volume_up_rounded,
          label: widget.listenLabel,
          compact: compact,
          tone: _SideTone.outlined,
          onPressed: widget.onListen,
        ),
    ];
  }

  List<Widget> _rightTools(bool compact) {
    return [
      _SideToolButton(
        key: const ValueKey('second-lang-undo-stroke'),
        icon: Icons.undo_rounded,
        label: '되돌리기',
        compact: compact,
        tone: _SideTone.outlined,
        onPressed: _hasInk ? _undo : null,
      ),
      _SideToolButton(
        key: const ValueKey('second-lang-clear-stroke'),
        icon: Icons.delete_outline_rounded,
        label: '지우기',
        compact: compact,
        tone: _SideTone.outlined,
        onPressed: _hasInk ? _clear : null,
      ),
      if (_isFreehand)
        _SideToolButton(
          key: const ValueKey('second-lang-ink-check'),
          icon: Icons.auto_fix_high_rounded,
          label: _recognizing
              ? '인식 중...'
              : widget.recognitionButtonLabel == '필기 인식 확인'
              ? '인식 확인'
              : widget.recognitionButtonLabel,
          compact: compact,
          tone: _SideTone.primary,
          accent: widget.accentColor,
          onPressed: _recognizing || !_hasInk ? null : _runInkCheck,
        ),
    ];
  }

  Widget _buildControls() {
    const compactPadding = EdgeInsets.symmetric(horizontal: 11, vertical: 7);
    final outlinedStyle = SecondLanguageChrome.outlinedButtonStyle(
      foreground: SecondLanguageChrome.ink,
    ).copyWith(
      padding: const WidgetStatePropertyAll(compactPadding),
      minimumSize: const WidgetStatePropertyAll(Size(0, 36)),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
    final primaryStyle = SecondLanguageChrome.filledButtonStyle(
      background: widget.accentColor,
    ).copyWith(
      padding: const WidgetStatePropertyAll(compactPadding),
      minimumSize: const WidgetStatePropertyAll(Size(0, 36)),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
    final secondaryFilledStyle = SecondLanguageChrome.tonalButtonStyle(
      background: SecondLanguageChrome.paperDeep,
      foreground: SecondLanguageChrome.ink,
    ).copyWith(
      padding: const WidgetStatePropertyAll(compactPadding),
      minimumSize: const WidgetStatePropertyAll(Size(0, 36)),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );

    final showInkButton = _isFreehand;

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 6,
      children: [
        if (!_isFreehand)
          FilledButton.icon(
            key: const ValueKey('second-lang-play-stroke-order'),
            style: secondaryFilledStyle,
            onPressed: widget.strokes.isEmpty ? null : _playStrokeOrder,
            icon: const Icon(Icons.play_arrow_rounded, size: 18),
            label: const Text('획순 보기', style: TextStyle(fontSize: 13)),
          ),
        if (!_isFreehand || widget.allowHintPeek)
          OutlinedButton.icon(
            key: const ValueKey('second-lang-toggle-guide'),
            style: outlinedStyle,
            onPressed: () => setState(() => _showGuide = !_showGuide),
            icon: Icon(
              _showGuide ? Icons.visibility : Icons.visibility_off,
              size: 17,
            ),
            label: Text(
              _isFreehand
                  ? (_showGuide ? '힌트 숨기기' : '힌트 보기')
                  : (_showGuide ? '가이드 켜짐' : '가이드 꺼짐'),
              style: const TextStyle(fontSize: 13),
            ),
          ),
        OutlinedButton.icon(
          key: const ValueKey('second-lang-undo-stroke'),
          style: outlinedStyle,
          onPressed: _hasInk ? _undo : null,
          icon: const Icon(Icons.undo_rounded, size: 17),
          label: const Text('되돌리기', style: TextStyle(fontSize: 13)),
        ),
        OutlinedButton.icon(
          key: const ValueKey('second-lang-clear-stroke'),
          style: outlinedStyle,
          onPressed: _hasInk ? _clear : null,
          icon: const Icon(Icons.delete_outline_rounded, size: 17),
          label: const Text('지우기', style: TextStyle(fontSize: 13)),
        ),
        if (showInkButton)
          FilledButton.icon(
            key: const ValueKey('second-lang-ink-check'),
            style: primaryStyle,
            onPressed: _recognizing || !_hasInk ? null : _runInkCheck,
            icon: const Icon(Icons.auto_fix_high_rounded, size: 18),
            label: Text(
              _recognizing ? '인식 중...' : widget.recognitionButtonLabel,
              style: const TextStyle(fontSize: 13),
            ),
          ),
      ],
    );
  }
}

enum _PopupTone { info, success, retry }

/// 글씨판 위쪽에 잠깐 떴다 사라지는 안내·피드백 팝업(종이 바탕 + 청록/잉크 테두리).
class _FeedbackPopup extends StatelessWidget {
  const _FeedbackPopup({required this.text, required this.tone});

  final String text;
  final _PopupTone tone;

  @override
  Widget build(BuildContext context) {
    final (bg, border, fg, icon) = switch (tone) {
      _PopupTone.success => (
        SecondLanguageChrome.doneBg,
        SecondLanguageChrome.doneInk,
        SecondLanguageChrome.doneInk,
        Icons.check_circle_rounded,
      ),
      _PopupTone.retry => (
        SecondLanguageChrome.warnBg,
        SecondLanguageChrome.warnInk,
        SecondLanguageChrome.warnInk,
        Icons.refresh_rounded,
      ),
      _PopupTone.info => (
        const Color(0xFFFFFBF2),
        const Color(0xFF1E5163),
        SecondLanguageChrome.ink,
        Icons.edit_rounded,
      ),
    };
    return Container(
      constraints: const BoxConstraints(maxWidth: 360),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border, width: 1.4),
        boxShadow: const [
          BoxShadow(
            color: Color(0x242A241C),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: fg),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              key: const ValueKey('second-lang-tracing-feedback'),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _SideTone { outlined, tonal, primary }

/// 캔버스 좌우 사이드 컬럼의 세로형 도구 버튼(아이콘 위, 글자 아래).
class _SideToolButton extends StatelessWidget {
  const _SideToolButton({
    super.key,
    required this.icon,
    required this.label,
    required this.tone,
    required this.onPressed,
    this.compact = false,
    this.accent = SecondLanguageChrome.seal,
  });

  final IconData icon;
  final String label;
  final _SideTone tone;
  final VoidCallback? onPressed;
  final bool compact;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final Color bg;
    final Color fg;
    final Color border;
    if (!enabled) {
      bg = SecondLanguageChrome.disabledFill;
      fg = SecondLanguageChrome.disabledInk;
      border = SecondLanguageChrome.line;
    } else {
      switch (tone) {
        case _SideTone.primary:
          bg = accent;
          fg = Colors.white;
          border = accent;
        case _SideTone.tonal:
          bg = SecondLanguageChrome.paperDeep;
          fg = SecondLanguageChrome.ink;
          border = SecondLanguageChrome.line;
        case _SideTone.outlined:
          bg = SecondLanguageChrome.paperCard;
          fg = SecondLanguageChrome.ink;
          border = SecondLanguageChrome.ink.withValues(alpha: 0.5);
      }
    }
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onPressed,
          child: Container(
            constraints: BoxConstraints(minHeight: compact ? 46 : 60),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: border, width: 1.3),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: compact ? 20 : 22, color: fg),
                const SizedBox(height: 3),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: compact ? 11.5 : 12.5,
                    fontWeight: FontWeight.w800,
                    color: fg,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StrokeTracingPainter extends CustomPainter {
  _StrokeTracingPainter({
    required this.character,
    required this.guideStrokes,
    required this.userStrokes,
    required this.activeStroke,
    required this.retryStroke,
    required this.showGuide,
    required this.animationValue,
    required this.accentColor,
  });

  final String character;
  final List<StrokeGuide> guideStrokes;
  final List<List<Offset>> userStrokes;
  final List<Offset>? activeStroke;
  final List<Offset>? retryStroke;
  final bool showGuide;
  final double? animationValue;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    _paintGrid(canvas, size);
    if (showGuide) {
      _paintWatermarkChar(canvas, size);
      _paintGuideStrokes(canvas, size);
    }
    if (animationValue != null && guideStrokes.isNotEmpty) {
      _paintAnimatedOrder(canvas, size, animationValue!);
    }
    _paintUserStrokes(canvas, size);
  }

  void _paintGrid(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFFD6CEBF)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    const dash = 6.0;
    const gap = 5.0;
    final cx = size.width / 2;
    final cy = size.height / 2;
    for (double y = 8; y < size.height - 8; y += dash + gap) {
      canvas.drawLine(
        Offset(cx, y),
        Offset(cx, math.min(y + dash, size.height - 8)),
        gridPaint,
      );
    }
    for (double x = 8; x < size.width - 8; x += dash + gap) {
      canvas.drawLine(
        Offset(x, cy),
        Offset(math.min(x + dash, size.width - 8), cy),
        gridPaint,
      );
    }
  }

  void _paintWatermarkChar(Canvas canvas, Size size) {
    final painter = TextPainter(
      text: TextSpan(
        text: character,
        style: TextStyle(
          fontSize: size.shortestSide * 0.72,
          fontWeight: FontWeight.w500,
          color: const Color(0x222A241C),
          height: 1.0,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final offset = Offset(
      (size.width - painter.width) / 2,
      (size.height - painter.height) / 2,
    );
    painter.paint(canvas, offset);
  }

  void _paintGuideStrokes(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = accentColor.withValues(alpha: 0.30)
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (var i = 0; i < guideStrokes.length; i++) {
      final pts = guideStrokes[i].points;
      if (pts.length < 2) continue;
      final scaled = [
        for (final p in pts) Offset(p.dx * size.width, p.dy * size.height),
      ];
      final path = Path()..moveTo(scaled.first.dx, scaled.first.dy);
      for (var k = 1; k < scaled.length; k++) {
        path.lineTo(scaled[k].dx, scaled[k].dy);
      }
      canvas.drawPath(path, linePaint);

      _drawArrowHead(
        canvas,
        scaled[scaled.length - 2],
        scaled.last,
        accentColor.withValues(alpha: 0.55),
      );

      final start = scaled.first;
      canvas.drawCircle(
        start,
        9,
        Paint()..color = accentColor.withValues(alpha: 0.85),
      );
      final numPainter = TextPainter(
        text: TextSpan(
          text: '${i + 1}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      numPainter.paint(
        canvas,
        Offset(
          start.dx - numPainter.width / 2,
          start.dy - numPainter.height / 2,
        ),
      );
    }
  }

  void _paintAnimatedOrder(Canvas canvas, Size size, double progress) {
    final total = guideStrokes.length;
    final scaledProgress = progress * total;
    final animPaint = Paint()
      ..color = const Color(0xFFD97706)
      ..strokeWidth = 6.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (var i = 0; i < total; i++) {
      final localT = (scaledProgress - i).clamp(0.0, 1.0);
      if (localT <= 0) continue;
      final pts = guideStrokes[i].points;
      if (pts.length < 2) continue;
      final scaled = [
        for (final p in pts) Offset(p.dx * size.width, p.dy * size.height),
      ];
      _drawPartialPolyline(canvas, scaled, localT, animPaint);
    }
  }

  void _drawPartialPolyline(
    Canvas canvas,
    List<Offset> points,
    double t,
    Paint paint,
  ) {
    var totalLen = 0.0;
    final segLens = <double>[];
    for (var i = 1; i < points.length; i++) {
      final d = (points[i] - points[i - 1]).distance;
      segLens.add(d);
      totalLen += d;
    }
    if (totalLen <= 0) return;
    var remaining = totalLen * t;
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 0; i < segLens.length; i++) {
      final len = segLens[i];
      if (remaining >= len) {
        path.lineTo(points[i + 1].dx, points[i + 1].dy);
        remaining -= len;
      } else {
        final ratio = len == 0 ? 0.0 : remaining / len;
        final p = Offset.lerp(points[i], points[i + 1], ratio)!;
        path.lineTo(p.dx, p.dy);
        break;
      }
    }
    canvas.drawPath(path, paint);
  }

  void _drawArrowHead(Canvas canvas, Offset from, Offset to, Color color) {
    final angle = math.atan2(to.dy - from.dy, to.dx - from.dx);
    const arrowLen = 8.0;
    final p1 = Offset(
      to.dx - arrowLen * math.cos(angle - 0.5),
      to.dy - arrowLen * math.sin(angle - 0.5),
    );
    final p2 = Offset(
      to.dx - arrowLen * math.cos(angle + 0.5),
      to.dy - arrowLen * math.sin(angle + 0.5),
    );
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(to, p1, paint);
    canvas.drawLine(to, p2, paint);
  }

  void _paintUserStrokes(Canvas canvas, Size size) {
    final userPaint = Paint()
      ..color = const Color(0xFF1F2937)
      ..strokeWidth = 8.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    void drawOne(List<Offset> normalized, Paint paint) {
      if (normalized.length < 2) return;
      final pts = [
        for (final p in normalized)
          Offset(p.dx * size.width, p.dy * size.height),
      ];
      final path = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (var i = 1; i < pts.length; i++) {
        path.lineTo(pts[i].dx, pts[i].dy);
      }
      canvas.drawPath(path, paint);
    }

    for (final s in userStrokes) {
      drawOne(s, userPaint);
    }
    if (retryStroke case final retry?) {
      drawOne(retry, userPaint..color = const Color(0xFFAD403B));
      userPaint.color = const Color(0xFF1F2937);
    }
    if (activeStroke != null) {
      drawOne(activeStroke!, userPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _StrokeTracingPainter oldDelegate) => true;
}
