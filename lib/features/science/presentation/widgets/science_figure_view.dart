import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/content_download/content_download_policy.dart';
import 'package:morpheusmath/core/content_download/content_download_service.dart';
import 'package:morpheusmath/core/firebase/firebase_bootstrap.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';

const _figFill = Color(0xFF00695C);
const _figEdge = Color(0xFF80CBC4);
const _figText = Color(0xFFE0F2F1);

/// 이야기 칸 제목 줄 오른쪽 끝의 「그림1」「그림2」 버튼 줄. 그림이 없으면 아무것도 그리지 않는다.
/// [maxWidth]를 넘으면 가로로 밀어서 볼 수 있다(오른쪽 끝 기준).
class ScienceFigureButtons extends StatelessWidget {
  const ScienceFigureButtons({
    super.key,
    required this.figures,
    required this.maxWidth,
  });

  final List<ScienceFigure> figures;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    if (figures.isEmpty) return const SizedBox.shrink();
    final gap = scaledSpacing(context, 4);
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth < 60 ? 60 : maxWidth),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        reverse: true,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < figures.length; i++) ...[
              if (i > 0) SizedBox(width: gap),
              _FigureButton(
                label: '그림${i + 1}',
                onTap: () => showScienceFigureDialog(
                  context,
                  figures: figures,
                  index: i,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FigureButton extends StatelessWidget {
  const _FigureButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$label 크게 보기',
      excludeSemantics: true,
      child: Material(
        color: _figFill.withValues(alpha: 0.55),
        shape: StadiumBorder(
          side: BorderSide(color: _figEdge.withValues(alpha: 0.75)),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: Container(
            height: 28,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              label,
              maxLines: 1,
              style: TextStyle(
                color: _figText,
                fontWeight: FontWeight.w800,
                fontSize: scaledFont(context, 12),
                height: 1.0,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 그림을 크게 보여 주는 대화상자. 여러 장이면 앞뒤로 넘길 수 있다.
Future<void> showScienceFigureDialog(
  BuildContext context, {
  required List<ScienceFigure> figures,
  required int index,
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => _FigureDialog(figures: figures, initialIndex: index),
  );
}

class _FigureDialog extends StatefulWidget {
  const _FigureDialog({required this.figures, required this.initialIndex});

  final List<ScienceFigure> figures;
  final int initialIndex;

  @override
  State<_FigureDialog> createState() => _FigureDialogState();
}

class _FigureDialogState extends State<_FigureDialog> {
  late int _index = widget.initialIndex.clamp(0, widget.figures.length - 1);

  @override
  Widget build(BuildContext context) {
    final figure = widget.figures[_index];
    final many = widget.figures.length > 1;
    final hasNotes = figure.notes.isNotEmpty;
    final maxH = MediaQuery.sizeOf(context).height * (hasNotes ? 0.5 : 0.62);
    return Dialog(
      backgroundColor: const Color(0xFF1B2433),
      insetPadding: const EdgeInsets.all(12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFF8FA3C0)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  if (many)
                    IconButton(
                      tooltip: '앞 그림',
                      visualDensity: VisualDensity.compact,
                      onPressed: _index > 0
                          ? () => setState(() => _index--)
                          : null,
                      icon: const Icon(Icons.chevron_left),
                      color: Colors.white,
                    ),
                  Expanded(
                    child: Text(
                      many
                          ? '그림${_index + 1} / ${widget.figures.length}'
                          : '그림${_index + 1}',
                      textAlign: many ? TextAlign.center : TextAlign.start,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: scaledFont(context, 15),
                      ),
                    ),
                  ),
                  if (many)
                    IconButton(
                      tooltip: '다음 그림',
                      visualDensity: VisualDensity.compact,
                      onPressed: _index < widget.figures.length - 1
                          ? () => setState(() => _index++)
                          : null,
                      icon: const Icon(Icons.chevron_right),
                      color: Colors.white,
                    ),
                  IconButton(
                    tooltip: '닫기',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                    color: Colors.white,
                  ),
                ],
              ),
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxH),
                child: ScienceFigureViewer(figure: figure),
              ),
              if (figure.caption.trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  figure.caption,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _figText,
                    fontWeight: FontWeight.w600,
                    fontSize: scaledFont(context, 13),
                    height: 1.35,
                  ),
                ),
              ],
              if (hasNotes) ...[
                const SizedBox(height: 10),
                ScienceFigureNotes(notes: figure.notes),
              ],
              if (figure.takeaway.trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                ScienceFigureTakeaway(text: figure.takeaway),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// 그림 바로 아래 「그림 설명」 영역. 색·모양 표시와 이름, 한 줄 뜻을 줄마다 보여 준다.
/// 넓으면 두 칸으로 나란히 놓는다.
class ScienceFigureNotes extends StatelessWidget {
  const ScienceFigureNotes({super.key, required this.notes});

  final List<ScienceFigureNote> notes;

  static const _paper = Color(0xFFF3EFE6);

  @override
  Widget build(BuildContext context) {
    if (notes.isEmpty) return const SizedBox.shrink();
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white24),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '그림 설명',
              style: TextStyle(
                color: const Color(0xFFFFF59D),
                fontWeight: FontWeight.w800,
                fontSize: scaledFont(context, 12),
              ),
            ),
            const SizedBox(height: 6),
            LayoutBuilder(
              builder: (context, constraints) {
                final twoCols = constraints.maxWidth >= 560 && notes.length > 1;
                final colW = twoCols
                    ? (constraints.maxWidth - 16) / 2
                    : constraints.maxWidth;
                return Wrap(
                  spacing: 16,
                  runSpacing: 6,
                  children: [
                    for (final n in notes)
                      SizedBox(
                        width: colW,
                        child: _NoteRow(note: n),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// 「그림 설명」 바로 아래 강조 박스. 그림이 말해 주는 것을 한두 문장으로 정리한다.
class ScienceFigureTakeaway extends StatelessWidget {
  const ScienceFigureTakeaway({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFFFFF59D);
    return Semantics(
      label: '그림이 말해 주는 것. $text',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: accent.withValues(alpha: 0.7), width: 1.2),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(Icons.lightbulb_outline, size: 18, color: accent),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '그림이 말해 주는 것',
                      style: TextStyle(
                        color: accent,
                        fontWeight: FontWeight.w800,
                        fontSize: scaledFont(context, 12),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      text,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: scaledFont(context, 13.5),
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoteRow extends StatelessWidget {
  const _NoteRow({required this.note});

  final ScienceFigureNote note;

  static (IconData, double) _icon(ScienceFigureMark m) => switch (m) {
    ScienceFigureMark.coralDown => (Icons.arrow_downward, 16),
    ScienceFigureMark.tealUp => (Icons.arrow_upward, 16),
    ScienceFigureMark.goldArrow => (Icons.arrow_forward, 16),
    ScienceFigureMark.goldBox => (Icons.square_rounded, 14),
    ScienceFigureMark.goldLine => (Icons.more_horiz, 18),
    ScienceFigureMark.blueArrow => (Icons.swap_vert, 16),
    ScienceFigureMark.purpleDown => (Icons.arrow_downward, 16),
    ScienceFigureMark.coralDot => (Icons.circle, 11),
    ScienceFigureMark.blueDot => (Icons.circle, 11),
    ScienceFigureMark.orangeDot => (Icons.circle, 11),
    ScienceFigureMark.waterBox => (Icons.square_rounded, 14),
    ScienceFigureMark.saltBox => (Icons.square_rounded, 14),
    ScienceFigureMark.honeyBox => (Icons.square_rounded, 14),
    ScienceFigureMark.dashed => (Icons.circle_outlined, 15),
    ScienceFigureMark.inkBracket => (Icons.data_array, 16),
    ScienceFigureMark.object => (Icons.crop_square_rounded, 15),
  };

  @override
  Widget build(BuildContext context) {
    final (icon, size) = _icon(note.mark);
    return Semantics(
      label: '${note.label}. ${note.text}',
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 22,
            margin: const EdgeInsets.only(top: 1),
            decoration: const BoxDecoration(
              color: ScienceFigureNotes._paper,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: size, color: Color(note.mark.argb)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: note.label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  TextSpan(text: '  ${note.text}'),
                ],
              ),
              style: TextStyle(
                color: const Color(0xFFE0F2F1),
                fontWeight: FontWeight.w500,
                fontSize: scaledFont(context, 12.5),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// `FG-H1S2-02-MAP`(1600×3358)의 카드 경계. 칸 사이 빈 여백(약 32px)의 가운데다.
const scienceH1s2MapCardBoundaries = <double>[
  0.0,
  0.229,
  0.414,
  0.626,
  0.823,
  1.0,
];

/// `FG-IRDA-MAP`(1600×3710)의 카드 경계. 칸 사이 빈 여백(약 32px)의 가운데다.
const scienceIrdaMapCardBoundaries = <double>[
  0.0,
  0.1915,
  0.3538,
  0.5214,
  0.7106,
  1.0,
];
/// 앱에서 긴 전체 개념도를 가로 카드로 나눌 때 보여 줄 원본의 세로 구간.
///
/// Word/PDF 원본과 이미지 파일은 자르지 않는다. `-SUM` 함축 개념도는 한 장을
/// 그대로 쓰고, 긴 `-MAP` 개념도만 원본 좌표를 유지한 채 화면에서 잘라 본다.
List<Rect> scienceConceptMapCardSlices(ScienceFigure figure) {
  const whole = Rect.fromLTWH(0, 0, 1, 1);
  final source = '${figure.asset}|${figure.remotePath ?? ''}'.toUpperCase();
  if (source.contains('-SUM')) return const [whole];

  final isConceptMap =
      source.contains('-MAP') || figure.caption.contains('전체 개념도');
  if (!isConceptMap) return const [whole];

  // 제작 원본(1600×3358, 1600×3710)의 칸 사이 빈 여백 가운데에 맞춘 경계다.
  // 문장·그림·라벨은 원본 좌표 그대로이며 카드 경계에서만 Clip 된다.
  final boundaries = switch (source) {
    String s when s.contains('FG-H1S2-02-MAP') =>
      scienceH1s2MapCardBoundaries,
    String s when s.contains('FG-IRDA-MAP') => scienceIrdaMapCardBoundaries,
    _ => _equalConceptMapBoundaries(figure),
  };
  if (boundaries.length < 3) return const [whole];
  return [
    for (var i = 0; i < boundaries.length - 1; i++)
      Rect.fromLTRB(0, boundaries[i], 1, boundaries[i + 1]),
  ];
}

List<double> _equalConceptMapBoundaries(ScienceFigure figure) {
  final width = figure.canvasWidth;
  final height = figure.canvasHeight;
  if (width == null ||
      height == null ||
      width <= 0 ||
      height <= width * 1.35) {
    return const [0, 1];
  }
  final count = (height / (width * 0.55)).ceil().clamp(2, 6);
  return [for (var i = 0; i <= count; i++) i / count];
}

/// 이미지 에셋이 있으면 그림을, 없으면 「[그림 자리: 설명]」 카드를 보여 준다.
/// 일반 그림은 두 손가락으로 키울 수 있고, 긴 개념도는 좌우 카드로 넘긴다.
class ScienceFigureViewer extends StatefulWidget {
  const ScienceFigureViewer({super.key, required this.figure});

  final ScienceFigure figure;

  static const mat = Color(0xFF2F3A4C);

  @override
  State<ScienceFigureViewer> createState() => _ScienceFigureViewerState();
}

class _ScienceFigureViewerState extends State<ScienceFigureViewer> {
  var _cardIndex = 0;

  @override
  void didUpdateWidget(covariant ScienceFigureViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.figure, widget.figure)) _cardIndex = 0;
  }

  @override
  Widget build(BuildContext context) {
    final slices = scienceConceptMapCardSlices(widget.figure);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ScienceFigureViewer.mat,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF8FA3C0), width: 1.2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: slices.length == 1
            ? InteractiveViewer(
                minScale: 1,
                maxScale: 4,
                child: _FigureAsset(figure: widget.figure),
              )
            : AspectRatio(
                aspectRatio: 16 / 9,
                child: Column(
                  children: [
                    Expanded(
                      child: PageView.builder(
                        key: ValueKey('concept-map-${widget.figure.asset}'),
                        itemCount: slices.length,
                        onPageChanged: (index) =>
                            setState(() => _cardIndex = index),
                        itemBuilder: (context, index) => Semantics(
                          label: '개념도 카드 ${index + 1}/${slices.length}',
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: _ScienceConceptMapCard(
                              figure: widget.figure,
                              slice: slices[index],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 2, 8, 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.swipe_rounded,
                            size: 16,
                            color: Color(0xFFB0BEC5),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${_cardIndex + 1} / ${slices.length}  좌우로 넘겨 보기',
                            key: const ValueKey('science-concept-map-page'),
                            style: TextStyle(
                              color: _figText,
                              fontWeight: FontWeight.w700,
                              fontSize: scaledFont(context, 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _ScienceConceptMapCard extends StatelessWidget {
  const _ScienceConceptMapCard({required this.figure, required this.slice});

  final ScienceFigure figure;
  final Rect slice;

  @override
  Widget build(BuildContext context) {
    final canvasWidth = figure.canvasWidth;
    final canvasHeight = figure.canvasHeight;
    if (canvasWidth == null ||
        canvasHeight == null ||
        canvasWidth <= 0 ||
        canvasHeight <= 0) {
      return _FigureAsset(figure: figure);
    }
    return ClipRect(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final sliceWidth = canvasWidth * slice.width;
          final sliceHeight = canvasHeight * slice.height;
          final scale = math.min(
            constraints.maxWidth / sliceWidth,
            constraints.maxHeight / sliceHeight,
          );
          final fullWidth = canvasWidth * scale;
          final fullHeight = canvasHeight * scale;
          final visibleWidth = sliceWidth * scale;
          final visibleHeight = sliceHeight * scale;
          return Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned(
                left: (constraints.maxWidth - visibleWidth) / 2 -
                    slice.left * fullWidth,
                top: (constraints.maxHeight - visibleHeight) / 2 -
                    slice.top * fullHeight,
                width: fullWidth,
                height: fullHeight,
                child: _FigureAsset(figure: figure),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FigureAsset extends StatelessWidget {
  const _FigureAsset({required this.figure});

  final ScienceFigure figure;

  @override
  Widget build(BuildContext context) {
    final hasRemote = figure.remotePath?.trim().isNotEmpty == true;
    if (figure.asset.isEmpty && !hasRemote) {
      return ScienceFigurePlaceholderCard(placeholder: figure.placeholder);
    }
    final image = hasRemote
        ? _RemoteFigureImage(figure: figure)
        : _assetImage(figure);
    final width = figure.canvasWidth;
    final height = figure.canvasHeight;
    if (figure.labels.isEmpty ||
        width == null ||
        height == null ||
        height <= 0) {
      return image;
    }
    return AspectRatio(
      aspectRatio: width / height,
      child: LayoutBuilder(
        builder: (context, constraints) => Stack(
          fit: StackFit.expand,
          children: [
            image,
            for (final label in figure.labels)
              Positioned(
                left: constraints.maxWidth * label.x,
                top: constraints.maxHeight * label.y,
                child: FractionalTranslation(
                  translation: Offset(
                    switch (label.horizontalAlign) {
                      'left' => 0,
                      'right' => -1,
                      _ => -0.5,
                    },
                    switch (label.verticalAlign) {
                      'top' => 0,
                      'bottom' => -1,
                      _ => -0.5,
                    },
                  ),
                  child: Text(
                    label.text,
                    maxLines: 1,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(label.colorValue),
                      fontSize: constraints.maxHeight * label.size,
                      fontWeight: label.bold
                          ? FontWeight.w800
                          : FontWeight.w500,
                      height: 1,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static Widget _assetImage(ScienceFigure figure) => Image.asset(
    figure.asset,
    width: double.infinity,
    fit: BoxFit.contain,
    filterQuality: FilterQuality.medium,
    errorBuilder: (context, error, stackTrace) =>
        ScienceFigurePlaceholderCard(placeholder: figure.placeholder),
  );
}

/// 공개 과학 그림은 계정 기록·별 차감 없이 Storage 메타데이터의 sha256과
/// 크기를 확인한 뒤 공통 content_cache에 저장한다.
class _RemoteFigureImage extends StatefulWidget {
  const _RemoteFigureImage({required this.figure});

  final ScienceFigure figure;

  @override
  State<_RemoteFigureImage> createState() => _RemoteFigureImageState();
}

class _RemoteFigureImageState extends State<_RemoteFigureImage> {
  File? _file;
  var _loading = true;
  String? _error;

  late final ContentFile _content = ContentFile(
    fileId: widget.figure.remotePath!.split('/').last.split('.').first,
    ext: 'webp',
    remotePath: widget.figure.remotePath!,
    displayName: widget.figure.remotePath!.split('/').last,
    title: widget.figure.caption.isEmpty ? '과학 그림' : widget.figure.caption,
  );

  @override
  void initState() {
    super.initState();
    _readCache();
  }

  Future<void> _readCache() async {
    try {
      if (!FirebaseBootstrap.isReady) {
        if (mounted) setState(() => _loading = false);
        return;
      }
      final service = ContentDownloadService();
      final info = await service.serverInfo(_content);
      final cached = await service.cachedSha(
        _content,
        expectedSize: info.size,
      );
      final file = cached == info.sha
          ? await service.cachedFile(_content)
          : null;
      if (!mounted) return;
      setState(() {
        _file = file;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _download() async {
    if (!FirebaseBootstrap.isReady) {
      setState(() => _error = '서버에 연결할 수 없습니다.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final service = ContentDownloadService();
      final info = await service.serverInfo(_content);
      final cached = await service.cachedSha(_content, expectedSize: info.size);
      final file = cached == info.sha
          ? await service.cachedFile(_content)
          : await service.download(_content, sha: info.sha, size: info.size);
      if (!mounted) return;
      setState(() {
        _file = file;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = '그림을 받지 못했어요.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final file = _file;
    if (file != null) {
      return Image.file(
        file,
        width: double.infinity,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        errorBuilder: (context, error, stackTrace) =>
            ScienceFigurePlaceholderCard(
              placeholder: widget.figure.placeholder,
            ),
      );
    }
    return Stack(
      alignment: Alignment.center,
      children: [
        ScienceFigurePlaceholderCard(placeholder: widget.figure.placeholder),
        Positioned(
          bottom: 12,
          child: _loading
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : FilledButton.icon(
                  onPressed: _download,
                  icon: const Icon(Icons.download_rounded),
                  label: Text(_error ?? '그림 받기'),
                ),
        ),
      ],
    );
  }
}

class ScienceFigurePlaceholderCard extends StatelessWidget {
  const ScienceFigurePlaceholderCard({super.key, required this.placeholder});

  final String placeholder;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 140),
      padding: const EdgeInsets.all(14),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.image_outlined,
            color: _figEdge.withValues(alpha: 0.8),
            size: 30,
          ),
          const SizedBox(height: 8),
          Text(
            '[그림 자리: $placeholder]',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: const Color(0xFFE3EAF4),
              fontWeight: FontWeight.w600,
              fontSize: scaledFont(context, 13),
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
