import 'package:flutter/material.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_models.dart';
import 'package:morpheusmath/features/staged_reading/presentation/philosophy_passage_speech.dart';

const _comicAssets = <String, String>{
  'SR-people-S1-01':
      'assets/images/staged_reading/elementary/stage1_webtoon/people_s1_01_two_paths.webp',
  'SR-arts-S1-01':
      'assets/images/staged_reading/elementary/stage1_webtoon/art_s1_01_red_umbrella.webp',
  'SR-social_science-S1-01':
      'assets/images/staged_reading/elementary/stage1_webtoon/social_science_s1_01_share_book.webp',
  'SR-science-S1-03':
      'assets/images/staged_reading/elementary/stage1_webtoon/science_s1_03_magnet.webp',
  'SR-science-S1-02':
      'assets/images/staged_reading/elementary/stage1_webtoon/science_s1_02_shadow.webp',
  'SR-science-S1-01':
      'assets/images/staged_reading/elementary/stage1_webtoon/science_s1_01_cold_cup.webp',
  'SR-philosophy-S1-01':
      'assets/images/staged_reading/elementary/stage1_webtoon/stage1_content_01_friends_feelings.webp',
  'SR-philosophy-S1-02':
      'assets/images/staged_reading/elementary/stage1_webtoon/stage1_content_02_helping_friend.webp',
  'SR-philosophy-S1-03':
      'assets/images/staged_reading/elementary/stage1_webtoon/stage1_content_03_shared_promise.webp',
  'SR-philosophy-S1-04':
      'assets/images/staged_reading/elementary/stage1_webtoon/stage1_content_04_different_views.webp',
  'SR-philosophy-S1-05':
      'assets/images/staged_reading/elementary/stage1_webtoon/stage1_content_05_wanting_more.webp',
  'SR-philosophy-S1-06':
      'assets/images/staged_reading/elementary/stage1_webtoon/stage1_content_06_when_angry.webp',
  'SR-philosophy-S1-07':
      'assets/images/staged_reading/elementary/stage1_webtoon/stage1_content_07_yesterday_today.webp',
  'SR-philosophy-S1-08':
      'assets/images/staged_reading/elementary/stage1_webtoon/stage1_content_08_what_plants_need.webp',
  'SR-philosophy-S1-09':
      'assets/images/staged_reading/elementary/stage1_webtoon/stage1_content_09_forgotten_promise.webp',
  'SR-philosophy-S1-10':
      'assets/images/staged_reading/elementary/stage1_webtoon/stage1_content_10_friends_reconcile.webp',
  'SR-philosophy-S1-11':
      'assets/images/staged_reading/elementary/stage1_webtoon/stage1_content_11_class_library.webp',
  'SR-philosophy-S1-12':
      'assets/images/staged_reading/elementary/stage1_webtoon/stage1_content_12_new_play_method.webp',
  'SR-philosophy-S2-01':
      'assets/images/staged_reading/elementary/stage2_webtoon/stage2_content_01_jokes_and_feelings.webp',
  'SR-philosophy-S2-02':
      'assets/images/staged_reading/elementary/stage2_webtoon/stage2_content_02_help_first.webp',
  'SR-philosophy-S2-03':
      'assets/images/staged_reading/elementary/stage2_webtoon/stage2_content_03_broken_promise.webp',
  'SR-philosophy-S2-04':
      'assets/images/staged_reading/elementary/stage2_webtoon/stage2_content_04_different_clouds.webp',
  'SR-philosophy-S2-05':
      'assets/images/staged_reading/elementary/stage2_webtoon/stage2_content_05_wants_and_needs.webp',
  'SR-philosophy-S2-06':
      'assets/images/staged_reading/elementary/stage2_webtoon/stage2_content_06_regretting_anger.webp',
  'SR-philosophy-S2-07':
      'assets/images/staged_reading/elementary/stage2_webtoon/stage2_content_07_effort_changes.webp',
  'SR-philosophy-S2-08':
      'assets/images/staged_reading/elementary/stage2_webtoon/stage2_content_08_test_result.webp',
  'SR-philosophy-S2-09':
      'assets/images/staged_reading/elementary/stage2_webtoon/stage2_content_09_good_action.webp',
  'SR-philosophy-S2-10':
      'assets/images/staged_reading/elementary/stage2_webtoon/stage2_content_10_after_apology.webp',
  'SR-philosophy-S2-11':
      'assets/images/staged_reading/elementary/stage2_webtoon/stage2_content_11_class_exhibition.webp',
  'SR-philosophy-S2-12':
      'assets/images/staged_reading/elementary/stage2_webtoon/stage2_content_12_old_and_new_methods.webp',
  'SR-philosophy-S3-01':
      'assets/images/staged_reading/elementary/stage3_webtoon/stage3_content_01_consideration.webp',
  'SR-philosophy-S3-02':
      'assets/images/staged_reading/elementary/stage3_webtoon/stage3_content_02_fairness.webp',
  'SR-philosophy-S3-03':
      'assets/images/staged_reading/elementary/stage3_webtoon/stage3_content_03_rules.webp',
  'SR-philosophy-S3-04':
      'assets/images/staged_reading/elementary/stage3_webtoon/stage3_content_04_different_views.webp',
  'SR-philosophy-S3-05':
      'assets/images/staged_reading/elementary/stage3_webtoon/stage3_content_05_desire.webp',
  'SR-philosophy-S3-06':
      'assets/images/staged_reading/elementary/stage3_webtoon/stage3_content_06_anger.webp',
  'SR-philosophy-S3-07':
      'assets/images/staged_reading/elementary/stage3_webtoon/stage3_content_07_change.webp',
  'SR-philosophy-S3-08':
      'assets/images/staged_reading/elementary/stage3_webtoon/stage3_content_08_many_causes.webp',
  'SR-philosophy-S3-09':
      'assets/images/staged_reading/elementary/stage3_webtoon/stage3_content_09_practice.webp',
  'SR-philosophy-S3-10':
      'assets/images/staged_reading/elementary/stage3_webtoon/stage3_content_10_conflict.webp',
  'SR-philosophy-S3-11':
      'assets/images/staged_reading/elementary/stage3_webtoon/stage3_content_11_cooperation.webp',
  'SR-philosophy-S3-12':
      'assets/images/staged_reading/elementary/stage3_webtoon/stage3_content_12_old_new_wisdom.webp',
};

/// 두 번째·세 번째·네 번째 컷으로 넘어가는 본문의 첫 구절.
/// TTS가 강조하는 실제 문장 위치와 비교하므로 음성 속도와 관계없이 맞춰 전환된다.
const _comicCuePhrases = <String, List<String>>{
  'SR-people-S1-01': ['비가 그친 날', '지우는 지도를 새로 그렸어요.', '다음 날 친구 하나가'],
  'SR-arts-S1-01': ['화면 한가운데에는 빨간 우산', '건우는 우산 아래 웅덩이', '수아는 그림이 포근하게'],
  'SR-social_science-S1-01': [
    '어제 유나는',
    '아이들은 책 옆에 이름을 쓰는 종이를 두었어요.',
    '새 그림책을 빌린 다온이가',
  ],
  'SR-science-S1-03': ['지우는 빨간 막대 자석의', '책상에 반짝이는 은박지도', '지우는 같은 자석을 은박지 가까이에'],
  'SR-science-S1-02': ['지우는 두꺼운 종이로', '지우는 손전등을 그대로 두었어요', '벽에서 별 그림자가 사라졌어요'],
  'SR-science-S1-01': ['조금 뒤, 컵 바깥에', '지우는 같은 모양의 컵에', '얼음물 컵에는 물방울이 더 많아졌어요'],
  'SR-philosophy-S1-01': ['강아지 귀가', '지우는 속상해서', '민수는 누군가'],
  'SR-philosophy-S1-02': ['그때 현우가', '서아는 현우에게', '현우가 고개를'],
  'SR-philosophy-S1-03': ['하준이는 책을 다 읽고', '하준이는 책상 위에', '그 뒤 하준이는'],
  'SR-philosophy-S1-04': ['다은이가 말했어요', '준호는 나무 아래', '두 사람은 잠시'],
  'SR-philosophy-S1-05': ['그런데도 가게에서', '그날 친구 수아가', '친구와 그림을'],
  'SR-philosophy-S1-06': ['그때 동생이', '그런데 동생이', '준호는 잠깐'],
  'SR-philosophy-S1-07': ['며칠 뒤', '다은이는 “어제와', '하고 웃었어요'],
  'SR-philosophy-S1-08': ['유나는 화분 두 개에', '유나는 첫 번째', '유나는 두 번째'],
  'SR-philosophy-S1-09': ['소라는 소풍을 가기 전날', '다음 날 소라는', '소라는 다음에는'],
  'SR-philosophy-S1-10': ['도윤이와 민지는', '두 사람은 자기', '민지는 공 던지기를'],
  'SR-philosophy-S1-11': ['우리 반은 교실 뒤에', '유나는 책을', '모두가 맡은'],
  'SR-philosophy-S1-12': ['그런데 줄이 짧아서', '예지는', '새 방법으로'],
  'SR-philosophy-S2-01': ['하지만 하린이는', '어느 날 선생님', '다음 날 준호는'],
  'SR-philosophy-S2-02': ['지민이는 잠깐 고민', '지민이는 민아에게', '그 뒤 지민이는'],
  'SR-philosophy-S2-03': ['우리 반은 금요일마다', '어느 날 태오는', '태오는 자신이'],
  'SR-philosophy-S2-04': ['그래서 구름을 분홍색', '민지는 같은 구름', '둘은 다시 창밖'],
  'SR-philosophy-S2-05': ['그때 동생이', '하린이는 집에 있는', '하린이는 공책을 내려놓고'],
  'SR-philosophy-S2-06': ['탑이 무너졌고', '세아의 얼굴을 보자', '준호는 잠시 숨을'],
  'SR-philosophy-S2-07': ['체육 선생님은', '수아는 집 앞에서', '일주일이 지나자'],
  'SR-philosophy-S2-08': ['다음 주에는', '시험 전날에는', '다음 받아쓰기에서'],
  'SR-philosophy-S2-09': ['평소에는 쓰레기를', '도서관에 도착한', '수업이 끝난 뒤'],
  'SR-philosophy-S2-10': ['그러나 현우는', '그러다 현우가', '현우는 별을 다시'],
  'SR-philosophy-S2-11': ['2학년 3반은', '전시회 전날', '다음 날 전시회는'],
  'SR-philosophy-S2-12': ['사서 선생님은', '아이들은 목록판에서', '그렇다고 서가를'],
  'SR-philosophy-S3-01': ['학급에서 책 읽기 모임을', '민지는 처음에는', '민지는 모임 장소를'],
  'SR-philosophy-S3-02': ['운동회 날', '그런데 달리기를', '준서는 지수가'],
  'SR-philosophy-S3-03': ['우리 반은 매주 금요일', '담임 선생님은', '아이들은 대출 순서를'],
  'SR-philosophy-S3-04': ['학교 운동장 한쪽에는', '그 말을 들은 현우는', '세 친구는 운동장'],
  'SR-philosophy-S3-05': ['나는 월요일 아침에', '집에 와서 엄마에게', '그날 저녁'],
  'SR-philosophy-S3-06': ['나는 쉬는 시간마다', '서아는 미안하다고', '다음 날 나는'],
  'SR-philosophy-S3-07': ['나는 책장 서랍을', '나는 처음에는', '엄마는 사진을'],
  'SR-philosophy-S3-08': ['우리 반은 교실 창가에', '상추는 다시 힘을', '그 말을 들은 친구가'],
  'SR-philosophy-S3-09': ['서윤이는 학교에서', '그때 뒤따라오던', '다음 날 서윤이는'],
  'SR-philosophy-S3-10': ['운동회 전날', '은지는 멀리서도', '우리는 가운데에는'],
  'SR-philosophy-S3-11': ['우리 동네 도서관에서는', '도서관 직원은', '책 잔치가 끝난 뒤'],
  'SR-philosophy-S3-12': ['비 오는 날', '도현이는 학교 게시판에', '우리는 우산의 색과'],
};

String? stagedReadingComicAsset(StagedReadingUnit unit) =>
    _comicAssets[unit.id];

int stagedReadingComicScene(
  StagedReadingUnit unit,
  PhilosophyPassageHighlight highlight,
) {
  if (highlight.source != 'story') return 3;
  if (highlight.paragraphIndex < 0 ||
      highlight.paragraphIndex >= unit.storyParagraphs.length) {
    return 0;
  }
  final fullText = unit.storyParagraphs.join('\n');
  var currentOffset = highlight.end;
  for (var i = 0; i < highlight.paragraphIndex; i++) {
    currentOffset += unit.storyParagraphs[i].length + 1;
  }
  var scene = 0;
  for (final phrase in _comicCuePhrases[unit.id] ?? const <String>[]) {
    final cueOffset = fullText.indexOf(phrase);
    if (cueOffset >= 0 && currentOffset >= cueOffset) scene++;
  }
  return scene.clamp(0, 3);
}

class StagedReadingNarratedComic extends StatefulWidget {
  const StagedReadingNarratedComic({
    super.key,
    required this.unit,
    this.fullScreen = false,
    this.sideControls,
  });

  final StagedReadingUnit unit;
  final bool fullScreen;
  final Widget? sideControls;

  @override
  State<StagedReadingNarratedComic> createState() =>
      _StagedReadingNarratedComicState();
}

class _StagedReadingNarratedComicState
    extends State<StagedReadingNarratedComic> {
  var _scene = 0;
  late String _caption;

  @override
  void initState() {
    super.initState();
    _caption = _initialCaption(widget.unit);
  }

  @override
  void didUpdateWidget(covariant StagedReadingNarratedComic oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.unit.id != widget.unit.id) {
      _scene = 0;
      _caption = _initialCaption(widget.unit);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final highlight = PhilosophyPassageSpeechHost.highlightOf(context);
    if (highlight != null) {
      if (highlight.source == 'story') {
        _scene = stagedReadingComicScene(widget.unit, highlight);
      } else if (highlight.source == 'explain') {
        _scene = 3;
      }
      _caption = _captionForHighlight(widget.unit, highlight) ?? _caption;
    }
  }

  static String _initialCaption(StagedReadingUnit unit) {
    return unit.storyParagraphs
        .firstWhere((text) => text.trim().isNotEmpty, orElse: () => unit.title)
        .trim();
  }

  static String? _captionForHighlight(
    StagedReadingUnit unit,
    PhilosophyPassageHighlight highlight,
  ) {
    final paragraphs = highlight.source == 'explain'
        ? unit.explainParagraphs
        : unit.storyParagraphs;
    if (highlight.paragraphIndex < 0 ||
        highlight.paragraphIndex >= paragraphs.length) {
      return null;
    }
    final paragraph = paragraphs[highlight.paragraphIndex];
    if (highlight.start < 0 ||
        highlight.end <= highlight.start ||
        highlight.end > paragraph.length) {
      return paragraph.trim();
    }
    return paragraph.substring(highlight.start, highlight.end).trim();
  }

  @override
  Widget build(BuildContext context) {
    final asset = stagedReadingComicAsset(widget.unit);
    if (asset == null) return const SizedBox.shrink();
    const alignments = [
      Alignment.topLeft,
      Alignment.topRight,
      Alignment.bottomLeft,
      Alignment.bottomRight,
    ];
    return Semantics(
      image: true,
      label: '${widget.unit.title} 4컷 만화, ${_scene + 1}번째 장면',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final height = widget.fullScreen && constraints.maxHeight.isFinite
              ? constraints.maxHeight
              : (constraints.maxWidth / 1.5).clamp(190.0, 320.0).toDouble();
          final controlsWidth = constraints.maxWidth < 720 ? 148.0 : 190.0;
          return SizedBox(
            height: height,
            child: ColoredBox(
              color: Colors.black,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _imagePane(asset, alignments)),
                        if (widget.sideControls != null)
                          SizedBox(
                            width: controlsWidth,
                            child: ColoredBox(
                              color: const Color(0xFF151C19),
                              child: widget.sideControls!,
                            ),
                          ),
                      ],
                    ),
                  ),
                  _captionPane(constraints.maxWidth),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _imagePane(String asset, List<Alignment> alignments) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 72),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            child: ClipRect(
              key: ValueKey('staged-reading-comic-${widget.unit.id}-$_scene'),
              child: Transform.scale(
                scale: 2,
                alignment: alignments[_scene],
                child: Image.asset(
                  asset,
                  alignment: Alignment.topLeft,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const ColoredBox(
                    color: Color(0xFFF4EFE6),
                    child: Center(child: Text('삽화를 불러오지 못했어요.')),
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 14,
          left: 8,
          child: Container(
            key: const ValueKey('staged-reading-comic-scene-label'),
            decoration: BoxDecoration(
              color: const Color(0xB8202A27),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Text(
                '장면\n${_scene + 1}/4',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _captionPane(double width) {
    return ColoredBox(
      key: const ValueKey('staged-reading-comic-caption-pane'),
      color: const Color(0xFF212A27),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        child: Row(
          children: [
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: Text(
                  _caption,
                  key: ValueKey(
                    'staged-reading-comic-caption-${widget.unit.id}-$_caption',
                  ),
                  textAlign: TextAlign.center,
                  maxLines: width < 720 ? 4 : 3,
                  overflow: TextOverflow.fade,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: width < 720 ? 17 : 22,
                    height: 1.4,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < 4; i++)
                  AnimatedContainer(
                    key: ValueKey('staged-reading-comic-dot-$i'),
                    duration: const Duration(milliseconds: 200),
                    width: i == _scene ? 18 : 7,
                    height: 7,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: i == _scene
                          ? const Color(0xFFFFC107)
                          : Colors.white54,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
