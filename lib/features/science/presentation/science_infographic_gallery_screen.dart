import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/features/science/data/science_high1_json.dart';
import 'package:morpheusmath/features/science/data/science_middle1_json.dart';
import 'package:morpheusmath/features/science/domain/science_models.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_figure_view.dart';

enum ScienceGallerySubject { high1, middle1 }

/// 학습 선택 화면의 단원(zone)에서 '인포그래픽 모아보기'가 열 단원을 가리킨다.
class ScienceInfographicGalleryTarget {
  const ScienceInfographicGalleryTarget(this.subject, this.unitNo);

  final ScienceGallerySubject subject;
  final int unitNo;

  static final _zonePattern = RegExp(
    r'^(integrated-science2|middle1)-u0([1-7])$',
  );

  /// 고1 통합과학2(`integrated-science2-u01`~`u07`)와 중1 과학(`middle1-u01`~`u07`)만 있다.
  static ScienceInfographicGalleryTarget? fromZoneId(String zoneId) {
    final match = _zonePattern.firstMatch(zoneId);
    if (match == null) return null;
    return ScienceInfographicGalleryTarget(
      match.group(1) == 'middle1'
          ? ScienceGallerySubject.middle1
          : ScienceGallerySubject.high1,
      int.parse(match.group(2)!),
    );
  }

  Future<List<ScienceFigure>> loadFigures() => switch (subject) {
    ScienceGallerySubject.high1 => ScienceHigh1Json.figuresForUnit(unitNo),
    ScienceGallerySubject.middle1 => ScienceMiddle1Json.figuresForUnit(unitNo),
  };
}

Future<void> openScienceInfographicGallery(
  BuildContext context, {
  required String zoneId,
  required String zoneTitle,
}) async {
  final target = ScienceInfographicGalleryTarget.fromZoneId(zoneId);
  if (target == null) return;
  await Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) =>
          ScienceInfographicGalleryScreen(target: target, title: zoneTitle),
    ),
  );
}

/// 단원의 인포그래픽을 한곳에 모아 보는 화면. 문제 화면에는 풀이에 꼭 필요한
/// 그림만 나오므로, 나머지 그림은 여기서 훑어 보며 이해를 돕는다.
/// 그림을 누르면 기존 그림 보기 창(좌우로 넘기기·라벨 겹침)이 열린다.
class ScienceInfographicGalleryScreen extends StatefulWidget {
  const ScienceInfographicGalleryScreen({
    super.key,
    required this.target,
    required this.title,
    this.figuresLoader,
  });

  final ScienceInfographicGalleryTarget target;
  final String title;

  /// 테스트에서 목록을 바꿔 끼울 때만 쓴다.
  final Future<List<ScienceFigure>> Function()? figuresLoader;

  @override
  State<ScienceInfographicGalleryScreen> createState() =>
      _ScienceInfographicGalleryScreenState();
}

class _ScienceInfographicGalleryScreenState
    extends State<ScienceInfographicGalleryScreen> {
  late final Future<List<ScienceFigure>> _figures =
      (widget.figuresLoader ?? widget.target.loadFigures)();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const ValueKey('science-infographic-gallery'),
      backgroundColor: const Color(0xFF0B1B24),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B1B24),
        foregroundColor: Colors.white,
        title: Text(
          '인포그래픽 모아보기',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: scaledFont(context, 18),
          ),
        ),
      ),
      body: SafeArea(
        child: FutureBuilder<List<ScienceFigure>>(
          future: _figures,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return _Message(
                key: const ValueKey('science-gallery-error'),
                text: '인포그래픽을 불러오지 못했어요.\n잠시 뒤 다시 열어 주세요.',
              );
            }
            final figures = snapshot.data ?? const <ScienceFigure>[];
            if (figures.isEmpty) {
              return const _Message(
                key: ValueKey('science-gallery-empty'),
                text: '이 단원에는 모아 볼 인포그래픽이 아직 없어요.',
              );
            }
            return _GalleryBody(title: widget.title, figures: figures);
          },
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white70,
            fontSize: scaledFont(context, 15),
            fontWeight: FontWeight.w700,
            height: 1.4,
          ),
        ),
      ),
    );
  }
}

class _GalleryBody extends StatelessWidget {
  const _GalleryBody({required this.title, required this.figures});

  final String title;
  final List<ScienceFigure> figures;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            Text(
              title,
              style: TextStyle(
                color: const Color(0xFF80CBC4),
                fontWeight: FontWeight.w900,
                fontSize: scaledFont(context, 15),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '문제에서는 풀이에 꼭 필요한 그림만 보여 줘요. '
              '나머지 그림은 여기서 모아 보며 개념을 정리해 봐요. '
              '그림을 누르면 크게 보이고, 좌우로 넘길 수 있어요.',
              style: TextStyle(
                color: Colors.white70,
                fontSize: scaledFont(context, 13),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: ScienceFigureButtons(
                figures: figures,
                maxWidth: width - 32,
              ),
            ),
            const SizedBox(height: 10),
            for (var i = 0; i < figures.length; i++)
              _FigureCard(
                key: ValueKey('science-gallery-card-$i'),
                number: i + 1,
                figure: figures[i],
                onTap: () => showScienceFigureDialog(
                  context,
                  figures: figures,
                  index: i,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _FigureCard extends StatelessWidget {
  const _FigureCard({
    super.key,
    required this.number,
    required this.figure,
    required this.onTap,
  });

  final int number;
  final ScienceFigure figure;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = figure.caption.isNotEmpty
        ? figure.caption
        : figure.placeholder;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: const Color(0xFF00695C).withValues(alpha: 0.28),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: const Color(0xFF80CBC4).withValues(alpha: 0.5),
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Text(
                  '그림$number',
                  style: TextStyle(
                    color: const Color(0xFFE0F2F1),
                    fontWeight: FontWeight.w900,
                    fontSize: scaledFont(context, 13),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: scaledFont(context, 14),
                      height: 1.3,
                    ),
                  ),
                ),
                const Icon(
                  Icons.zoom_out_map,
                  color: Color(0xFF80CBC4),
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
