import 'dart:math' as math;

import 'informatics_lab_specs.dart';

/// Pure, bounded toy models. No device data, files, network, or execution of learner code.
List<String> runInformaticsLab(InformaticsLabSpec spec, List<String> v) {
  if (v.length != spec.controls.length ||
      v.indexed.any(
        (field) => !spec.controls[field.$1].skip(1).contains(field.$2),
      )) {
    throw const FormatException('허용된 실습 입력을 골라 주세요.');
  }
  int n(int i) => int.parse(v[i]);
  List<int> ns(int i) => v[i].split(',').map(int.parse).toList();
  switch (spec.unit) {
    case 2:
      const records = {'정원.test': '192.0.2.10', '기록관.test': '192.0.2.20'};
      final address = records[v[0]];
      final hit = v[1] == '있음' && v[0] == '정원.test';
      return [
        '${v[0]} 조회 시작',
        '캐시: ${hit ? '기록 발견' : '기록 없음 (있는 캐시는 정원만 포함)'}',
        if (!hit) '가상 주소표에서 검색',
        address == null ? '미등록 주소: 연결할 주소가 없어요.' : '조회 성공: $address',
      ];
    case 3:
      final low = n(0) < n(1);
      final connected = v[2] == '연결';
      return [
        '토양 수분 ${n(0)}%, 기준 ${n(1)}%',
        connected ? '측정값을 제어기에 전송' : '연결이 끊겨 측정값 미수신',
        connected && low ? '급수 명령: 켜기' : '급수 명령: 없음',
      ];
    case 4:
      var on = v[1] == '켜짐';
      return [
        '처음: ${on ? '켜짐' : '꺼짐'} · 25 미만에서 켜고 35 초과에서 끔',
        for (final value in ns(0))
          '$value lx → ${(on = value < 25
                  ? true
                  : value > 35
                  ? false
                  : on) ? '켜짐' : '꺼짐'}',
      ];
    case 5:
      final preview = [
        for (var row = 0; row < math.min(n(1), 6); row++)
          List.generate(
            math.min(n(0), 8),
            (col) => row == 0 && col == 0 ? (v[3] == '파랑' ? '🟦' : '🟧') : '⬜',
          ).join(),
      ];
      final bits = n(0) * n(1) * n(2);
      return [
        '${n(0)} × ${n(1)} × ${n(2)}비트',
        ...preview,
        '원시 크기: $bits비트 (헤더·패딩·압축 제외)',
      ];
    case 6:
      final groups = RegExp(
        r'(.)\1*',
      ).allMatches(v[0]).map((m) => (m[1]!, m[0]!.length)).toList();
      return [
        '원본: ${v[0]}',
        '반복 쌍: ${groups.map((g) => '${g.$1}${g.$2}').join()}',
        '복원: ${groups.map((g) => List.filled(g.$2, g.$1).join()).join()}',
        '저장 모형: 원본 ${v[0].length * n(1)}비트 → 부호화 ${groups.length * (n(1) + n(2))}비트',
      ];
    case 7:
      String rotate(String word, int shift) => String.fromCharCodes(
        word.codeUnits.map((c) => (c - 65 + shift) % 26 + 65),
      );
      final changed = rotate(v[0], n(1));
      return [
        '교육용 치환 (실제 보안용 아님)',
        '원문: ${v[0]}',
        '${n(1)}칸 이동: $changed',
        '반대 방향으로 복원: ${rotate(changed, -n(1))}',
      ];
    case 8:
      final pop = ns(0);
      final source = [
        for (final (grade, size) in pop.indexed) ...List.filled(size, grade),
      ];
      final sample = v[2] == '한 학년'
          ? source.where((grade) => grade == 0).take(n(1))
          : (source..shuffle(math.Random(n(3)))).take(n(1));
      return [
        '모집단: 1·2·3학년 ${pop.join(' / ')}명',
        '표본: ${List.generate(3, (i) => sample.where((g) => g == i).length).join(' / ')}명',
        if (v[2] == '한 학년') '다른 학년 의견이 포함되지 않았어요.',
      ];
    case 9:
      final original = v[0].split(', ');
      Iterable<String> rows = original;
      if (v[1] == '결측 행 제외') rows = rows.where((r) => !r.endsWith('빈칸'));
      if (v[2] == '모든 열') rows = rows.toSet();
      return [
        '원본(보존): ${original.join(' / ')}',
        '처리 정책: ${v[1]} / ${v[2]}',
        '결과: ${rows.join(' / ')}',
        '0은 측정값이고 빈칸만 결측값이에요.',
      ];
    case 10:
      if (v[0] == '없음') return ['자료 없음: 평균과 중앙값을 계산하지 않아요.'];
      final xs = ns(0)..sort();
      final mid = xs.length ~/ 2;
      final median = (xs[(xs.length - 1) ~/ 2] + xs[mid]) / 2;
      final mean = xs.reduce((a, b) => a + b) / xs.length;
      final axis = v[2] == '자동' ? xs.last : 10;
      return [
        '${v[1]}그래프 · 0~$axis점',
        for (final (i, value) in xs.indexed)
          '${i + 1}번 | ${value > axis
              ? '축 범위 밖'
              : v[1] == '막대'
              ? List.filled((10 * value / axis).ceil(), '▮').join()
              : '${List.filled((10 * value / axis).round(), '·').join()}●'} ($value점)',
        '평균 ${mean.toStringAsFixed(1)}점 · 중앙값 ${median.toStringAsFixed(1)}점',
      ];
    case 11:
      final selected = v[0].split('·').toSet();
      final missing = v[1].split('·').toSet().difference(selected);
      return [
        '하위 과제: ${v[0]}',
        if (selected.containsAll(['예산', '장소'])) '의존 관계: 예산 → 장소 예약',
        if (selected.containsAll(['장소', '인력'])) '의존 관계: 장소 → 인력 배치',
        missing.isEmpty
            ? '필수 조건 충족. 다른 분해도 가능해요.'
            : '빠진 조건: ${missing.join(', ')}',
      ];
    case 12:
      return [
        '시작 → 판단(${v[0]})',
        if (v[0] == '참') ...[
          '참 → 처리',
          v[1] == '처리 후 종료' ? '처리 → 종료 도달' : '연결 오류: 종료 미도달',
        ],
        if (v[0] == '거짓') ...[
          (v[2] == '바로 종료' ? '거짓 → 종료 도달' : '거짓 → 시작 → 판단'),
          if (v[2] != '바로 종료') '이미 방문한 판단으로 돌아와 실행을 중지했어요.',
        ],
      ];
    case 13:
      return _sortTrace(ns(0), v[1], v[2] == '오름차순');
    case 14:
      final xs = ns(0);
      final target = n(1);
      final binary = v[2] == '이진';
      if (binary &&
          [
            for (var i = 1; i < xs.length; i++) xs[i] >= xs[i - 1],
          ].contains(false)) {
        return ['실행하지 않음: 이진 탐색 전 오름차순 정렬이 필요해요.'];
      }
      final trace = <String>['자료: ${xs.join('·')} / 목표 $target'];
      var index = -1, count = 0, lo = 0, hi = xs.length - 1;
      while (lo <= hi) {
        final mid = binary ? (lo + hi) ~/ 2 : lo;
        count++;
        trace.add('비교 $count: 위치 $mid 값 ${xs[mid]}');
        if (xs[mid] == target) {
          index = mid;
          break;
        }
        if (!binary || xs[mid] < target) {
          lo = mid + 1;
        } else {
          hi = mid - 1;
        }
      }
      return [
        ...trace,
        index < 0 ? '못 찾음 · $count회 비교' : '인덱스 $index에서 찾음 · $count회 비교',
      ];
    case 15:
      final op = v[1];
      final value = op == "x='4'"
          ? '4 (str)'
          : '${op == 'x=x+1' ? n(0) + 1 : n(0) * 2} (int)';
      return ['처음 x = ${n(0)} (int)', '오른쪽 계산: $op', 'x의 새 값: $value'];
    case 16:
      if (v[0] == 'print(2, 3)') return ['고정 예제 실행', '출력: 2 3'];
      if (v[0] == '입력 후 그대로 출력') {
        return ['가상 입력: ${v[1]}', '변수: ${v[1]} (str)', '출력: ${v[1]}'];
      }
      final x = int.tryParse(v[1]);
      return [
        '가상 입력: ${v[1]} (str)',
        if (x == null) '변환 오류: 정수로 읽을 수 없어요.' else '출력: ${x + 1}',
      ];
    case 17:
      final old = v[0] == '새 파일' ? null : v[0];
      final mode = v[1];
      return [
        '메모리 속 가상 파일만 사용',
        '이전: ${old ?? '없음'} · 모드 $mode',
        if (mode == 'r')
          old == null ? '읽기 오류: 파일 없음' : '읽은 값: $old (변경 없음)'
        else
          '파일 상태: ${mode == 'a' ? old ?? '' : ''}${v[2]}',
      ];
    case 18:
      final grid = v[0] == '[[1,2],[3,4]]'
          ? [
              [1, 2],
              [3, 4],
            ]
          : [
              [1, 2, 3],
              [4],
            ];
      final row = n(1), col = n(2);
      if (row >= grid.length || col >= grid[row].length) {
        return ['격자: $grid', '범위 오류: [$row][$col] 칸이 없어요.'];
      }
      final out = ['변경 전: $grid', '[$row][$col] = ${grid[row][col]}'];
      if (v[3] != '조회') {
        grid[row][col] = 9;
        out.add('변경 후: $grid');
      }
      return out;
    case 19:
      final ok = v[2] == '≥' ? n(0) >= n(1) : n(0) > n(1);
      return [
        '${n(0)} ${v[2]} ${n(1)} → ${ok ? '참' : '거짓'}',
        ok ? '출력: 합격' : '출력: 불합격',
      ];
    case 20:
      final start = n(0), stop = n(1), step = n(2);
      var sum = n(3), count = 0;
      if (step == 0) return ['오류: range의 간격은 0이 될 수 없어요.'];
      final out = ['초기 합: $sum'];
      for (var x = start; step > 0 ? x < stop : x > stop; x += step) {
        if (++count > 24) return [...out, '실행 한도에서 정지'];
        sum += x;
        out.add('i=$x → 합=$sum');
      }
      return [...out, '종료: $count회 · 합 $sum'];
    case 21:
      final x = n(0), mode = v[1];
      final inner = mode == 'double(x+1)' ? x + 1 : x;
      return [
        '호출: ${v[1]} · 바깥 x=$x',
        'double의 지역 매개변수 n=$inner → 반환 ${2 * inner}',
        if (mode == 'double(double(x))')
          '새 호출 n=${2 * inner} → 반환 ${4 * inner}',
        '최종 반환: ${mode == 'double(double(x))' ? 4 * inner : 2 * inner} (출력 명령 없음)',
      ];
    case 22:
      final scores = {'A': n(0), 'B': n(1)};
      final out = ['객체 #1 A: ${scores['A']}점 · 객체 #2 B: ${scores['B']}점'];
      scores[v[2]] = n(3);
      return [
        ...out,
        '${v[2]}만 수정',
        '객체 #1 A: ${scores['A']}점 · 객체 #2 B: ${scores['B']}점',
      ];
    case 23:
      final data = ns(1);
      final strict = v[0] == '점수 > 60';
      return [
        for (final x in data)
          '$x점: 예상 ${x >= 60 ? '합격' : '불합격'} / 실제 ${(strict ? x > 60 : x >= 60) ? '합격' : '불합격'} → ${strict && x == 60 ? '실패' : '통과'}',
        if (!data.contains(60)) '주의: 핵심 경계인 60점을 검사하지 않았어요.',
      ];
    case 24:
      return _agentTrace(v[0], ns(1));
    case 25:
      final shuffled = List.generate(n(0), (i) => i + 1)
        ..shuffle(math.Random(n(2)));
      final cut = n(0) * n(1) ~/ 100;
      final train = shuffled.take(cut).toSet();
      final eval = shuffled.skip(cut).toSet();
      if (v[3] == '평가 표본 재사용') train.add(eval.first);
      final overlap = train.intersection(eval);
      return [
        '훈련 ID: ${train.join('·')}',
        '평가 ID: ${eval.join('·')}',
        overlap.isEmpty
            ? '교집합 ∅ · 평가용 자료는 별도 유지'
            : '중복 발생: ${overlap.join(', ')} · 평가용 자료가 훈련에도 쓰였어요.',
      ];
    case 26:
      return _clusterTrace(v[0] != '두 점 무리', n(1), v[2] == '양 끝');
    case 27:
      final (normal, rare) = switch (v[0]) {
        '정상 99 / 이상 1' => (99, 1),
        '정상 7 / 이상 3' => (7, 3),
        _ => (10, 0),
      };
      // The two alert settings are alternative fixed, fictional outcomes
      // on the same test group, not results from fitting a model.
      final (fp, tp) = switch (v[1]) {
        '신중하게 경보' => (1, math.max(0, rare - 1)),
        '넉넉히 경보' => (2, rare),
        _ => (0, 0),
      };
      final tn = normal - fp;
      final fn = rare - tp;
      final accuracy = (100 * (tn + tp) / (normal + rare)).toStringAsFixed(0);
      final recall = rare == 0
          ? '미정의 (실제 이상 없음)'
          : '${(100 * tp / rare).toStringAsFixed(100 * tp % rare == 0 ? 0 : 1)}%';
      return [
        '실제 정상 → 예측 정상 $tn, 예측 이상 $fp (오탐)',
        '실제 이상 → 예측 정상 $fn (누락), 예측 이상 $tp',
        '정확도: $accuracy%',
        '이상 재현율: $recall',
        '누락 5점·오탐 1점이면 오류 비용 ${5 * fn + fp}점',
        '누락 1점·오탐 4점이면 오류 비용 ${fn + 4 * fp}점',
      ];
    case 28:
      final job = {
        '보건': '의료 데이터 분석',
        '환경': '환경 관측 데이터 분석',
        '문화': '전시 서비스 데이터 기획',
      }[v[0]]!;
      final task = {
        '통계': '가상 자료로 경향 비교하기',
        '시각화': '같은 자료를 두 그래프로 표현하기',
        '현장 설명': '자료 해석과 한계를 1분으로 설명하기',
      }[v[1]]!;
      return [
        '관심: ${v[0]} → 탐색 직무: $job',
        '필요 역량: ${v[1]}',
        '첫 학습 계획: $task',
        '예시 탐색 경로입니다. 취업을 예측하지 않아요.',
      ];
    case 29:
      return [
        '가상 자료: ${v[0]} · 대상: ${v[1]}',
        if (v[0] == '연락처 포함') '불필요한 연락처를 지우고 필요한 최소 권한부터 검토해요.',
        if (v[2] == '확인 전') '공유 전 업무 필요성과 승인 근거를 확인하세요.',
        if (v[1] == '모두에게 공개') '공개 범위가 넓어요. 더 좁은 대상으로 목적을 달성할 수 있나요?',
        '모형은 공유 여부에 대한 법적 판단을 대신하지 않아요.',
      ];
    case 30:
      return [
        '모의 상황: ${v[0]}',
        '선택: ${v[1]}',
        v[1] == '문자 안내를 그대로 따르겠다고 선택'
            ? '위험: 신원을 확인하지 않았어요. 실제 화면은 열지 않고 여기서 멈춰요.'
            : '안전한 방향: 메시지와 별도로 알려진 공식 경로에서 확인해요.',
        '실제 링크 방문·로그인·인증 정보 입력은 하지 않아요.',
      ];
    default:
      throw const FormatException('아직 제공하지 않는 실습입니다.');
  }
}

List<String> _sortTrace(List<int> values, String kind, bool ascending) {
  final a = [for (final (id, value) in values.indexed) (value: value, id: id)];
  bool after(int x, int y) => ascending ? x > y : x < y;
  String show() => a.map((x) => x.value).join('·');
  var comparisons = 0, swaps = 0, moves = 0;
  final out = ['시작: ${show()}'];
  void swap(int i, int j) {
    final x = a[i];
    a[i] = a[j];
    a[j] = x;
    swaps++;
  }

  if (kind == '버블') {
    for (var end = a.length - 1; end >= 1; end--) {
      for (var i = 0; i < end; i++) {
        comparisons++;
        if (after(a[i].value, a[i + 1].value)) swap(i, i + 1);
      }
      out.add('회전 ${a.length - end}: ${show()}');
    }
  } else if (kind == '선택') {
    for (var i = 0; i < a.length - 1; i++) {
      var best = i;
      for (var j = i + 1; j < a.length; j++) {
        comparisons++;
        if (after(a[best].value, a[j].value)) best = j;
      }
      if (i != best) swap(i, best);
      out.add('회전 ${i + 1}: ${show()}');
    }
  } else {
    for (var i = 1; i < a.length; i++) {
      final x = a[i];
      var j = i - 1;
      while (j >= 0) {
        comparisons++;
        if (!after(a[j].value, x.value)) break;
        a[j + 1] = a[j];
        moves++;
        j--;
      }
      if (j + 1 != i) {
        a[j + 1] = x;
        moves++;
      }
      out.add('회전 $i: ${show()}');
    }
  }
  return [
    ...out,
    '비교 $comparisons회 · 교환 $swaps회 · 직접 이동 $moves회 (조기 종료 없음)',
    '원래 인덱스: ${a.map((x) => x.id).join('·')}',
  ];
}

List<String> _agentTrace(String walls, List<int> goal) {
  final blocked = switch (walls) {
    '가운데 차단' => {(1, 1)},
    '위쪽 차단' => {(0, 1)},
    _ => {(0, 1), (1, 1), (2, 1)},
  };
  final queue = <List<(int, int)>>[
    [(0, 0)],
  ];
  final visited = {(0, 0)};
  while (queue.isNotEmpty) {
    final path = queue.removeAt(0);
    final (r, c) = path.last;
    if (r == goal[0] && c == goal[1]) {
      return [
        '규칙: 막히지 않은 이웃을 가까운 순서로 확인',
        ...path.map((p) => '이동: ${p.$1}행 ${p.$2}열'),
        '목표에 도착',
      ];
    }
    for (final (dr, dc) in [(0, 1), (1, 0), (0, -1), (-1, 0)]) {
      final next = (r + dr, c + dc);
      if (next.$1 >= 0 &&
          next.$1 < 3 &&
          next.$2 >= 0 &&
          next.$2 < 3 &&
          !blocked.contains(next) &&
          visited.add(next)) {
        queue.add([...path, next]);
      }
    }
  }
  return ['확인한 칸: ${visited.join(' → ')}', '장애물을 넘지 않으므로 갈 수 있는 경로가 없어요.'];
}

List<String> _clusterTrace(bool extra, int k, bool spread) {
  final points = <(double, double)>[
    (1, 1),
    (1, 2),
    (8, 8),
    (8, 9),
    if (extra) (4, 5),
  ];
  final centers = <(double, double)>[
    points[0],
    spread ? points[3] : points[1],
    if (k == 3) spread ? points[2] : points[3],
  ];
  double d2((double, double) a, (double, double) b) =>
      (a.$1 - b.$1) * (a.$1 - b.$1) + (a.$2 - b.$2) * (a.$2 - b.$2);
  final out = ['같은 축척 · 유클리드 거리 · 동률이면 작은 군집 번호'];
  for (var round = 1; round <= 3; round++) {
    final groups = List.generate(k, (_) => <(double, double)>[]);
    var error = 0.0;
    for (final point in points) {
      var best = 0;
      for (var i = 1; i < k; i++) {
        if (d2(point, centers[i]) < d2(point, centers[best])) best = i;
      }
      groups[best].add(point);
      error += d2(point, centers[best]);
    }
    out.add(
      '$round회: ${groups.indexed.map((g) => '${g.$1 + 1}번 ${g.$2}').join(' / ')}',
    );
    out.add('거리 제곱 합: ${error.toStringAsFixed(2)}');
    for (final (i, group) in groups.indexed) {
      if (group.isNotEmpty) {
        centers[i] = (
          group.fold(0.0, (x, p) => x + p.$1) / group.length,
          group.fold(0.0, (y, p) => y + p.$2) / group.length,
        );
      }
    }
    out.add(
      '새 중심(빈 군집은 유지): ${centers.map((p) => '(${p.$1.toStringAsFixed(1)}, ${p.$2.toStringAsFixed(1)})').join(' / ')}',
    );
  }
  return out;
}
