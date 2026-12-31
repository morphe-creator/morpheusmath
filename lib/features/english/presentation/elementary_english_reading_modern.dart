part of 'elementary_english_reading_screen.dart';

const _modernPaper = Color(0xfffbf7ee);
const _modernTeal = Color(0xff0e5a61);
const _modernMint = Color(0xffe5f5f1);
const _modernCoral = Color(0xffff714b);
const _modernBorder = Color(0xffe9e0d1);
const _modernMuted = Color(0xff708b98);
const _horongAsset = 'assets/images/elem_social/common/horong_avatar.webp';
const _questionKoAsset =
    '${_assetDirectory}elementary_reading_question_ko.json';

bool _wideReading(Size size) =>
    size.width >= 680 && size.width / size.height >= 1.25;

class ElementaryEnglishQuestion {
  const ElementaryEnglishQuestion({
    required this.prompt,
    required this.choices,
    required this.answerIndex,
    required this.feedback,
  });
  final String prompt, feedback;
  final List<String> choices;
  final int answerIndex;
  factory ElementaryEnglishQuestion.fromJson(Map<String, dynamic> j) {
    final prompt = (j['prompt'] as String).trim(),
        feedback = (j['feedback'] as String).trim();
    final c = List<String>.unmodifiable((j['choices'] as List).cast<String>());
    final a = j['answerIndex'] as int;
    if (prompt.isEmpty ||
        feedback.isEmpty ||
        c.length != 4 ||
        c.any((s) => s.trim().isEmpty) ||
        c.toSet().length != 4 ||
        a < 0 ||
        a >= 4)
      throw const FormatException('Invalid approved reading question');
    return ElementaryEnglishQuestion(
      prompt: prompt,
      choices: c,
      answerIndex: a,
      feedback: feedback,
    );
  }
}

class ElementaryEnglishExpression {
  const ElementaryEnglishExpression(this.en, this.ko);
  final String en, ko;
}

ElementaryEnglishLesson _parseExpandedLesson(Map<String, dynamic> j) {
  String str(String k) {
    final s = (j[k] as String).trim();
    if (s.isEmpty) throw FormatException('Empty $k');
    return s;
  }

  final id = str('episodeId'), grade = j['grade'] as int, theme = str('theme');
  if (grade < 1 ||
      grade > 6 ||
      !RegExp(r'^ER[1-6]-[DSC](0[1-9]|1[0-9]|20)$').hasMatch(id) ||
      !id.startsWith('ER$grade-') ||
      !{'일상', '사회', '과학'}.contains(theme)) {
    throw FormatException('Invalid expanded reading ID $id');
  }
  final script = (j['scriptLines'] as List).cast<Map<String, dynamic>>();
  final lines = List<String>.unmodifiable(
    script.map((e) => (e['fullEn'] as String).trim()),
  );
  final speakers = List<String>.unmodifiable(
    script.map((e) => (e['speaker'] as String).trim()),
  );
  final ko = List<String?>.unmodifiable(
    script.map((e) => e['fullKo'] as String?),
  );
  final qs = List<ElementaryEnglishQuestion>.unmodifiable(
    (j['questions'] as List).map(
      (e) => ElementaryEnglishQuestion.fromJson(e as Map<String, dynamic>),
    ),
  );
  final ex = List<ElementaryEnglishExpression>.unmodifiable(
    (j['keyExpressions'] as List).map(
      (e) => ElementaryEnglishExpression(e['en'] as String, e['ko'] as String),
    ),
  );
  final dedicatedImage = j['image'] as String?;
  final image = dedicatedImage ?? 'grade$grade.webp';
  // The coordinates must explicitly refer to the exact new asset. Shared
  // illustrations and unreviewed/missing coordinates are not playable.
  var hotspot = Rect.zero;
  final rawHotspot = j['hotspot'];
  if (dedicatedImage != null &&
      j['hotspotImage'] == dedicatedImage &&
      rawHotspot is List &&
      rawHotspot.length == 4 &&
      rawHotspot.every((e) => e is num)) {
    final v = rawHotspot.cast<num>().map((e) => e.toDouble()).toList();
    final candidate = Rect.fromLTWH(v[0], v[1], v[2], v[3]);
    if (validHorongiTarget(candidate)) hotspot = candidate;
  }
  if (!RegExp(
        r'^(assets/english_reading/)?[A-Za-z0-9_/-]+\.(webp|png|jpg)$',
      ).hasMatch(image) ||
      image.contains('..') ||
      lines.isEmpty ||
      lines.any((e) => e.isEmpty) ||
      speakers.any((e) => e.isEmpty) ||
      qs.length != (grade <= 2 ? 2 : 3))
    throw FormatException('Invalid expanded lesson $id');
  return ElementaryEnglishLesson(
    grade: grade,
    episodeId: id,
    title: str('title'),
    titleEn: str('titleEn'),
    theme: theme,
    vLevel: str('vLevel'),
    pLevel: str('pLevel'),
    image: image,
    scene: str('title'),
    hotspot: hotspot,
    hideSceneDuringQuiz: j['hideSceneDuringQuiz'] == true,
    audioLines: lines,
    scriptSpeakers: speakers,
    fullKo: ko,
    isNarrative: j['isNarrative'] == true,
    keyExpressions: ex,
    note: '영어 문장을 듣고 글에서 단서를 찾아보세요.',
    findLine: '',
    question: qs.first.prompt,
    choices: qs.first.choices,
    answer: qs.first.answerIndex,
    feedback: qs.first.feedback,
    questions: qs,
  );
}

String _readingImagePath(String image) =>
    image.startsWith('assets/') ? image : _assetDirectory + image;
String _heroImage(ElementaryEnglishLesson l) => l.id == 'E1-02'
    ? _assetDirectory + 'haru_recommend_milk_900x1200.webp'
    : _readingImagePath(l.image);
String _thumbnail(ElementaryEnglishLesson l) {
  final file = switch (l.id) {
    'ER2-D09' => 'haru_thumb_library_640x640.webp',
    'ER2-D14' => 'haru_thumb_fruit-shop_640x640.webp',
    'ER1-D14' => 'haru_thumb_rainy-umbrella_640x640.webp',
    _ => null,
  };
  return file == null ? _readingImagePath(l.image) : _assetDirectory + file;
}

Widget _picture(String path, {Alignment alignment = Alignment.center}) =>
    Image.asset(
      path,
      alignment: alignment,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => const ColoredBox(
        color: _modernMint,
        child: Center(child: Icon(Icons.image_outlined, color: _modernTeal)),
      ),
    );
Widget _surface({
  required Widget child,
  Color color = Colors.white,
  double radius = 14,
  Color border = _modernBorder,
}) => DecoratedBox(
  decoration: BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: border),
  ),
  child: child,
);
Widget _pill(
  String text, {
  Color color = _modernMint,
  Color ink = _modernTeal,
}) => DecoratedBox(
  decoration: BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(16),
  ),
  child: Padding(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    child: Text(
      text,
      maxLines: 1,
      style: TextStyle(color: ink, fontSize: 11, fontWeight: FontWeight.w800),
    ),
  ),
);
Widget _avatar(String name, {double radius = 13}) => name == '호롱이'
    ? CircleAvatar(
        radius: radius,
        backgroundColor: _modernMint,
        foregroundImage: const AssetImage(_horongAsset),
      )
    : CircleAvatar(
        radius: radius,
        backgroundColor: _modernMint,
        child: Text(
          name.isEmpty ? '?' : name.substring(0, 1),
          style: const TextStyle(
            color: _modernTeal,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
Widget _ft(
  String text, {
  double size = 14,
  Color color = _modernTeal,
  FontWeight weight = FontWeight.w700,
  int? maxLines,
}) => Text(
  text,
  style: TextStyle(
    color: color,
    fontSize: size,
    fontWeight: weight,
    height: 1.18,
  ),
  maxLines: maxLines,
  overflow: maxLines == null ? null : TextOverflow.ellipsis,
);
Widget _cta(
  String text,
  VoidCallback? onTap, {
  Key? key,
  Color color = _modernCoral,
}) => FilledButton(
  key: key,
  onPressed: onTap,
  style: FilledButton.styleFrom(
    backgroundColor: color,
    foregroundColor: Colors.white,
    disabledBackgroundColor: const Color(0xfff2b5a3),
    disabledForegroundColor: Colors.white,
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    minimumSize: const Size(0, 36),
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
  ),
  child: Text(
    text,
    textAlign: TextAlign.center,
    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
  ),
);
Widget _quiet(String text, VoidCallback? onTap, {Key? key}) => OutlinedButton(
  key: key,
  onPressed: onTap,
  style: OutlinedButton.styleFrom(
    foregroundColor: _modernTeal,
    side: const BorderSide(color: _modernBorder),
    backgroundColor: Colors.white,
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    minimumSize: const Size(0, 36),
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
  ),
  child: Text(
    text,
    textAlign: TextAlign.center,
    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
  ),
);

class _EnglishCatalogLand extends StatefulWidget {
  const _EnglishCatalogLand({
    required this.lessons,
    required this.onOpen,
    required this.isDone,
    required this.lastId,
  });
  final List<ElementaryEnglishLesson> lessons;
  final Future<void> Function(ElementaryEnglishLesson) onOpen;
  final bool Function(ElementaryEnglishLesson) isDone;
  final String? lastId;
  @override
  State<_EnglishCatalogLand> createState() => _EnglishCatalogLandState();
}

class _EnglishCatalogLandState extends State<_EnglishCatalogLand> {
  int _grade = 1, _revision = 0;
  String _theme = '일상', _query = '';
  @override
  void initState() {
    super.initState();
    final last = widget.lessons.where((e) => e.id == widget.lastId).firstOrNull;
    if (last != null) {
      _grade = last.grade;
      _theme = last.theme;
    }
  }

  List<ElementaryEnglishLesson> get _active => widget.lessons
      .where(
        (e) =>
            e.grade == _grade &&
            e.theme == _theme &&
            (_query.isEmpty ||
                (e.title + ' ' + (e.titleEn ?? '')).toLowerCase().contains(
                  _query.toLowerCase(),
                )),
      )
      .toList();
  ElementaryEnglishLesson? get _hero =>
      _active.where((e) => e.id == widget.lastId).firstOrNull ??
      _active.where((e) => e.id == 'E1-02').firstOrNull ??
      _active.where((e) => !widget.isDone(e)).firstOrNull ??
      _active.firstOrNull;
  double _progress(Iterable<ElementaryEnglishLesson> input) {
    final a = input.toList();
    return a.isEmpty ? 0 : a.where(widget.isDone).length / a.length;
  }

  void _search() async {
    final v = await showDialog<String>(
      context: context,
      builder: (c) {
        var value = _query;
        return AlertDialog(
          title: const Text('수업 검색'),
          content: TextFormField(
            initialValue: _query,
            autofocus: true,
            onChanged: (v) => value = v,
            onFieldSubmitted: (v) => Navigator.pop(c, v),
            decoration: const InputDecoration(hintText: '제목 또는 영어 제목'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, ''),
              child: const Text('초기화'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, value),
              child: const Text('검색'),
            ),
          ],
        );
      },
    );
    if (mounted && v != null)
      setState(() {
        _query = v;
        _revision++;
      });
  }

  Widget _animate(Widget child, int index) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      key: ValueKey('catalog-$_revision-$index'),
      duration: Duration(milliseconds: 390 + index.clamp(0, 4).toInt() * 50),
      curve: Curves.easeOutCubic,
      tween: Tween(begin: 0, end: 1),
      builder: (_, v, c) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, 8 * (1 - v)), child: c),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context), small = size.width < 875;
    final hero = _hero, active = _active;
    return ColoredBox(
      color: _modernPaper,
      child: Column(
        children: [
          SizedBox(
            height: size.height <= 430 ? 36 : 40,
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  tooltip: '뒤로',
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    color: _modernTeal,
                    size: 15,
                  ),
                ),
                const Icon(
                  Icons.menu_book_rounded,
                  color: _modernTeal,
                  size: 20,
                ),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text(
                    '초등 영어 독해 학습소',
                    style: TextStyle(
                      color: _modernTeal,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _search,
                  icon: const Icon(Icons.search, color: _modernTeal),
                  tooltip: '수업 검색',
                ),
                _pill('학습자 님 · 초$_grade'),
                const SizedBox(width: 12),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: small ? 78 : 84,
                    child: _surface(
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(left: 3, bottom: 4),
                              child: Text(
                                '학년',
                                style: TextStyle(
                                  color: _modernTeal,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            for (var g = 1; g <= 6; g++)
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: InkWell(
                                    key: ValueKey('english-reading-grade-$g'),
                                    borderRadius: BorderRadius.circular(9),
                                    onTap: () => setState(() {
                                      _grade = g;
                                      _theme = '일상';
                                      _query = '';
                                      _revision++;
                                    }),
                                    child: _surface(
                                      radius: 9,
                                      color: g == _grade
                                          ? Colors.white
                                          : _modernPaper,
                                      border: g == _grade
                                          ? const Color(0xffa2d8cd)
                                          : _modernBorder,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 5,
                                          vertical: 2,
                                        ),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Flexible(
                                                  child: _ft('초$g', size: 14),
                                                ),
                                                _ft(
                                                  (_progress(
                                                                widget.lessons
                                                                    .where(
                                                                      (e) =>
                                                                          e.grade ==
                                                                          g,
                                                                    ),
                                                              ) *
                                                              100)
                                                          .round()
                                                          .toString() +
                                                      '%',
                                                  size: 10,
                                                  color: _modernMuted,
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            LinearProgressIndicator(
                                              minHeight: 4,
                                              value: _progress(
                                                widget.lessons.where(
                                                  (e) => e.grade == g,
                                                ),
                                              ),
                                              color: const Color(0xff55ae9e),
                                              backgroundColor: _modernBorder,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: hero == null
                        ? _surface(child: const Center(child: Text('준비 중')))
                        : _animate(_recommend(hero, small), 0),
                  ),
                  const SizedBox(width: 7),
                  SizedBox(
                    width: small ? 292 : 312,
                    child: _surface(
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(child: _ft('테마로 살펴보기', size: 14)),
                                TextButton(
                                  onPressed: () => setState(() {
                                    _query = '';
                                    _theme = '일상';
                                    _revision++;
                                  }),
                                  style: TextButton.styleFrom(
                                    minimumSize: Size.zero,
                                    padding: const EdgeInsets.all(2),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: const Text(
                                    '전체보기 ›',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: _modernMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                for (final theme in const [
                                  '일상',
                                  '사회',
                                  '과학',
                                  '이야기',
                                ])
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 2,
                                      ),
                                      child: InkWell(
                                        key: ValueKey(
                                          'english-reading-theme-$theme',
                                        ),
                                        onTap: () => setState(() {
                                          _theme = theme;
                                          _query = '';
                                          _revision++;
                                        }),
                                        child: Container(
                                          height: 27,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: theme == _theme
                                                ? _modernTeal
                                                : _modernPaper,
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
                                            border: Border.all(
                                              color: _modernBorder,
                                            ),
                                          ),
                                          child: _ft(
                                            theme,
                                            size: 12,
                                            color: theme == _theme
                                                ? Colors.white
                                                : _modernTeal,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            if (_query.isNotEmpty) _ft('검색: $_query', size: 11),
                            Expanded(
                              child: active.isEmpty
                                  ? const Center(child: Text('준비 중'))
                                  : ListView.builder(
                                      key: ValueKey(
                                        'theme-$_grade-$_theme-$_revision',
                                      ),
                                      itemCount: active.length,
                                      itemBuilder: (_, i) => Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 5,
                                        ),
                                        child: _animate(
                                          _tile(active[i], hero),
                                          i + 1,
                                        ),
                                      ),
                                    ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                _ft(
                                  active
                                          .where(widget.isDone)
                                          .length
                                          .toString() +
                                      ' / ' +
                                      active.length.toString() +
                                      '편 완료',
                                  size: 10,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: LinearProgressIndicator(
                                    value: _progress(active),
                                    minHeight: 5,
                                    backgroundColor: _modernBorder,
                                    color: const Color(0xff55ae9e),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _recommend(ElementaryEnglishLesson l, bool small) {
    final expressions = l.keyExpressions.isEmpty
        ? l.audioLines
              .take(3)
              .map((e) => ElementaryEnglishExpression(e, ''))
              .toList()
        : l.keyExpressions.take(3).toList();
    return _surface(
      child: Padding(
        padding: const EdgeInsets.all(9),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.circle, size: 7, color: _modernCoral),
                const SizedBox(width: 5),
                Expanded(child: _ft('오늘의 추천', size: 14)),
                _ft('매일 10분 · 짧은 지문', size: 10, color: _modernMuted),
              ],
            ),
            const SizedBox(height: 7),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 44,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: _picture(
                            _heroImage(l),
                            alignment: Alignment.topCenter,
                          ),
                        ),
                        Positioned(
                          left: 5,
                          bottom: 5,
                          child: _pill(
                            l.id == 'E1-02' ? '추천 이미지' : '임시 이미지',
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 56,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          spacing: 3,
                          runSpacing: 2,
                          children: [
                            _pill(
                              '초' + l.grade.toString(),
                              color: const Color(0xffffede3),
                              ink: _modernCoral,
                            ),
                            _pill(l.theme),
                            _pill(l.displayVLevel),
                            _pill(l.displayPLevel),
                          ],
                        ),
                        const SizedBox(height: 5),
                        _ft(
                          l.title,
                          size: small ? 16 : 18,
                          weight: FontWeight.w900,
                        ),
                        if (l.titleEn != null)
                          _ft(
                            l.titleEn!,
                            size: 10,
                            color: _modernMuted,
                            weight: FontWeight.w500,
                          ),
                        const SizedBox(height: 5),
                        _surface(
                          color: _modernPaper,
                          radius: 8,
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: _ft(
                              l.audioLines.first,
                              size: 12,
                              weight: FontWeight.w800,
                              maxLines: 3,
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Flexible(
                          fit: FlexFit.loose,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxHeight: small ? 104 : 112,
                            ),
                            child: _surface(
                              color: const Color(0xfff6fbfa),
                              radius: 8,
                              border: const Color(0xffa4dbd0),
                              child: Padding(
                                padding: const EdgeInsets.all(6),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _ft('이 편에서 배우는 표현', size: 10),
                                    const SizedBox(height: 3),
                                    for (final e in expressions)
                                      Expanded(
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                e.en,
                                                style: const TextStyle(
                                                  color: _modernTeal,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            if (e.ko.isNotEmpty)
                                              Flexible(
                                                child: Text(
                                                  e.ko,
                                                  style: const TextStyle(
                                                    color: _modernMuted,
                                                    fontSize: 10,
                                                  ),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  textAlign: TextAlign.right,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        _ft(
                          '학습 진도 · ' + (widget.isDone(l) ? '완료' : '학습 전'),
                          size: 10,
                        ),
                        LinearProgressIndicator(
                          value: widget.isDone(l) ? 1 : 0,
                          minHeight: 4,
                          color: _modernCoral,
                          backgroundColor: _modernBorder,
                        ),
                        const SizedBox(height: 4),
                        _ft(
                          '표현 ' +
                              expressions.length.toString() +
                              '개 · 문제 ' +
                              l.allQuestions.length.toString() +
                              '문항',
                          size: 10,
                          color: _modernMuted,
                        ),
                        const SizedBox(height: 4),
                        _cta(
                          widget.lastId == l.id ? '이어 하기 →' : '학습 시작 →',
                          () => widget.onOpen(l),
                          key: const ValueKey('english-reading-recommend'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile(ElementaryEnglishLesson l, ElementaryEnglishLesson? hero) {
    final recommended = l.id == hero?.id,
        done = widget.isDone(l),
        resume = l.id == widget.lastId;
    return InkWell(
      key: ValueKey('english-reading-episode-' + l.id),
      onTap: () => widget.onOpen(l),
      borderRadius: BorderRadius.circular(12),
      child: _surface(
        color: recommended ? const Color(0xfffff4eb) : Colors.white,
        border: recommended ? const Color(0xffffbda4) : _modernBorder,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Row(
            children: [
              SizedBox(
                width: 58,
                height: 58,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: _picture(_thumbnail(l)),
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _ft(l.title, size: 13),
                    if (l.titleEn != null)
                      _ft(
                        l.titleEn!,
                        size: 11,
                        color: _modernMuted,
                        weight: FontWeight.w500,
                      ),
                    const SizedBox(height: 2),
                    Wrap(
                      spacing: 3,
                      runSpacing: 2,
                      children: [
                        _ft(l.theme, size: 10, color: _modernMuted),
                        _pill(l.displayVLevel),
                        _pill(l.displayPLevel),
                      ],
                    ),
                  ],
                ),
              ),
              if (done)
                _pill('✓ 완료')
              else if (resume)
                _pill('이어 하기', color: const Color(0xffffedca))
              else if (recommended)
                _pill('추천', color: const Color(0xffffe6d9), ink: _modernCoral),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModernReadingLesson extends StatefulWidget {
  const _ModernReadingLesson({
    required this.lesson,
    required this.speak,
    required this.speakKorean,
    required this.speakAtRate,
    this.speakRole,
    required this.speakKoreanAtRate,
    required this.stopSpeaking,
    required this.correctSound,
    required this.onCompleted,
  });
  final ElementaryEnglishLesson lesson;
  final Future<void> Function(String) speak, speakKorean;
  final _RateSpeech speakAtRate, speakKoreanAtRate;
  final _RoleSpeech? speakRole;
  final Future<void> Function() stopSpeaking, correctSound;
  final VoidCallback onCompleted;
  @override
  State<_ModernReadingLesson> createState() => _ModernReadingLessonState();
}

class _ModernReadingLessonState extends State<_ModernReadingLesson>
    with WidgetsBindingObserver {
  int _step = 1, _question = 0, _page = 0, _token = 0;
  double _speed = 1.0;
  Future<void> _pendingStop = Future<void>.value();
  int? _selected, _spoken;
  bool _confirmed = false,
      _done = false,
      _playing = false,
      _error = false,
      _wrong = false;
  ElementaryEnglishLesson get l => widget.lesson;
  List<ElementaryEnglishQuestion> get qs => l.allQuestions;
  ElementaryEnglishQuestion get q => qs[_question];
  static const _ps = 3;
  int get _pages => (l.audioLines.length + _ps - 1) ~/ _ps;
  bool get _hasMeaning => l.fullKo.any((e) => e != null && e.trim().isNotEmpty);

  /// Korean readings of the English questions, keyed by episode ID.
  static Map<String, List<String>>? _questionKoCache;
  Map<String, List<String>> _questionKo = _questionKoCache ?? const {};

  Future<void> _loadQuestionKo() async {
    if (_questionKoCache != null) return;
    try {
      final raw = await DefaultAssetBundle.of(
        context,
      ).loadString(_questionKoAsset);
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final parsed = <String, List<String>>{
        for (final e in decoded.entries)
          e.key: List<String>.unmodifiable((e.value as List).cast<String>()),
      };
      _questionKoCache = parsed;
      if (mounted) setState(() => _questionKo = parsed);
    } catch (_) {
      // The English question stays readable even if the readings are missing.
    }
  }

  /// Natural Korean reading of the current question, or null when the
  /// question is already Korean (reviewed preview lessons) or unavailable.
  String? get _promptKo {
    if (RegExp(r'[가-힣]').hasMatch(q.prompt)) return null;
    final list = _questionKo[l.id];
    if (list == null || _question >= list.length) return null;
    final text = list[_question].trim();
    return text.isEmpty ? null : text;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    unawaited(_loadQuestionKo());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _token++;
    if (_playing) unawaited(widget.stopSpeaking().catchError((_) {}));
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _playing) _cancel();
  }

  void _cancel() {
    _token++;
    setState(() {
      _playing = false;
      _spoken = null;
    });
    _pendingStop = widget.stopSpeaking().catchError((_) {});
  }

  void _changeSpeed(double speed) {
    if (_playing) _cancel();
    setState(() => _speed = speed);
  }

  Future<void> _play(
    Iterable<int> indices, {
    bool korean = false,
    bool bilingual = false,
  }) async {
    if (_playing) {
      _cancel();
      return;
    }
    final token = ++_token;
    setState(() {
      _playing = true;
      _error = false;
    });
    final rate = 0.45 * _speed;
    bool active() => mounted && token == _token;
    try {
      await _pendingStop;
      for (final i in indices) {
        if (!active()) break;
        final text = korean ? _meaningAt(l, i) : l.audioLines[i];
        if (text == null || text.isEmpty) continue;
        setState(() {
          _spoken = i;
          _page = i ~/ _ps;
          if (_step == 1) _step = 2;
        });
        final role = _roleAt(l,i);
        if (korean) {
          if(widget.speakRole!=null){
            await widget.speakRole!(text,rate,active,role,true);
          } else {
            await widget.speakKoreanAtRate(text, rate, active);
          }
        } else {
          if(widget.speakRole!=null){
            await widget.speakRole!(text,rate,active,role,false);
          } else {
            await widget.speakAtRate(text, rate, active);
          }
          if (!active()) break;
          final ko = _meaningAt(l, i);
          if (bilingual && ko != null && ko.isNotEmpty) {
            if(widget.speakRole!=null){
              await widget.speakRole!(ko,rate,active,role,true);
            } else {
              await widget.speakKoreanAtRate(ko, rate, active);
            }
          }
        }
      }
    } catch (_) {
      if (mounted && token == _token) setState(() => _error = true);
    } finally {
      if (mounted && token == _token)
        setState(() {
          _playing = false;
          _spoken = null;
        });
    }
  }

  void _go(int s) {
    if (_playing) _cancel();
    setState(() => _step = s);
  }

  void _confirm() {
    if (_selected == null || _done) return;
    if (_confirmed) {
      if (_question + 1 == qs.length) {
        setState(() => _done = true);
        if (l.transfer == null) widget.onCompleted();
      } else {
        setState(() {
          _question++;
          _selected = null;
          _confirmed = false;
          _wrong = false;
        });
      }
      return;
    }
    if (_selected == q.answerIndex) {
      if (_playing) _cancel();
      setState(() {
        _confirmed = true;
        _wrong = false;
      });
      unawaited(widget.correctSound().catchError((_) {}));
    } else {
      setState(() => _wrong = true);
    }
  }

  void _transfer() {
    final exercise = l.transfer;
    if (exercise == null) {
      Navigator.of(context).maybePop();
      return;
    }
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (c) => Theme(
          data: _readingPaperTheme(Theme.of(c)),
          child: ReadingTransferScreen(
            exercise: exercise,
            speak: widget.speak,
            stopSpeaking: widget.stopSpeaking,
            correctSound: widget.correctSound,
            onCompleted: widget.onCompleted,
          ),
        ),
      ),
    );
  }

  Widget _header(bool narrow, double height) => SizedBox(
    height: height,
    child: Row(
      children: [
        IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          tooltip: '뒤로',
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: _modernTeal,
            size: 15,
          ),
        ),
        _pill('초' + l.grade.toString(), color: _modernCoral, ink: Colors.white),
        const SizedBox(width: 5),
        Expanded(
          child: _ft(l.title, size: 14, weight: FontWeight.w900, maxLines: 1),
        ),
        if (!narrow)
          for (final (i, name) in const [(1, '시작하기 전에'), (2, '대본'), (3, '문제')])
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: InkWell(
                onTap: () => _go(i),
                key: ValueKey('english-reading-step-$i'),
                child: _pill(
                  (_step > i ? '✓' : i.toString()) + ' ' + name,
                  color: _step == i ? _modernTeal : _modernPaper,
                  ink: _step == i ? Colors.white : _modernMuted,
                ),
              ),
            ),
        if (!narrow) _pill(l.displayVLevel + ' · ' + l.displayPLevel),
        _readingSpeedButton(_speed, _changeSpeed),
        const SizedBox(width: 6),
      ],
    ),
  );
  Widget _scene() {
    // Decorative illustrations can disclose an answer; keep the passage
    // itself available, and restore the picture only after the whole quiz.
    if (l.hideSceneDuringQuiz && _step == 3 && !_done) {
      return _surface(
        radius: 14,
        child: Padding(
          key: const ValueKey('english-reading-decorative-scene-hidden'),
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ft('본문 다시 읽기', size: 14, weight: FontWeight.w900),
              const SizedBox(height: 4),
              _ft('그림은 문제를 모두 푼 뒤에 다시 볼 수 있어요.',
                  size: 11, color: _modernMuted),
              const SizedBox(height: 5),
              Expanded(
                child: SingleChildScrollView(
                  child: Text(l.audioLines.join('\n'),
                      style: const TextStyle(fontSize: 14, height: 1.45)),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return _surface(
    radius: 14,
    child: Stack(
      fit: StackFit.expand,
      children: [
        if (validHorongiTarget(l.hotspot))
          HorongiFindPanel(
            asset: _readingImagePath(l.image),
            target: l.hotspot,
            sceneLabel: l.scene,
            findLine: l.findLine,
            correctSound: widget.correctSound,
            compact: true,
          )
        else ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: _picture(_readingImagePath(l.image)),
          ),
          if (l.isExpanded && l.image == 'grade${l.grade}.webp')
            Positioned(
              top: 7,
              right: 7,
              child: _pill('임시 장면', color: Colors.white),
            ),
        ],
        if (_step == 3)
          Positioned(
            top: 12,
            left: 0,
            right: 0,
            child: Center(
              child: Semantics(
                label: '문제 생각하기',
                child: SizedBox(
                  key: const ValueKey('english-reading-question-bubble'),
                  width: 62,
                  height: 48,
                  child: Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      Positioned(
                        bottom: 2,
                        child: Transform.rotate(
                          angle: 0.785398,
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(
                                color: const Color(0xffa4dbd0),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Container(
                        width: 60,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(color: const Color(0xffa4dbd0)),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x22305c57),
                              blurRadius: 5,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Text(
                          '?',
                          style: TextStyle(
                            color: _modernCoral,
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        // Script step has no bubble or Korean translation because source fields are absent.
      ],
    ),
  );
  }
  Widget _guide(String message, {String title = '호롱이'}) => _surface(
    color: const Color(0xfff2faf6),
    radius: 12,
    border: const Color(0xffa2d8cd),
    child: Padding(
      padding: const EdgeInsets.all(7),
      child: Row(
        children: [
          _avatar('호롱이', radius: 16),
          const SizedBox(width: 7),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ft(title, size: 11, weight: FontWeight.w900),
                Flexible(
                  child: Text(
                    message,
                    style: const TextStyle(
                      color: _modernTeal,
                      fontSize: 12,
                      height: 1.24,
                    ),
                    maxLines: 5,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
  Widget _script() => Column(
    key: const ValueKey('english-reading-script-pane'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SizedBox(
        height: 44,
        child: _guide(
          _error ? '재생할 수 없어요. 글을 읽고 계속해요.' : '영어 문장을 듣고 글에서 단서를 찾아보세요.',
        ),
      ),
      const SizedBox(height: 6),
      Expanded(
        child: _surface(
          child: Padding(
            padding: const EdgeInsets.all(7),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: _ft('대본 · 문장 듣기', size: 13)),
                    if (_pages > 1) ...[
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 24,
                          minHeight: 24,
                        ),
                        iconSize: 15,
                        icon: const Icon(
                          Icons.chevron_left,
                          color: _modernTeal,
                        ),
                        tooltip: '이전 문장 페이지',
                        onPressed: _page == 0
                            ? null
                            : () {
                                if (_playing) _cancel();
                                setState(() => _page--);
                              },
                      ),
                      _ft(
                        (_page + 1).toString() + ' / ' + _pages.toString(),
                        size: 10,
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 24,
                          minHeight: 24,
                        ),
                        iconSize: 15,
                        icon: const Icon(
                          Icons.chevron_right,
                          color: _modernTeal,
                        ),
                        tooltip: '다음 문장 페이지',
                        onPressed: _page + 1 >= _pages
                            ? null
                            : () {
                                if (_playing) _cancel();
                                setState(() => _page++);
                              },
                      ),
                    ] else
                      _ft('원어민 음성', size: 10, color: _modernMuted),
                  ],
                ),
                const SizedBox(height: 4),
                for (
                  int i = _page * _ps;
                  i < l.audioLines.length && i < (_page + 1) * _ps;
                  i++
                )
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: _surface(
                        color: _spoken == i
                            ? _modernMint
                            : const Color(0xfffaf8f4),
                        border: _spoken == i
                            ? const Color(0xffa2d8cd)
                            : _modernBorder,
                        radius: 9,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                key: ValueKey('english-reading-speaker-$i'),
                                width: 96,
                                child: Row(
                                  children: [
                                    if (l.scriptSpeakers.isNotEmpty &&
                                        l.scriptSpeakers[i] != '내레이션') ...[
                                      _avatar(l.scriptSpeakers[i], radius: 12),
                                      const SizedBox(width: 4),
                                    ],
                                    Expanded(
                                      child: _ft(
                                        l.scriptSpeakers.isEmpty
                                            ? '내레이션'
                                            : l.scriptSpeakers[i],
                                        size: 10,
                                        maxLines: 2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Flexible(
                                      child: LayoutBuilder(
                                        builder: (context, bounds) {
                                          var size = 15.0;
                                          TextStyle style() => TextStyle(
                                            color: _modernTeal,
                                            fontSize: size,
                                            fontWeight: FontWeight.w700,
                                            height: 1.18,
                                          );
                                          final painter = TextPainter(
                                            textDirection: Directionality.of(
                                              context,
                                            ),
                                            textScaler: MediaQuery.textScalerOf(
                                              context,
                                            ),
                                          );
                                          while (size > 10) {
                                            painter.text = TextSpan(
                                              text: l.audioLines[i],
                                              style: style(),
                                            );
                                            painter.layout(
                                              maxWidth: bounds.maxWidth,
                                            );
                                            if (painter.height <=
                                                bounds.maxHeight)
                                              break;
                                            size -= .5;
                                          }
                                          // Re-measure at the final font size; never clip long lines.
                                          painter.text = TextSpan(
                                            text: l.audioLines[i],
                                            style: style(),
                                          );
                                          painter.layout(
                                            maxWidth: bounds.maxWidth,
                                          );
                                          final needsScroll =
                                              painter.height > bounds.maxHeight;
                                          painter.dispose();
                                          final line = Text(
                                            l.audioLines[i],
                                            key: ValueKey(
                                              'english-reading-line-$i',
                                            ),
                                            style: style(),
                                          );
                                          return needsScroll
                                              ? SingleChildScrollView(
                                                  child: line,
                                                )
                                              : line;
                                        },
                                      ),
                                    ),
                                    if (i < l.fullKo.length &&
                                        l.fullKo[i] != null)
                                      Flexible(
                                        child: SingleChildScrollView(
                                          child: Text(
                                            l.fullKo[i]!,
                                            style: const TextStyle(
                                              color: _modernMuted,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              IconButton(
                                key: ValueKey('english-reading-listen-$i'),
                                tooltip: '문장 듣기',
                                onPressed: () => _play([i]),
                                icon: Icon(
                                  _spoken == i
                                      ? Icons.stop_circle
                                      : Icons.play_circle,
                                  color: _modernTeal,
                                  size: 27,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ],
  );
  Future<void> _openSpeech() async {
    if (l.speakingPrompt == null || _confirmed || _done) return;
    if (_playing) _cancel();
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(12),
            child: ElementaryReadingSpeaking(
              prompt: l.speakingPrompt!,
              accepted: l.speakingAnswers,
              onCorrect: () => Navigator.of(dialogContext).pop(true),
              onClose: () => Navigator.of(dialogContext).pop(false),
            ),
          ),
        ),
      ),
    );
    if (mounted && result == true) {
      setState(() => _selected = q.answerIndex);
      _confirm();
    }
  }

  /// The English question with its Korean reading, in a clear yellow box.
  Widget _questionBox() {
    final ko = _promptKo;
    return DecoratedBox(
      key: const ValueKey('english-reading-question-box'),
      decoration: BoxDecoration(
        color: const Color(0xfffff3b0),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xffe0b323), width: 1.8),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              q.prompt,
              key: const ValueKey('english-reading-question-prompt'),
              style: const TextStyle(
                color: Color(0xff2f2a1c),
                fontSize: 19,
                fontWeight: FontWeight.w900,
                height: 1.25,
              ),
            ),
            if (ko != null) ...[
              const SizedBox(height: 4),
              Text(
                ko,
                key: const ValueKey('english-reading-question-ko'),
                style: const TextStyle(
                  color: Color(0xff6b5314),
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Horongi's advice or explanation as a small, calm side note, so it is
  /// never mistaken for the question itself.
  Widget _quietNote(String message, {required String title}) => DecoratedBox(
    key: const ValueKey('english-reading-horongi-note'),
    decoration: BoxDecoration(
      color: const Color(0xfff6f7f5),
      borderRadius: BorderRadius.circular(9),
      border: Border.all(color: const Color(0xffe3e1d8)),
    ),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(7, 5, 9, 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _avatar('호롱이', radius: 10),
          const SizedBox(width: 6),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: _modernMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
                Text(
                  message,
                  key: const ValueKey('english-reading-horongi-note-text'),
                  style: const TextStyle(
                    color: Color(0xff4d6270),
                    fontSize: 11.5,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _quiz() {
    final correct = _confirmed || _done;
    final hint = correct
        ? q.feedback
        : _wrong
        ? '글 속 단서를 다시 읽고 다른 보기를 비교해 보세요.'
        : '대본에서 들은 표현을 떠올려 알맞은 보기를 골라 보세요.';
    return _surface(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          key: const ValueKey('english-reading-question-pane'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _pill(
                  '문제 ' +
                      (_question + 1).toString() +
                      ' / ' +
                      qs.length.toString(),
                  color: _modernTeal,
                  ink: Colors.white,
                ),
                const Spacer(),
                if (l.speakingPrompt != null && !correct)
                  IconButton(
                    key: const ValueKey('english-reading-open-speech'),
                    tooltip: '영어로 말해보기 (선택)',
                    icon: const Icon(
                      Icons.mic_none,
                      size: 20,
                      color: _modernTeal,
                    ),
                    onPressed: _openSpeech,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 24,
                    ),
                  ),
                _pill(
                  '내용 이해 · ' + q.choices.length.toString() + '지선다',
                  color: const Color(0xffffede3),
                  ink: _modernCoral,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Expanded(
              child: SingleChildScrollView(
                key: const ValueKey('english-reading-question-scroll'),
                primary: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _questionBox(),
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: _quietNote(
                        hint,
                        title: correct
                            ? '호롱이의 해설'
                            : _wrong
                            ? '호롱이의 힌트'
                            : '호롱이의 조언',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 5),
            for (int row = 0; row < (q.choices.length + 1) ~/ 2; row++)
              SizedBox(
                height: MediaQuery.sizeOf(context).width < 875 ? 40 : 42,
                child: Row(
                  children: [
                    for (int col = 0; col < 2; col++)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(2),
                          child: row * 2 + col >= q.choices.length
                              ? const SizedBox()
                              : _option(row * 2 + col),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _option(int i) {
    final active = i == _selected;
    return InkWell(
      key: ValueKey('english-reading-answer-$i'),
      onTap: _confirmed || _done
          ? null
          : () => setState(() {
              _selected = i;
              _wrong = false;
            }),
      borderRadius: BorderRadius.circular(9),
      child: _surface(
        radius: 9,
        color: active ? _modernMint : const Color(0xfffaf8f4),
        border: active ? const Color(0xff7bbeb1) : _modernBorder,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: Row(
            children: [
              _pill((i + 1).toString(), color: const Color(0xffeee9de)),
              const SizedBox(width: 4),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, bounds) {
                    var size = 12.0;
                    TextStyle style() => TextStyle(
                      color: _modernTeal,
                      fontSize: size,
                      fontWeight: FontWeight.w700,
                      height: 1.05,
                    );
                    final painter = TextPainter(
                      textDirection: Directionality.of(context),
                      maxLines: 3,
                      textScaler: MediaQuery.textScalerOf(context),
                    );
                    while (size > 9) {
                      painter.text = TextSpan(
                        text: q.choices[i],
                        style: style(),
                      );
                      painter.layout(maxWidth: bounds.maxWidth);
                      if (!painter.didExceedMaxLines &&
                          painter.height <= bounds.maxHeight)
                        break;
                      size -= 0.5;
                    }
                    painter.text = TextSpan(text: q.choices[i], style: style());
                    painter.layout(maxWidth: bounds.maxWidth);
                    final needsScroll =
                        painter.didExceedMaxLines ||
                        painter.height > bounds.maxHeight;
                    painter.dispose();
                    final choice = Text(
                      q.choices[i],
                      style: style(),
                      maxLines: needsScroll ? null : 3,
                    );
                    return needsScroll
                        ? SingleChildScrollView(child: choice)
                        : choice;
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bottom(bool narrow) {
    if (_step != 3)
      return SizedBox(
        height: 42,
        child: Row(
          children: [
            Expanded(
              child: _cta(
                _playing ? '멈춤' : '조각 듣기',
                () => _play(Iterable.generate(l.audioLines.length)),
                color: _modernTeal,
                key: const ValueKey('english-reading-listen-chunks'),
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: _quiet(
                '문장 듣기',
                () => _play(Iterable.generate(l.audioLines.length)),
                key: const ValueKey('english-reading-listen-all'),
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Tooltip(
                message: _hasMeaning ? '한글 뜻 듣기' : '한글 뜻 원고 준비 중',
                child: _quiet(
                  '뜻 듣기',
                  _hasMeaning
                      ? () => _play(
                          Iterable.generate(l.audioLines.length),
                          korean: true,
                        )
                      : null,
                  key: const ValueKey('english-reading-listen-meaning'),
                ),
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Tooltip(
                message: _allMeanings(l)
                    ? '영어 한 문장씩 듣고 한국어 해석 듣기'
                    : '문장별 해석 원고 준비 중',
                child: _quiet(
                  '영어+해석',
                  _allMeanings(l)
                      ? () => _play(
                          Iterable.generate(l.audioLines.length),
                          bilingual: true,
                        )
                      : null,
                  key: const ValueKey('english-reading-listen-bilingual'),
                ),
              ),
            ),
            if (!narrow) const Spacer(),
            const SizedBox(width: 5),
            Expanded(
              child: _cta(
                '문제 풀기 →',
                () => _go(3),
                key: const ValueKey('english-reading-open-questions'),
              ),
            ),
          ],
        ),
      );
    return SizedBox(
      height: 42,
      child: Row(
        children: [
          Expanded(
            child: _quiet(
              _playing ? '듣기 멈춤' : '대본 다시 듣기',
              () => _play(Iterable.generate(l.audioLines.length)),
              key: const ValueKey('english-reading-replay-script'),
            ),
          ),
          const SizedBox(width: 5),
          Expanded(child: _quiet('지문 다시 보기', () => _go(2))),
          if (!narrow) const Spacer(),
          const SizedBox(width: 5),
          Expanded(
            child: _quiet(
              '← 대본으로',
              () => _go(2),
              key: const ValueKey('english-reading-tab-script'),
            ),
          ),
          const SizedBox(width: 5),
          Expanded(
            flex: 2,
            child: _cta(
              _done
                  ? (l.transfer != null ? '새 장면에서 써보기' : '학습 완료')
                  : _confirmed
                  ? (_question + 1 == qs.length ? '마무리 →' : '다음 문제 →')
                  : _selected == null
                  ? '보기를 선택해 주세요'
                  : '확인',
              _done ? _transfer : (_selected == null ? null : _confirm),
              key: const ValueKey('english-reading-confirm'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context), narrow = !_wideReading(size);
    final activity = _step == 3 ? _quiz() : _script();
    return Theme(
      data: _readingPaperTheme(Theme.of(context)),
      child: Scaffold(
        backgroundColor: _modernPaper,
        body: SafeArea(
          left: false,
          right: false,
          child: Column(
            children: [
              _header(narrow, size.height <= 430 ? 36 : 40),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 6, 10, 0),
                  child: narrow
                      ? SingleChildScrollView(
                          child: Column(
                            children: [
                              SizedBox(height: 240, child: _scene()),
                              const SizedBox(height: 8),
                              SizedBox(height: 350, child: activity),
                            ],
                          ),
                        )
                      : ElementaryEnglishSplit(
                          fixedLayout: true,
                          material: _scene(),
                          activity: activity,
                          activityScrollKey: const ValueKey(
                            'english-reading-scroll',
                          ),
                          materialKey: const ValueKey(
                            'english-reading-image-pane',
                          ),
                          activityKey: const ValueKey(
                            'english-reading-text-pane',
                          ),
                        ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 4, 10, 5),
                child: _bottom(narrow),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
