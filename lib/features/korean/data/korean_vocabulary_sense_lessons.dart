part 'korean_vocabulary_sense_lessons_b2.dart';
part 'korean_vocabulary_sense_lessons_b3.dart';
part 'korean_vocabulary_sense_lessons_b4.dart';
part 'korean_vocabulary_sense_lessons_b5.dart';
part 'korean_vocabulary_sense_lessons_b6.dart';
part 'korean_vocabulary_sense_lessons_b7.dart';
part 'korean_vocabulary_sense_lessons_b8.dart';
part 'korean_vocabulary_sense_lessons_b9.dart';
part 'korean_vocabulary_sense_lessons_b10.dart';
part 'korean_vocabulary_sense_lessons_b11.dart';
part 'korean_vocabulary_sense_lessons_b12.dart';
part 'korean_vocabulary_sense_lessons_m1.dart';
part 'korean_vocabulary_sense_lessons_m1b.dart';
part 'korean_vocabulary_sense_lessons_m1c.dart';
part 'korean_vocabulary_sense_lessons_m1d.dart';
part 'korean_vocabulary_sense_lessons_m1e.dart';
part 'korean_vocabulary_sense_lessons_m1f.dart';
part 'korean_vocabulary_sense_lessons_m1g.dart';
part 'korean_vocabulary_sense_lessons_m1h.dart';
part 'korean_vocabulary_sense_lessons_m1i.dart';
part 'korean_vocabulary_sense_lessons_m1j.dart';
part 'korean_vocabulary_sense_lessons_m1k.dart';
part 'korean_vocabulary_sense_lessons_m1l.dart';
part 'korean_vocabulary_sense_lessons_m1m.dart';
part 'korean_vocabulary_sense_lessons_m1n.dart';
part 'korean_vocabulary_sense_lessons_m1o.dart';
part 'korean_vocabulary_sense_lessons_m1p.dart';
part 'korean_vocabulary_sense_lessons_m1q.dart';
part 'korean_vocabulary_sense_lessons_m1r.dart';
part 'korean_vocabulary_sense_lessons_m1s.dart';
part 'korean_vocabulary_sense_lessons_m1t.dart';
part 'korean_vocabulary_sense_lessons_m1u.dart';
part 'korean_vocabulary_sense_lessons_m2.dart';
part 'korean_vocabulary_sense_lessons_m2b.dart';
part 'korean_vocabulary_sense_lessons_m2c.dart';
part 'korean_vocabulary_sense_lessons_m2d.dart';
part 'korean_vocabulary_sense_lessons_m2e.dart';
part 'korean_vocabulary_sense_lessons_m2f.dart';
part 'korean_vocabulary_sense_lessons_m2g.dart';
part 'korean_vocabulary_sense_lessons_m2h.dart';
part 'korean_vocabulary_sense_lessons_m2i.dart';
part 'korean_vocabulary_sense_lessons_m2j.dart';
part 'korean_vocabulary_sense_lessons_m2k.dart';
part 'korean_vocabulary_sense_lessons_m3a.dart';
part 'korean_vocabulary_sense_lessons_m3b.dart';
part 'korean_vocabulary_sense_lessons_m3c.dart';
part 'korean_vocabulary_sense_lessons_m3d.dart';
part 'korean_vocabulary_sense_lessons_m3e.dart';
part 'korean_vocabulary_sense_lessons_m3f.dart';
part 'korean_vocabulary_sense_lessons_m3g.dart';
part 'korean_vocabulary_sense_lessons_m3h.dart';
part 'korean_vocabulary_sense_lessons_m3i.dart';
part 'korean_vocabulary_sense_lessons_m3j.dart';
part 'korean_vocabulary_sense_lessons_m3k.dart';
part 'korean_vocabulary_sense_lessons_m3l.dart';
part 'korean_vocabulary_sense_lessons_m3m.dart';
part 'korean_vocabulary_sense_lessons_m3n.dart';
part 'korean_vocabulary_sense_lessons_m3o.dart';
part 'korean_vocabulary_sense_lessons_m3p.dart';
part 'korean_vocabulary_sense_lessons_m3q.dart';
part 'korean_vocabulary_sense_lessons_m3r.dart';
part 'korean_vocabulary_sense_lessons_m3s.dart';
part 'korean_vocabulary_sense_lessons_m3t.dart';
part 'korean_vocabulary_sense_lessons_m3u.dart';
part 'korean_vocabulary_sense_lessons_m3v.dart';
part 'korean_vocabulary_sense_lessons_m3w.dart';
part 'korean_vocabulary_sense_lessons_m3x.dart';
part 'korean_vocabulary_sense_lessons_m3y.dart';
part 'korean_vocabulary_sense_lessons_m3z.dart';
part 'korean_vocabulary_sense_lessons_m3aa.dart';
part 'korean_vocabulary_sense_lessons_m3ab.dart';
part 'korean_vocabulary_sense_lessons_m3ac.dart';
part 'korean_vocabulary_sense_lessons_m2l.dart';
part 'korean_vocabulary_sense_lessons_m2m.dart';
part 'korean_vocabulary_sense_lessons_m2n.dart';
part 'korean_vocabulary_sense_lessons_m2o.dart';
part 'korean_vocabulary_sense_lessons_m2p.dart';
part 'korean_vocabulary_sense_lessons_m2q.dart';
part 'korean_vocabulary_sense_lessons_m2r.dart';
part 'korean_vocabulary_sense_lessons_m2s.dart';
part 'korean_vocabulary_sense_lessons_h1.dart';
part 'korean_vocabulary_sense_lessons_h1b.dart';
part 'korean_vocabulary_sense_lessons_h1c.dart';
part 'korean_vocabulary_sense_lessons_h1d.dart';
part 'korean_vocabulary_sense_lessons_h1e.dart';
part 'korean_vocabulary_sense_lessons_h1f.dart';
part 'korean_vocabulary_sense_asides.dart';

/// 초등 고학년 가나다 순 뜻별 예문.
///
/// 여러 뜻은 뜻마다 장면 예문을 두고, 다른 말로 오해되기 쉬운 뜻만
/// 짧은 유의어를 붙인다. 자주 쓰는 말과 글자가 겹치면 보충설명을
/// 예문 아래에 한 번 더 둔다. 사전의 용례는 옮기지 않는다.
class KoreanVocabularySenseLesson {
  const KoreanVocabularySenseLesson({
    required this.gloss,
    required this.example,
    this.synonym,
    this.aside,
  });

  final String gloss;
  final String example;
  final String? synonym;

  /// 자주 쓰는 말과 겹칠 때 예문 아래에 보이는 보충설명.
  final String? aside;
}

abstract final class KoreanVocabularySenseLessons {
  KoreanVocabularySenseLessons._();

  static List<KoreanVocabularySenseLesson> of(String word, int homonymNumber) {
    final key = '${word.trim()}|$homonymNumber';
    final lessons =
        _batch1[key] ??
        _senseBatch2[key] ??
        _senseBatch3[key] ??
        _senseBatch4[key] ??
        _senseBatch5[key] ??
        _senseBatch6[key] ??
        _senseBatch7[key] ??
        _senseBatch8[key] ??
        _senseBatch9[key] ??
        _senseBatch10[key] ??
        _senseBatch11[key] ??
        _senseBatch12[key] ??
        _senseMiddle1[key] ??
        _senseMiddle1b[key] ??
        _senseMiddle1c[key] ??
        _senseMiddle1d[key] ??
        _senseMiddle1e[key] ??
        _senseMiddle1f[key] ??
        _senseMiddle1g[key] ??
        _senseMiddle1h[key] ??
        _senseMiddle1i[key] ??
        _senseMiddle1j[key] ??
        _senseMiddle1k[key] ??
        _senseMiddle1l[key] ??
        _senseMiddle1m[key] ??
        _senseMiddle1n[key] ??
        _senseMiddle1o[key] ??
        _senseMiddle1p[key] ??
        _senseMiddle1q[key] ??
        _senseMiddle1r[key] ??
        _senseMiddle1s[key] ??
        _senseMiddle1t[key] ??
        _senseMiddle1u[key] ??
        _senseMiddle2[key] ??
        _senseMiddle2b[key] ??
        _senseMiddle2c[key] ??
        _senseMiddle2d[key] ??
        _senseMiddle2e[key] ??
        _senseMiddle2f[key] ??
        _senseMiddle2g[key] ??
        _senseMiddle2h[key] ??
        _senseMiddle2i[key] ??
        _senseMiddle2j[key] ??
        _senseMiddle2k[key] ??
        _senseMiddle3a[key] ??
        _senseMiddle3b[key] ??
        _senseMiddle3c[key] ??
        _senseMiddle3d[key] ??
        _senseMiddle3e[key] ??
        _senseMiddle3f[key] ??
        _senseMiddle3g[key] ??
        _senseMiddle3h[key] ??
        _senseMiddle3i[key] ??
        _senseMiddle3j[key] ??
        _senseMiddle3k[key] ??
        _senseMiddle3l[key] ??
        _senseMiddle3m[key] ??
        _senseMiddle3n[key] ??
        _senseMiddle3o[key] ??
        _senseMiddle3p[key] ??
        _senseMiddle3q[key] ??
        _senseMiddle3r[key] ??
        _senseMiddle3s[key] ??
        _senseMiddle3t[key] ??
        _senseMiddle3u[key] ??
        _senseMiddle3v[key] ??
        _senseMiddle3w[key] ??
        _senseMiddle3x[key] ??
        _senseMiddle3y[key] ??
        _senseMiddle3z[key] ??
        _senseMiddle3aa[key] ??
        _senseMiddle3ab[key] ??
        _senseMiddle3ac[key] ??
        _senseMiddle2l[key] ??
        _senseMiddle2m[key] ??
        _senseMiddle2n[key] ??
        _senseMiddle2o[key] ??
        _senseMiddle2p[key] ??
        _senseMiddle2q[key] ??
        _senseMiddle2r[key] ??
        _senseMiddle2s[key] ??
        _senseHigh1[key] ??
        _senseHigh1b[key] ??
        _senseHigh1c[key] ??
        _senseHigh1d[key] ??
        _senseHigh1e[key] ??
        _senseHigh1f[key];
    if (lessons == null) {
      return const <KoreanVocabularySenseLesson>[];
    }
    final aside = _senseAsides[key];
    if (aside == null || lessons.isEmpty) return lessons;
    final first = lessons.first;
    return [
      KoreanVocabularySenseLesson(
        gloss: first.gloss,
        example: first.example,
        synonym: first.synonym,
        aside: aside,
      ),
      ...lessons.skip(1),
    ];
  }

  static List<String> get asideKeys => _senseAsides.keys.toList();

  static List<String> get batchKeys => <String>[
    ..._batch1.keys,
    ..._senseBatch2.keys,
    ..._senseBatch3.keys,
    ..._senseBatch4.keys,
    ..._senseBatch5.keys,
    ..._senseBatch6.keys,
    ..._senseBatch7.keys,
    ..._senseBatch8.keys,
    ..._senseBatch9.keys,
    ..._senseBatch10.keys,
    ..._senseBatch11.keys,
    ..._senseBatch12.keys,
    ..._senseMiddle1.keys,
    ..._senseMiddle1b.keys,
    ..._senseMiddle1c.keys,
    ..._senseMiddle1d.keys,
    ..._senseMiddle1e.keys,
    ..._senseMiddle1f.keys,
    ..._senseMiddle1g.keys,
    ..._senseMiddle1h.keys,
    ..._senseMiddle1i.keys,
    ..._senseMiddle1j.keys,
    ..._senseMiddle1k.keys,
    ..._senseMiddle1l.keys,
    ..._senseMiddle1m.keys,
    ..._senseMiddle1n.keys,
    ..._senseMiddle1o.keys,
    ..._senseMiddle1p.keys,
    ..._senseMiddle1q.keys,
    ..._senseMiddle1r.keys,
    ..._senseMiddle1s.keys,
    ..._senseMiddle1t.keys,
    ..._senseMiddle1u.keys,
    ..._senseMiddle2.keys,
    ..._senseMiddle2b.keys,
    ..._senseMiddle2c.keys,
    ..._senseMiddle2d.keys,
    ..._senseMiddle2e.keys,
    ..._senseMiddle2f.keys,
    ..._senseMiddle2g.keys,
    ..._senseMiddle2h.keys,
    ..._senseMiddle2i.keys,
    ..._senseMiddle2j.keys,
    ..._senseMiddle2k.keys,
    ..._senseMiddle3a.keys,
    ..._senseMiddle3b.keys,
    ..._senseMiddle3c.keys,
    ..._senseMiddle3d.keys,
    ..._senseMiddle3e.keys,
    ..._senseMiddle3f.keys,
    ..._senseMiddle3g.keys,
    ..._senseMiddle3h.keys,
    ..._senseMiddle3i.keys,
    ..._senseMiddle3j.keys,
    ..._senseMiddle3k.keys,
    ..._senseMiddle3l.keys,
    ..._senseMiddle3m.keys,
    ..._senseMiddle3n.keys,
    ..._senseMiddle3o.keys,
    ..._senseMiddle3p.keys,
    ..._senseMiddle3q.keys,
    ..._senseMiddle3r.keys,
    ..._senseMiddle3s.keys,
    ..._senseMiddle3t.keys,
    ..._senseMiddle3u.keys,
    ..._senseMiddle3v.keys,
    ..._senseMiddle3w.keys,
    ..._senseMiddle3x.keys,
    ..._senseMiddle3y.keys,
    ..._senseMiddle3z.keys,
    ..._senseMiddle3aa.keys,
    ..._senseMiddle3ab.keys,
    ..._senseMiddle3ac.keys,
    ..._senseMiddle2l.keys,
    ..._senseMiddle2m.keys,
    ..._senseMiddle2n.keys,
    ..._senseMiddle2o.keys,
    ..._senseMiddle2p.keys,
    ..._senseMiddle2q.keys,
    ..._senseMiddle2r.keys,
    ..._senseMiddle2s.keys,
    ..._senseHigh1.keys,
    ..._senseHigh1b.keys,
    ..._senseHigh1c.keys,
    ..._senseHigh1d.keys,
    ..._senseHigh1e.keys,
    ..._senseHigh1f.keys,
  ];

  static const _batch1 = <String, List<KoreanVocabularySenseLesson>>{
    '가동|7': [
      KoreanVocabularySenseLesson(
        gloss: '사람이나 기계를 움직여 일하게 하는 일입니다.',
        example: '안전 점검을 마친 뒤 선생님이 기계를 가동했다.',
      ),
    ],
    '가락|1': [
      KoreanVocabularySenseLesson(
        gloss: '물레에서 실이 감기는 꼬챙이입니다.',
        example: '전통 물레 시연에서 가락에 감긴 실을 천천히 풀어 보았다.',
        synonym: '실 꼬챙이',
      ),
      KoreanVocabularySenseLesson(
        gloss: '그 꼬챙이에 감긴 실몽치입니다.',
        example: '베틀 옆에는 실이 가득한 가락이 놓여 있었다.',
        synonym: '실몽치',
      ),
      KoreanVocabularySenseLesson(
        gloss: '가늘고 길게 자른 조각 하나입니다.',
        example: '국수는 가락이 끊어지지 않게 살살 건져 냈다.',
      ),
      KoreanVocabularySenseLesson(
        gloss: '가늘고 긴 물건을 세는 단위입니다.',
        example: '어머니는 국수 한 가락을 건져 맛보셨다.',
      ),
    ],
    '가령|5': [
      KoreanVocabularySenseLesson(
        gloss: '그렇다고 가정하고 말할 때 씁니다.',
        example: '‘가령’은 비가 온다고 치고 뒤를 말할 때 쓰는 말입니다.',
        synonym: '가정하여',
      ),
      KoreanVocabularySenseLesson(
        gloss: '예를 들 때 씁니다.',
        example: '선생님은 가령 연필처럼 손에 잡히는 물건을 들어 설명해 주셨다.',
      ),
    ],
    '가마|2': [
      KoreanVocabularySenseLesson(
        gloss: '도자기나 벽돌을 굽는 시설입니다.',
        example: '도자기 장인은 가마에서 그릇을 정성껏 구웠다.',
        synonym: '도자기 가마',
      ),
    ],
    '가마|4': [
      KoreanVocabularySenseLesson(
        gloss: '곡식이나 소금을 담는 큰 부대입니다.',
        example: '농부는 곡식을 가마에 담아 창고로 옮겼다.',
        synonym: '곡식 부대',
      ),
      KoreanVocabularySenseLesson(
        gloss: '그 부대에 담아 분량을 세는 단위입니다.',
        example: '창고에는 쌀 세 가마가 나란히 쌓여 있었다.',
        synonym: '곡식 분량',
      ),
    ],
    '가보|4': [
      KoreanVocabularySenseLesson(
        gloss: '집안에서 대대로 전하는 보배입니다.',
        example: '할머니는 집안의 가보인 자개장을 소중히 보관하신다.',
        synonym: '집안의 보배',
      ),
    ],
    '가봉|3': [
      KoreanVocabularySenseLesson(
        gloss: '옷을 완성하기 전에 임시로 꿰매 보는 바느질입니다.',
        example: '재봉사는 가봉한 교복을 학생에게 입혀 길이를 확인했다.',
        synonym: '임시 바느질',
      ),
    ],
    '가상|5': [
      KoreanVocabularySenseLesson(
        gloss: '사실이 아닌 것을 사실처럼 가정한 생각입니다.',
        example: '컴퓨터로 가상 공간을 만들어 우주여행을 체험했다.',
        synonym: '가정한 것',
      ),
    ],
    '가열|2': [
      KoreanVocabularySenseLesson(
        gloss: '물질에 열을 더하는 일입니다.',
        example: '전자레인지로 음식을 너무 오래 가열하면 탈 수 있다.',
      ),
      KoreanVocabularySenseLesson(
        gloss: '어떤 일에 열기를 더하는 일입니다.',
        example: '응원 소리가 경기장 분위기를 가열했다.',
      ),
    ],
    '가이|0': [
      KoreanVocabularySenseLesson(
        gloss: '벼 이삭이 새겨진 옛 그릇입니다.',
        example: '박물관에서 벼 이삭 그림이 새겨진 가이를 유심히 살펴보았다.',
        synonym: '옛 그릇',
      ),
    ],
    '가하다|1': [
      KoreanVocabularySenseLesson(
        gloss: '보태거나 더해서 늘리는 일입니다.',
        example: '‘가하다’는 소스가 싱거울 때 간장을 조금 가하여 맛을 더하는 것처럼, 무엇을 보태는 일을 말해.',
        synonym: '보탬',
      ),
      KoreanVocabularySenseLesson(
        gloss: '어떤 행위를 하거나 영향을 주는 일입니다.',
        example: '경기에서 상대에게 압박을 가하다 보니 흐름이 우리 쪽으로 기울었다.',
      ),
      KoreanVocabularySenseLesson(
        gloss: '어떤 행동을 하도록 영향을 주는 일입니다.',
        example: '따뜻한 말이 친구에게 좋은 영향을 가하다 보니 표정이 밝아졌다.',
      ),
      KoreanVocabularySenseLesson(
        gloss: '탈것이 더 빨리 달리게 하는 일입니다.',
        example: '내리막에서 수레의 속도를 가하다 보니 바퀴가 더 빨리 굴렀다.',
      ),
    ],
    '가혹|0': [
      KoreanVocabularySenseLesson(
        gloss: '몹시 모질고 혹독한 상태입니다.',
        example: '실수 한 번을 이유로 지나치게 가혹한 벌을 주어서는 안 된다.',
      ),
    ],
    '각기|2': [
      KoreanVocabularySenseLesson(
        gloss: '저마다의 사람이나 사물을 가리키는 말입니다.',
        example: '반 친구 각기가 자기 이름표를 찾아 붙였다.',
        synonym: '저마다',
      ),
      KoreanVocabularySenseLesson(
        gloss: '각각 따로따로라는 말입니다.',
        example: '친구들은 각기 다른 색으로 그림을 꾸몄다.',
        synonym: '각각',
      ),
    ],
    '각하|5': [
      KoreanVocabularySenseLesson(
        gloss: '높은 관리를 높여 부르는 말입니다.',
        example: '옛 기록에서 신하는 높은 관리를 ‘각하’라고 불렀다.',
        synonym: '높은 관리',
      ),
    ],
    '간담|1': [
      KoreanVocabularySenseLesson(
        gloss: '간과 쓸개를 함께 이르는 말입니다.',
        example: '검사 결과를 보고 의사는 간담의 상태를 자세히 설명했다.',
        synonym: '간과 쓸개',
      ),
      KoreanVocabularySenseLesson(
        gloss: '속마음을 비유하는 말입니다.',
        example: '그 소식은 간담을 서늘하게 할 만큼 갑작스러웠다.',
        synonym: '속마음',
      ),
    ],
    '간밤|0': [
      KoreanVocabularySenseLesson(
        gloss: '바로 어젯밤입니다.',
        example: '간밤에 비가 와서 운동장이 촉촉하게 젖었다.',
        synonym: '어젯밤',
      ),
    ],
    '간이|3': [
      KoreanVocabularySenseLesson(
        gloss: '줄이고 편하게 만든 상태입니다.',
        example: '여행을 떠나기 전에 간이 의자를 챙겼다.',
        synonym: '간단함',
      ),
    ],
    '간파|0': [
      KoreanVocabularySenseLesson(
        gloss: '속내를 꿰뚫어 알아차리는 일입니다.',
        example: '탐정은 작은 단서만으로 범인의 속임수를 간파했다.',
        synonym: '알아차림',
      ),
    ],
    '갈기|1': [
      KoreanVocabularySenseLesson(
        gloss: '말이나 사자의 목덜미에 난 긴 털입니다.',
        example: '말이 달리자 갈기가 바람에 흩날렸다.',
        synonym: '목덜미의 긴 털',
      ),
    ],
    '감량|1': [
      KoreanVocabularySenseLesson(
        gloss: '수량이나 무게를 줄이는 일입니다.',
        example: '건강을 위해 식사량을 조절하며 체중 감량을 시작했다.',
      ),
      KoreanVocabularySenseLesson(
        gloss: '매매할 때 포장이나 먼지 때문에 빼는 분량입니다.',
        example: '상인은 포장 무게를 감량으로 빼고 곡식값을 계산했다.',
      ),
    ],
    '감면|2': [
      KoreanVocabularySenseLesson(
        gloss: '부담을 덜어 주거나 면제하는 일입니다.',
        example: '저소득 가정은 수업료 감면 혜택을 받을 수 있다.',
      ),
      KoreanVocabularySenseLesson(
        gloss: '등급을 낮추어 면제하는 일입니다.',
        example: '심사에서는 한 등급을 감면하여 자격을 다시 주었다.',
      ),
    ],
    '감상|1': [
      KoreanVocabularySenseLesson(
        gloss: '작은 일에도 쓸쓸하고 슬퍼지는 마음입니다.',
        example: '비 오는 날에는 괜히 감상에 젖기 쉬우니 친구와 산책을 나갔다.',
        synonym: '쓸쓸한 마음',
      ),
    ],
    '감속|0': [
      KoreanVocabularySenseLesson(
        gloss: '속도를 줄이는 일입니다.',
        example: '횡단보도 앞에서는 자동차가 미리 감속해야 한다.',
      ),
    ],
    '감촉|0': [
      KoreanVocabularySenseLesson(
        gloss: '피부에 닿아 느껴지는 느낌입니다.',
        example: '새 스웨터의 부드러운 감촉이 기분 좋게 느껴졌다.',
      ),
    ],
    '갑질|0': [
      KoreanVocabularySenseLesson(
        gloss: '힘이나 지위로 아랫사람에게 함부로 하는 짓입니다.',
        example: '가게 주인이 직원에게 무리한 일을 시키는 것은 갑질이다.',
      ),
    ],
    '갑판|0': [
      KoreanVocabularySenseLesson(
        gloss: '큰 배 위에 깔아 놓은 평평한 바닥입니다.',
        example: '배가 출항하자 우리는 갑판에서 넓은 바다를 바라보았다.',
      ),
    ],
    '강단|3': [
      KoreanVocabularySenseLesson(
        gloss: '강연하거나 강의하는 사람이 올라서는 높은 자리입니다.',
        example: '선생님이 강단에 올라 학생들에게 발표 순서를 안내했다.',
        synonym: '강연대',
      ),
    ],
    '강압|2': [
      KoreanVocabularySenseLesson(
        gloss: '강한 힘으로 억누르는 일입니다.',
        example: '강압적인 분위기에서는 자신의 의견을 자유롭게 말하기 어렵다.',
        synonym: '억누름',
      ),
    ],
    '강자|3': [
      KoreanVocabularySenseLesson(
        gloss: '힘이나 세력이 센 쪽입니다.',
        example: '이번 경기에서는 지난 대회 우승팀이 강자로 꼽혔다.',
        synonym: '센 쪽',
      ),
    ],
    '개최|0': [
      KoreanVocabularySenseLesson(
        gloss: '모임이나 회의를 열어 시작하는 일입니다.',
        example: '학교는 다음 달에 독서 발표회를 개최한다.',
      ),
    ],
    '개표|3': [
      KoreanVocabularySenseLesson(
        gloss: '투표함을 열어 결과를 세는 일입니다.',
        example: '투표가 끝난 뒤 관계자들이 개표를 시작했다.',
      ),
    ],
    '개회|3': [
      KoreanVocabularySenseLesson(
        gloss: '회의나 모임을 시작하는 일입니다.',
        example: '사회자가 개회를 선언하자 학생회 회의가 시작되었다.',
      ),
    ],
    '거래|1': [
      KoreanVocabularySenseLesson(
        gloss: '주고받거나 사고파는 일입니다.',
        example: '중고 물건을 거래할 때는 가격과 상태를 미리 확인하자.',
      ),
      KoreanVocabularySenseLesson(
        gloss: '친해지려고 서로 오고 가는 일입니다.',
        example: '두 집은 오래 거래하며 명절마다 안부를 주고받았다.',
        synonym: '왕래',
      ),
      KoreanVocabularySenseLesson(
        gloss: '예전에는 일어난 일을 윗사람이나 관아에 알리던 일입니다.',
        example: '옛 이야기에서 아전은 일어난 일을 거래로 관아에 알렸다.',
      ),
    ],
    '거사|9': [
      KoreanVocabularySenseLesson(
        gloss: '큰일을 일으키는 일입니다.',
        example: '독립운동가들은 나라를 되찾기 위한 거사를 준비했다.',
        synonym: '큰일',
      ),
    ],
    '거즈|0': [
      KoreanVocabularySenseLesson(
        gloss: '가볍고 부드러운 천으로, 상처에 댑니다.',
        example: '상처에 소독한 거즈를 대고 붕대로 조심스럽게 감았다.',
      ),
    ],
    '게시|2': [
      KoreanVocabularySenseLesson(
        gloss: '여러 사람이 보도록 내붙이는 일입니다.',
        example: '선생님이 알림장을 교실 게시판에 게시했다.',
        synonym: '내붙임',
      ),
    ],
    '격조|1': [
      KoreanVocabularySenseLesson(
        gloss: '글이나 작품에서 격식과 운치가 있는 가락입니다.',
        example: '이 글은 차분한 표현과 깊이 있는 내용에서 격조가 느껴진다.',
        synonym: '글의 운치',
      ),
      KoreanVocabularySenseLesson(
        gloss: '사람의 품격과 취향입니다.',
        example: '그의 말투와 차림에서 격조가 드러났다.',
        synonym: '품격',
      ),
    ],
    '결산|0': [
      KoreanVocabularySenseLesson(
        gloss: '한동안의 수입과 지출을 마감하여 계산하는 일입니다.',
        example: '동아리 회계 담당자는 학기 말에 회비 사용 내역을 결산해 공개했다.',
      ),
      KoreanVocabularySenseLesson(
        gloss: '한동안의 활동이나 업적을 모아 마무리하는 일입니다.',
        example: '학기가 끝나자 동아리는 한 해 활동을 결산하는 모임을 열었다.',
      ),
    ],
    '결손|0': [
      KoreanVocabularySenseLesson(
        gloss: '어느 부분이 빠지거나 잘못되어 완전하지 않은 상태입니다.',
        example: '도자기 가장자리에 결손이 있어 전시에서 빼 두었다.',
      ),
      KoreanVocabularySenseLesson(
        gloss: '수입보다 지출이 많아 생기는 손실입니다.',
        example: '회계 장부를 확인하니 금액에 결손이 생겨 원인을 조사했다.',
        synonym: '금전 손실',
      ),
    ],
    '결식|0': [
      KoreanVocabularySenseLesson(
        gloss: '끼니를 거르는 일입니다.',
        example: '아침 결식을 줄이기 위해 학교에서 간편한 아침 식사를 제공했다.',
      ),
    ],
    '결핍|0': [
      KoreanVocabularySenseLesson(
        gloss: '있어야 할 것이 없거나 모자란 상태입니다.',
        example: '수면 결핍이 계속되면 집중력이 떨어질 수 있다.',
      ),
      KoreanVocabularySenseLesson(
        gloss: '다 써서 없어지는 일입니다.',
        example: '창고의 쌀이 결핍되자 마을은 나눌 식량을 다시 헤아렸다.',
      ),
    ],
    '겹다|0': [
      KoreanVocabularySenseLesson(
        gloss: '정도나 양이 지나쳐 참기 어려운 상태입니다.',
        example: '오늘 한낮의 더위는 참기 어려울 만큼 겹다.',
      ),
      KoreanVocabularySenseLesson(
        gloss: '감정이나 정서가 거세게 일어 누를 수 없는 상태입니다.',
        example: '우승 소식에 기쁨이 겹다 보니 눈시울이 뜨거워졌다.',
        synonym: '거센 감정',
      ),
      KoreanVocabularySenseLesson(
        gloss: '때가 지나거나 기울어 늦은 상태입니다.',
        example: '돌아올 때가 겹다 보니 골목은 이미 어두웠다.',
        synonym: '늦다',
      ),
    ],
    '경계|3': [
      KoreanVocabularySenseLesson(
        gloss: '옳고 그름이 갈리는 한계입니다.',
        example: '선생님은 장난과 괴롭힘의 경계를 이야기 속에서 짚어 주셨다.',
        synonym: '한계',
      ),
      KoreanVocabularySenseLesson(
        gloss: '사물이 어떤 기준으로 갈리는 한계입니다.',
        example: '선생님은 놀이터와 화단의 경계를 흰 줄로 표시하셨다.',
      ),
    ],
    '경력|2': [
      KoreanVocabularySenseLesson(
        gloss: '여러 일을 겪어 온 과정입니다.',
        example: '지원서를 쓰기 전에 내가 해 온 활동과 경력을 정리했다.',
      ),
      KoreanVocabularySenseLesson(
        gloss: '겪어 온 그 일들입니다.',
        example: '형은 아르바이트 경력을 모아 자기소개서에 적었다.',
      ),
    ],
    '경로|2': [
      KoreanVocabularySenseLesson(
        gloss: '노인을 공경하는 일입니다.',
        example: '마을 잔치에서는 노인을 먼저 모시는 경로 자리를 마련했다.',
        synonym: '노인 공경',
      ),
    ],
    '경영|2': [
      KoreanVocabularySenseLesson(
        gloss: '사업이나 기업을 관리하고 운영하는 일입니다.',
        example: '부모님은 작은 서점을 경영하며 동네 아이들을 맞으신다.',
      ),
      KoreanVocabularySenseLesson(
        gloss: '계획을 세워 어떤 일을 해 나가는 일입니다.',
        example: '반 학생들은 학예회를 경영하며 역할을 하나씩 맡아 나갔다.',
      ),
      KoreanVocabularySenseLesson(
        gloss: '계획을 세워 집을 짓는 일입니다.',
        example: '옛 기록에는 집을 경영하는 일을 따로 적어 두었다.',
      ),
    ],
    '경작|0': [
      KoreanVocabularySenseLesson(
        gloss: '땅을 갈아 농사짓는 일입니다.',
        example: '마을 사람들은 빈 밭을 경작해 채소를 길렀다.',
        synonym: '농사짓기',
      ),
    ],
    '경지|6': [
      KoreanVocabularySenseLesson(
        gloss: '일정한 경계 안의 땅입니다.',
        example: '농부는 자기 경지에 보리를 심고 물을 댔다.',
        synonym: '경계 안의 땅',
      ),
      KoreanVocabularySenseLesson(
        gloss: '학문이나 예술에서 독자적으로 다다른 범주입니다.',
        example: '그 그림은 새로운 경지에 다다른 작품으로 소개되었다.',
      ),
      KoreanVocabularySenseLesson(
        gloss: '몸이나 마음, 기술이 다다른 단계입니다.',
        example: '꾸준히 연습한 뒤에야 연주의 경지가 달라졌다.',
      ),
    ],
    '계량|1': [
      KoreanVocabularySenseLesson(
        gloss: '수량을 헤아리는 일입니다.',
        example: '실험 전에 가루의 양을 계량해 저울에 올렸다.',
      ),
      KoreanVocabularySenseLesson(
        gloss: '부피나 무게를 재는 일입니다.',
        example: '요리사는 밀가루를 계량컵으로 계량한 뒤 반죽했다.',
      ),
    ],
    '계몽|0': [
      KoreanVocabularySenseLesson(
        gloss: '잘 모르거나 옛 습관에 젖은 사람을 가르쳐 깨우치는 일입니다.',
        example: '마을 회관에서는 분리배출 방법을 계몽하는 안내를 붙였다.',
        synonym: '깨우침',
      ),
    ],
    '계발|0': [
      KoreanVocabularySenseLesson(
        gloss: '안에 있는 슬기와 재능을 깨우는 일입니다.',
        example: '독서 모임은 학생의 생각과 재능을 계발하는 시간이다.',
      ),
    ],
    '고갈|1': [
      KoreanVocabularySenseLesson(
        gloss: '물이 말라 없어지는 일입니다.',
        example: '가뭄이 길어지자 마을 우물이 고갈되었다.',
        synonym: '마름',
      ),
      KoreanVocabularySenseLesson(
        gloss: '돈이나 물자, 사람 힘이 다하여 없어지는 일입니다.',
        example: '회비가 고갈되자 동아리는 행사를 축소했다.',
        synonym: '바닥남',
      ),
      KoreanVocabularySenseLesson(
        gloss: '느낌이나 생각이 다 없어지는 일입니다.',
        example: '같은 연습만 반복하자 새로운 생각이 고갈되었다.',
      ),
    ],
    '고기|2': [
      KoreanVocabularySenseLesson(
        gloss: '듣는 사람에게 가까운 곳을 가리키는 말입니다.',
        example: '선생님은 네 자리 쪽을 가리키며 고기에 앉으라고 하셨다.',
        synonym: '거기',
      ),
      KoreanVocabularySenseLesson(
        gloss: '앞에서 이미 말한 곳을 가리키는 말입니다.',
        example: '운동장을 가리킨 뒤 선생님은 고기에서 모이라고 하셨다.',
        synonym: '그곳',
      ),
      KoreanVocabularySenseLesson(
        gloss: '앞에서 이미 말한 대상을 가리키는 말입니다.',
        example: '그 책을 집어 든 선생님은 고기를 읽어 보자고 하셨다.',
        synonym: '그것',
      ),
    ],
    '고까|0': [
      KoreanVocabularySenseLesson(
        gloss: '아이가 예쁜 옷이나 신발을 부르는 말입니다.',
        example: '아기는 알록달록한 새 신발을 고까라고 불렀다.',
        synonym: '예쁜 옷',
      ),
    ],
    '고뇌|0': [
      KoreanVocabularySenseLesson(
        gloss: '괴로워하며 속을 태우는 일입니다.',
        example: '그는 친구에게 한 말을 고뇌하며 밤새 뒤척였다.',
      ),
    ],
    '고도|6': [
      KoreanVocabularySenseLesson(
        gloss: '육지에서 멀리 떨어진 작은 섬입니다.',
        example: '배는 안개가 낀 고도를 멀리 지나갔다.',
        synonym: '먼 섬',
      ),
    ],
    '고동|1': [
      KoreanVocabularySenseLesson(
        gloss: '기계가 작동을 시작하게 하는 장치입니다.',
        example: '기계의 고동을 누르자 멈춰 있던 장치가 움직이기 시작했다.',
        synonym: '시동 장치',
      ),
      KoreanVocabularySenseLesson(
        gloss: '신호로 길게 내는 기적 소리입니다.',
        example: '배가 항구를 떠나며 긴 고동을 울렸다.',
        synonym: '긴 기적',
      ),
      KoreanVocabularySenseLesson(
        gloss: '일을 시작하는 중요한 계기입니다.',
        example: '그 대회가 진로를 정하는 고동이 되었다.',
        synonym: '중요한 계기',
      ),
    ],
    '고랑|1': [
      KoreanVocabularySenseLesson(
        gloss: '밭의 두둑 사이에 길고 좁게 들어간 곳입니다.',
        example: '비 온 뒤 밭 고랑에 물이 흘렀다.',
        synonym: '밭고랑',
      ),
      KoreanVocabularySenseLesson(
        gloss: '밭을 세는 단위입니다.',
        example: '농부는 밭 두 고랑에 상추를 심었다.',
      ),
    ],
    '고려|1': [
      KoreanVocabularySenseLesson(
        gloss: '생각하고 헤아려 보는 일입니다.',
        example: '친구의 입장을 고려해서 말을 조심스럽게 골랐다.',
      ),
    ],
    '고령|2': [
      KoreanVocabularySenseLesson(
        gloss: '아주 많은 나이이거나 그 나이의 사람입니다.',
        example: '경로당에는 고령의 마을 어른들이 모여 계셨다.',
        synonym: '많은 나이',
      ),
    ],
    '고목|1': [
      KoreanVocabularySenseLesson(
        gloss: '여러 해 자라 더 크지 않을 만큼 오래된 큰 나무입니다.',
        example: '운동장 옆 고목 그늘에서 친구들과 도시락을 먹었다.',
        synonym: '오래된 나무',
      ),
    ],
    '고산|4': [
      KoreanVocabularySenseLesson(
        gloss: '높은 산입니다.',
        example: '고산의 정상에는 눈이 남아 있었다.',
        synonym: '높은 산',
      ),
    ],
    '고서|1': [
      KoreanVocabularySenseLesson(
        gloss: '아주 오래전에 나온 책입니다.',
        example: '도서관 고서 코너에서 옛 그림이 있는 책을 펼쳐 보았다.',
        synonym: '옛 책',
      ),
      KoreanVocabularySenseLesson(
        gloss: '오래되어 낡은 책입니다.',
        example: '표지가 떨어진 고서를 실로 묶어 보관했다.',
        synonym: '낡은 책',
      ),
    ],
    '고심|2': [
      KoreanVocabularySenseLesson(
        gloss: '몹시 애를 태우며 마음을 쓰는 일입니다.',
        example: '반장은 역할 분담을 고심하다가 친구들의 의견을 물었다.',
      ),
    ],
    '고안|1': [
      KoreanVocabularySenseLesson(
        gloss: '연구하여 새로운 안을 생각해 내는 일입니다.',
        example: '우리는 물을 아낄 수 있는 방법을 함께 고안했다.',
      ),
    ],
    '고온|2': [
      KoreanVocabularySenseLesson(
        gloss: '높은 온도입니다.',
        example: '도자기는 고온에서 구워야 단단해진다.',
        synonym: '높은 온도',
      ),
    ],
    '고위|4': [
      KoreanVocabularySenseLesson(
        gloss: '높고 귀한 지위입니다.',
        example: '그는 고위에 오른 뒤에도 옛 선생님을 찾아뵈었다.',
        synonym: '높은 지위',
      ),
      KoreanVocabularySenseLesson(
        gloss: '높은 위치입니다.',
        example: '탑의 고위에서 바라보니 마을이 손바닥만 했다.',
        synonym: '높은 곳',
      ),
    ],
    '고이다|2': [
      KoreanVocabularySenseLesson(
        gloss: '기울지 않도록 아래를 받치는 일입니다.',
        example: '책상 다리 아래에 종이를 고이다 보니 흔들림이 멈췄다.',
        synonym: '받치다',
      ),
      KoreanVocabularySenseLesson(
        gloss: '음식이나 장작을 차곡차곡 쌓아 올리는 일입니다.',
        example: '잔치 상 위에 과일을 고이다 보니 탑처럼 높아졌다.',
      ),
      KoreanVocabularySenseLesson(
        gloss: '웃어른의 직함을 받들어 쓰는 일입니다.',
        example: '옛 편지에서는 상대의 벼슬을 고이다 보니 호칭이 길어졌다.',
      ),
    ],
    '고하다|1': [
      KoreanVocabularySenseLesson(
        gloss: '어떤 사실을 알리거나 말하는 일입니다.',
        example: '학생은 오늘 일을 담임께 고하다 보니 마음이 놓였다.',
        synonym: '알림',
      ),
      KoreanVocabularySenseLesson(
        gloss: '중요한 일을 공식적으로 발표하여 알리는 일입니다.',
        example: '교장은 대회 결과를 고하다 보니 복도가 조용해졌다.',
        synonym: '공식 발표',
      ),
      KoreanVocabularySenseLesson(
        gloss: '웃어른이나 신령에게 사실을 알리는 일입니다.',
        example: '제사에서 자손은 한 해의 일을 고하다 보니 고개가 숙여졌다.',
        synonym: '웃어른께 아룀',
      ),
    ],
    '곡예|0': [
      KoreanVocabularySenseLesson(
        gloss: '줄타기나 재주넘기 같은 묘기를 부리는 일입니다.',
        example: '서커스에서 곡예를 보는 동안 숨이 멎는 듯했다.',
      ),
      KoreanVocabularySenseLesson(
        gloss: '아슬아슬할 만큼 위태로운 동작이나 상태입니다.',
        example: '좁은 담 위를 걷는 곡예 같은 발걸음에 친구가 손을 내밀었다.',
        synonym: '아슬아슬한 동작',
      ),
    ],
    '곡조|0': [
      KoreanVocabularySenseLesson(
        gloss: '음악으로 이어지는 음의 흐름입니다.',
        example: '그 노래는 곡조가 잔잔해서 흥얼거리기 좋았다.',
        synonym: '멜로디',
      ),
      KoreanVocabularySenseLesson(
        gloss: '노래나 곡을 세는 단위입니다.',
        example: '발표회에서 그는 곡조 두 곡을 이어서 불렀다.',
      ),
    ],
    '곤경|0': [
      KoreanVocabularySenseLesson(
        gloss: '어렵고 곤란한 형편입니다.',
        example: '길을 잃은 우리는 곤경에서 벗어나고자 지도를 다시 펼쳤다.',
        synonym: '어려운 형편',
      ),
    ],
    '곤장|0': [
      KoreanVocabularySenseLesson(
        gloss: '예전에 죄인의 볼기를 치던 형벌입니다.',
        example: '역사책의 그림에는 곤장을 든 관리가 그려져 있었다.',
        synonym: '볼기 형벌',
      ),
    ],
    '곤지|1': [
      KoreanVocabularySenseLesson(
        gloss: '전통 혼례에서 신부 이마에 연지로 찍는 붉은 점입니다.',
        example: '신부 이마의 곤지가 붉은 점으로 선명했다.',
        synonym: '이마의 붉은 점',
      ),
    ],
    '골|1': [
      KoreanVocabularySenseLesson(
        gloss: '비위에 거슬려 벌컥 내는 화입니다.',
        example: '약속이 깨지자 그는 골이 나 잠시 말을 멈췄다.',
        synonym: '화',
      ),
    ],
    '곪다|0': [
      KoreanVocabularySenseLesson(
        gloss: '상처에 염증이 생겨 고름이 드는 일입니다.',
        example: '긁힌 자리가 곪다 보니 보건실에 들렀다.',
      ),
      KoreanVocabularySenseLesson(
        gloss: '속의 문제나 모순이 쌓여 터질 듯한 상태입니다.',
        example: '말하지 못한 불만이 곪다 보니 회의에서 터져 나왔다.',
      ),
    ],
    '곯다|1': [
      KoreanVocabularySenseLesson(
        gloss: '속이 물크러져 상하는 일입니다.',
        example: '장마에 둔 감자가 곯다 보니 밥에 넣지 못했다.',
      ),
      KoreanVocabularySenseLesson(
        gloss: '은근히 해를 입어 골병이 드는 일입니다.',
        example: '그는 속병을 앓듯 속이 곯다 보니 밥맛이 없었다.',
        synonym: '골병',
      ),
    ],
    '곯다|2': [
      KoreanVocabularySenseLesson(
        gloss: '너무 적게 먹거나 굶는 일입니다.',
        example: '도시락을 빠뜨린 그는 점심을 곯다 보니 오후 수업이 힘들었다.',
        synonym: '굶주림',
      ),
    ],
    '곰보|0': [
      KoreanVocabularySenseLesson(
        gloss: '얼굴이 얽은 사람을 낮잡아 부르는 말입니다.',
        example: '옛 소설은 얼굴이 얽은 인물을 곰보라고 낮잡아 적고 있었다.',
      ),
    ],
    '공명|3': [
      KoreanVocabularySenseLesson(
        gloss: '공을 세워 이름을 널리 드러내는 일입니다.',
        example: '그는 공명보다 친구와의 약속을 먼저 지켰다.',
      ),
    ],
    '공방|4': [
      KoreanVocabularySenseLesson(
        gloss: '서로 공격하고 방어하는 일입니다.',
        example: '토론에서 공방이 이어지자 사회자가 시간을 정리했다.',
        synonym: '공격과 방어',
      ),
    ],
    '공복|4': [
      KoreanVocabularySenseLesson(
        gloss: '배 속이 비어 있는 상태입니다.',
        example: '공복에 운동할 때는 몸 상태를 살피고 물을 충분히 마시자.',
        synonym: '빈속',
      ),
    ],
    '공세|2': [
      KoreanVocabularySenseLesson(
        gloss: '공격하는 태세나 그런 세력입니다.',
        example: '후반에 우리 팀이 공세를 펼치자 경기가 달아올랐다.',
      ),
    ],
    '공신|2': [
      KoreanVocabularySenseLesson(
        gloss: '나라를 위해 특별한 공을 세운 신하입니다.',
        example: '역사 시간에는 공을 세운 공신의 역할을 살펴보았다.',
      ),
    ],
    '공영|1': [
      KoreanVocabularySenseLesson(
        gloss: '공적인 기관이 공공의 이익을 위해 운영하는 일입니다.',
        example: '그 수영장은 시에서 공영으로 운영한다.',
        synonym: '공공 경영',
      ),
    ],
    '공존|0': [
      KoreanVocabularySenseLesson(
        gloss: '둘 이상이 함께 있는 일입니다.',
        example: '화단에서는 여러 꽃이 공존하며 피어 있었다.',
      ),
      KoreanVocabularySenseLesson(
        gloss: '서로 도우며 함께 있는 일입니다.',
        example: '마을 고양이와 새는 먹이를 나누듯 공존하고 있었다.',
      ),
    ],
    '공지|4': [
      KoreanVocabularySenseLesson(
        gloss: '세상에 널리 알리는 일입니다.',
        example: '학교 앱에 운동회 준비물과 모이는 시간이 공지되었다.',
      ),
    ],
    '과|10': [
      KoreanVocabularySenseLesson(
        gloss: '부서 아래에서 일을 나누는 조직입니다.',
        example: '시청의 교육 과에서 체험학습 안내문을 보냈다.',
        synonym: '부서',
      ),
      KoreanVocabularySenseLesson(
        gloss: '교과서에서 내용을 차례로 나눈 단위입니다.',
        example: '오늘은 사회 교과서 셋째 과를 함께 읽었다.',
        synonym: '단원',
      ),
    ],
    '과대|2': [
      KoreanVocabularySenseLesson(
        gloss: '작은 것을 큰 것처럼 부풀리는 일입니다.',
        example: '실수 하나를 과대하게 말하면 친구의 마음이 상한다.',
        synonym: '과장',
      ),
    ],
    '과도|1': [
      KoreanVocabularySenseLesson(
        gloss: '과일을 깎는 작은 칼입니다.',
        example: '어머니는 과도로 사과 껍질을 얇게 벗기셨다.',
        synonym: '과일칼',
      ),
    ],
    '과부|2': [
      KoreanVocabularySenseLesson(
        gloss: '남편을 잃고 혼자 사는 여자입니다.',
        example: '소설 속 과부는 아이를 키우며 포목점을 지켰다.',
      ),
    ],
    '괴다|3': [
      KoreanVocabularySenseLesson(
        gloss: '기울지 않도록 아래를 받치는 일입니다.',
        example: '선반 아래에 책을 괴다 보니 기울지 않았다.',
        synonym: '받치다',
      ),
      KoreanVocabularySenseLesson(
        gloss: '차곡차곡 쌓아 올리는 일입니다.',
        example: '장작을 처마 아래에 괴다 보니 겨울 준비가 끝났다.',
      ),
      KoreanVocabularySenseLesson(
        gloss: '직함을 받들어 쓰는 일입니다.',
        example: '옛 글에서는 상대의 벼슬을 괴다 보니 호칭이 길어졌다.',
      ),
    ],
    '괴뢰|0': [
      KoreanVocabularySenseLesson(
        gloss: '꼭두각시놀음에 나오는 인형입니다.',
        example: '인형극에서 괴뢰가 장단에 맞춰 고개를 끄덕였다.',
        synonym: '꼭두각시',
      ),
      KoreanVocabularySenseLesson(
        gloss: '남이 시키는 대로 움직이는 사람입니다.',
        example: '그는 자기 생각 없이 움직이는 괴뢰가 되지 않으려고 했다.',
      ),
    ],
    '교도|3': [
      KoreanVocabularySenseLesson(
        gloss: '종교를 믿는 사람이나 그 무리입니다.',
        example: '그 절의 교도들은 새벽마다 마당을 쓸었다.',
      ),
    ],
    '교외|2': [
      KoreanVocabularySenseLesson(
        gloss: '학교의 밖입니다.',
        example: '교외 체험학습을 떠나기 전에 선생님이 안전 수칙을 안내했다.',
        synonym: '학교 밖',
      ),
    ],
    '교포|2': [
      KoreanVocabularySenseLesson(
        gloss: '다른 나라에 정착하여 그 나라 국민으로 사는 동포입니다.',
        example: '방학에 교포 사촌이 한국으로 찾아왔다.',
        synonym: '정착한 동포',
      ),
    ],
    '구비|3': [
      KoreanVocabularySenseLesson(
        gloss: '있어야 할 것을 빠짐없이 갖추는 일입니다.',
        example: '도서관은 새 학기 수업에 필요한 참고 도서를 구비했다.',
      ),
    ],
    '구애|2': [
      KoreanVocabularySenseLesson(
        gloss: '이성에게 사랑을 구하는 일입니다.',
        example: '소설 속 주인공은 마음에 둔 사람에게 구애를 했다.',
      ),
    ],
    '구애|3': [
      KoreanVocabularySenseLesson(
        gloss: '거리끼거나 얽매이는 일입니다.',
        example: '그는 형식에 구애받지 않고 자기 방식대로 그림을 그렸다.',
        synonym: '거리낌',
      ),
    ],
    '구호|4': [
      KoreanVocabularySenseLesson(
        gloss: '재난으로 어려운 사람을 도와 보호하는 일입니다.',
        example: '수해 마을에는 구호 물품이 트럭으로 도착했다.',
      ),
      KoreanVocabularySenseLesson(
        gloss: '병든 사람이나 다친 사람을 돌보고 치료하는 일입니다.',
        example: '보건 선생님은 다친 학생을 구호한 뒤 병원을 안내했다.',
      ),
    ],
  };
}
