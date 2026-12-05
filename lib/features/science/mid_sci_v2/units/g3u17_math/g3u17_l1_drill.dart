/// 1차시 문제 노드: 자료 다섯 개 · O/X 유형 13개 · 실전(호롱이 예제 + 생성 문제 + 두 번 풀이 2개).
///
/// O/X 문장은 중3 내신 · 학습지에서 자주 묻는 꼴을 바탕으로 새로 쓴 것이다(출처 목록은
/// content/g3u17_lesson1_problems.md 끝). 수는 [U17Flow] · [kU17Cup] · [kU17Co2] · [kU17Sea] · [kU17Ice] 에서
/// 꺼내고, 참 · 거짓은 그 수로 계산한다.
library;

import 'dart:math';

import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart' show ElemProblem;
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_two_pass.dart';

import '../../template/exam_page.dart' show kSciExamType, kSciGndChoices;
import '../../template/drill_spec.dart';
import 'g3u17_figures.dart';

T _pick<T>(Random r, List<T> xs) => xs[r.nextInt(xs.length)];
bool _coin(Random r) => r.nextBool();

ElemExternalFigure _flow(U17Flow f, {String hide = 'none', String hl = 'none'}) => ElemExternalFigure('u17_flow', args: [f.id, hide, hl]);
const _layers = ElemExternalFigure('u17_layers', args: ['full']);
const _co2 = ElemExternalFigure('u17_co2');
const _cup = ElemExternalFigure('u17_cup', args: ['20', '30', 'ab']);
const _warm = ElemExternalFigure('u17_warm');

/// 참이면 [t], 거짓이면 [f] 문장을 고른다(풀이는 둘 다 같은 근거).
DrillOx _tf(Random r, String t, String f, String why, {ElemFigure? fig}) {
  final ok = _coin(r);
  return DrillOx(ok ? t : f, ok, why, figure: fig);
}

/// 수 하나를 맞게 · 틀리게 넣는다.
DrillOx _num(Random r, int truth, List<int> wrong, String Function(int v) text, String why, {ElemFigure? fig}) {
  final ok = _coin(r);
  final ws = [for (final w in wrong) if (w != truth) w];
  final v = ok || ws.isEmpty ? truth : _pick(r, ws);
  return DrillOx(text(v), v == truth, why, figure: fig);
}

// ───────────────────────── 자료 1 · 지구의 에너지 흐름 ─────────────────────────

String _surfEq(U17Flow f) => '${f.as_} + ${f.back} = ${f.sAtm} + ${f.sSp} + ${f.conv} + ${f.lat}';
String _atmEq(U17Flow f) => '${f.aa} + ${f.sAtm} + ${f.conv} + ${f.lat} = ${f.back} + ${f.aSp}';
String _earthEq(U17Flow f) => '${f.aa} + ${f.as_} = ${f.sSp} + ${f.aSp}';

/// 유형 1: 지구 전체의 수지(흡수 = 방출, 반사는 지구 복사가 아님).
DrillOx _tEarth(Random r) {
  const f = U17Flow.base;
  final why0 = '지구가 흡수한 양은 대기 ${f.aa} + 지표 ${f.as_} = ${f.absorbed}예요(100 − 반사 ${f.reflect}와 같아요). 복사 평형이라 우주로 내보내는 지구 복사도 ${f.sSp} + ${f.aSp} = ${f.earthRad}예요.';
  switch (r.nextInt(6)) {
    case 0:
      final g = _pick(r, [U17Flow.base, U17Flow.cloud, U17Flow.ice]);
      return _num(r, g.absorbed, [100, g.reflect, g.absorbed + 10, g.as_],
          (v) => '대기 · 구름 반사가 ${g.ra}, 지표 반사가 ${g.rs}일 때 지구가 흡수한 태양 복사 에너지는 $v이다.',
          '반사는 ${g.ra} + ${g.rs} = ${g.reflect}이에요. 흡수 = 100 − ${g.reflect} = ${g.absorbed}예요.',
          fig: _flow(g));
    case 1:
      return _num(r, f.earthRad, [100, 58, 30], (v) => '지구가 우주로 내보내는 지구 복사 에너지(지표 → 우주 + 대기 → 우주)는 $v이다.', why0, fig: _flow(f, hl: 'earth'));
    case 2:
      return const DrillOx('반사된 30도 지구가 우주로 내보내는 지구 복사 에너지에 들어간다.', false,
          '반사된 30은 지구가 흡수한 적이 없어서 지구 복사가 아니에요. 지구 복사는 지표 → 우주 12와 대기 → 우주 58을 더한 70이에요.');
    case 3:
      return _tf(r, '우주로 나가는 화살표(반사 25, 5와 지구 복사 12, 58)를 모두 더하면 들어온 태양 복사 100과 같다.',
          '우주로 나가는 화살표를 모두 더하면 70으로, 들어온 태양 복사 100보다 적다.', '25 + 5 + 12 + 58 = 100이에요. 지구 전체로 보면 들어온 100이 모두 다시 나가요.');
    case 4:
      return _tf(r, '지구 복사 에너지는 지표에서 우주로 바로 나가는 양보다 대기가 우주로 내보내는 양이 더 많다.',
          '지구 복사 에너지는 대부분 지표에서 우주로 바로 나간다.', '지표 → 우주는 12, 대기 → 우주는 58이에요. 대기가 내보내는 양이 훨씬 많아요.');
    default:
      return _tf(r, '지구는 흡수한 태양 복사 에너지만큼 지구 복사 에너지를 방출해서 평균 기온이 일정하다.',
          '지구는 흡수한 에너지보다 더 많이 방출하므로 평균 기온이 일정하다.', '$why0 방출이 더 많으면 지구는 식어 가요.');
  }
}

/// 빈칸 화살표와, 그 값을 구할 때 쓰는 층.
const _blankKeys = ['back', 'aSp', 'sAtm', 'sSp', 'lat', 'as', 'aa'];

(String layer, String hl, String work) _blankWork(U17Flow f, String k) => switch (k) {
      'back' => ('지표', 'surf', '지표: 나감 ${f.sAtm} + ${f.sSp} + ${f.conv} + ${f.lat} = ${f.surfOut}. 들어옴 ${f.as_} + ? = ${f.surfOut}이라 ? = ${f.surfOut} − ${f.as_} = ${f.back}'),
      'aSp' => ('대기', 'atm', '대기: 들어옴 ${f.aa} + ${f.sAtm} + ${f.conv} + ${f.lat} = ${f.atmIn}. 나감 ${f.back} + ? = ${f.atmIn}이라 ? = ${f.atmIn} − ${f.back} = ${f.aSp}'),
      'sAtm' => ('대기', 'atm', '대기: 나감 ${f.back} + ${f.aSp} = ${f.atmOut}. 들어옴 ${f.aa} + ? + ${f.conv} + ${f.lat} = ${f.atmOut}이라 ? = ${f.atmOut} − ${f.aa + f.conv + f.lat} = ${f.sAtm}'),
      'sSp' => ('지구 전체', 'earth', '지구 전체: 흡수 ${f.aa} + ${f.as_} = ${f.absorbed} = 방출 ? + ${f.aSp}이라 ? = ${f.absorbed} − ${f.aSp} = ${f.sSp}'),
      'lat' => ('지표', 'surf', '지표: 들어옴 ${f.as_} + ${f.back} = ${f.surfIn}. 나감 ${f.sAtm} + ${f.sSp} + ${f.conv} + ? = ${f.surfIn}이라 ? = ${f.surfIn} − ${f.sTot + f.conv} = ${f.lat}'),
      'as' => ('지구 전체', 'earth', '태양 복사 100 = 반사 ${f.reflect} + 대기 흡수 ${f.aa} + 지표 흡수 ?라서 ? = 100 − ${f.reflect} − ${f.aa} = ${f.as_}'),
      _ => ('지구 전체', 'earth', '태양 복사 100 = 반사 ${f.reflect} + 대기 흡수 ? + 지표 흡수 ${f.as_}라서 ? = 100 − ${f.reflect} − ${f.as_} = ${f.aa}'),
    };

/// 유형 2: 층별 수지로 빈칸 화살표 구하기.
DrillOx _tBlank(Random r) {
  final f = _pick(r, U17Flow.all);
  final k = _pick(r, _blankKeys);
  final (layer, _, work) = _blankWork(f, k);
  final t = f.value(k);
  return _num(r, t, [t + 2, t - 2, t + 4, t + 6, t - 5, 100 - t > 0 && 100 - t < 160 ? 100 - t : t + 10],
      (v) => '${f.id == 'base' ? '' : '(${f.name}) '}그림에서 ${kU17FlowNames[k]}(?)의 값은 $v이다.',
      '$layer의 들어온 양 = 나간 양으로 구해요. $work예요.',
      fig: _flow(f, hide: k));
}

/// 유형 3: 어느 층의 수지인가 · 화살표의 성질.
DrillOx _tWhich(Random r) {
  final f = _pick(r, [U17Flow.base, U17Flow.base, U17Flow.cloud, U17Flow.ice, U17Flow.ghg]);
  final eqs = [('지표', _surfEq(f)), ('대기', _atmEq(f)), ('지구 전체', _earthEq(f))];
  switch (r.nextInt(5)) {
    case 0:
    case 1:
      final (layer, eq) = _pick(r, eqs);
      final claim = _coin(r) ? layer : _pick(r, [for (final e in eqs) if (e.$1 != layer) e.$1]);
      final why = switch (layer) {
        '지표' => '지표로 들어오는 건 태양 복사 ${f.as_}와 대기의 재복사 ${f.back}, 나가는 건 지표 복사(${f.sAtm}, ${f.sSp}) · 전도 · 대류 ${f.conv} · 숨은열 ${f.lat}이에요. 그래서 이 식은 지표의 수지예요.',
        '대기' => '대기로 들어오는 건 태양 복사 ${f.aa} · 지표 복사 ${f.sAtm} · 전도 · 대류 ${f.conv} · 숨은열 ${f.lat}, 나가는 건 지표로 ${f.back} · 우주로 ${f.aSp}예요. 그래서 이 식은 대기의 수지예요.',
        _ => '왼쪽은 대기와 지표가 흡수한 태양 복사, 오른쪽은 우주로 나가는 지구 복사(${f.sSp}, ${f.aSp})예요. 그래서 이 식은 지구 전체의 수지예요.',
      };
      return DrillOx('「$eq」 식은 $claim의 에너지 수지를 나타낸다.', claim == layer, why, figure: _flow(f, hl: layer == '지표' ? 'surf' : layer == '대기' ? 'atm' : 'earth'));
    case 2:
      return _tf(r, '전도 · 대류와 숨은열은 지표의 에너지를 대기로 옮긴다.', '전도 · 대류와 숨은열은 대기의 에너지를 지표로 옮긴다.',
          '초록 화살표는 모두 지표에서 대기로 올라가요. 지표의 수지에서는 나가는 쪽, 대기의 수지에서는 들어오는 쪽에 들어가요.');
    case 3:
      return _tf(r, '지표는 태양에서 직접 받는 에너지보다 대기에서 되돌려 받는 에너지가 더 많다.', '지표가 받는 에너지는 태양에서 직접 오는 것이 대기에서 오는 것보다 많다.',
          '지표는 태양 복사 50, 대기의 재복사 94를 받아요. 대기에서 받는 양이 더 많아요.');
    default:
      return _tf(r, '대기는 태양 복사보다 지표에서 올라오는 에너지를 훨씬 더 많이 흡수한다.', '대기는 지표에서 올라오는 에너지보다 태양 복사를 더 많이 흡수한다.',
          '대기가 흡수하는 태양 복사는 20, 지표에서 올라오는 건 102 + 7 + 23 = 132예요. 대기는 주로 아래(지표)에서 데워져요.');
  }
}

/// 유형 4: 재복사 · 온실 효과 화살표, 대기의 있고 없음.
DrillOx _tGreen(Random r) {
  switch (r.nextInt(7)) {
    case 0:
      final pick = _pick(r, [('대기가 지표로 재복사하는 94', true), ('구름 · 대기에서 반사되는 25', false), ('지표에서 우주로 바로 나가는 12', false), ('전도 · 대류 7', false)]);
      return DrillOx('그림에서 온실 효과를 직접 보여 주는 화살표는 ${pick.$1}이다.', pick.$2,
          '온실 효과는 대기가 지표 복사를 흡수했다가 지표로 다시 내보내 지표를 더 따뜻하게 하는 현상이에요. 그래서 대기 → 지표 재복사 94가 온실 효과의 화살표예요.');
    case 1:
      return _tf(r, '지표가 방출한 복사 에너지 가운데 일부는 대기에 흡수되지 않고 우주로 바로 나간다.', '지표가 방출한 복사 에너지는 모두 대기에 흡수된다.',
          '지표 복사 114 가운데 102는 대기가 흡수하지만 12는 대기를 지나 우주로 바로 나가요.');
    case 2:
      return _tf(r, '대기가 없다면 지표는 재복사를 받지 못해 지금보다 낮은 온도에서 복사 평형을 이룬다.', '대기가 없다면 지표는 지금보다 높은 온도에서 복사 평형을 이룬다.',
          '대기가 없으면 되돌아오는 94가 사라져요. 지표가 받는 에너지가 줄어 더 낮은 온도에서 평형을 이뤄요. 대기가 없는 달이 그 예예요.');
    case 3:
      return _tf(r, '지표 복사 114가 지표가 흡수한 태양 복사 50보다 큰 까닭은 대기의 재복사 94를 함께 받기 때문이다.',
          '지표 복사 114가 지표가 흡수한 태양 복사 50보다 크므로 지표는 복사 평형을 이루지 못한다.',
          '지표는 50 + 94 = 144를 받고 114 + 7 + 23 = 144를 내보내요. 재복사까지 받으니 114를 내보내도 평형이 맞아요.');
    case 4:
      return _tf(r, '온실 효과가 있어도 지구는 복사 평형을 이룬다.', '온실 효과가 있으면 지구는 복사 평형을 이루지 못한다.',
          '온실 효과는 평형을 깨는 게 아니라, 평형이 이루어지는 온도를 높여요. 지구 전체로는 여전히 흡수 70 = 방출 70이에요.');
    case 5:
      return _tf(r, '달도 복사 평형을 이루지만, 대기가 거의 없어 온실 효과는 나타나지 않는다.', '달은 대기가 없어서 복사 평형을 이루지 못한다.',
          '대기가 없어도 흡수한 만큼 내보내면 복사 평형이에요. 달은 대기가 없어 재복사가 없으니 온실 효과가 없고, 밤낮 기온 차가 매우 커요.');
    default:
      return _tf(r, '지구 복사 에너지는 주로 적외선 형태로 방출된다.', '지구 복사 에너지는 주로 가시광선 형태로 방출된다.',
          '태양처럼 매우 뜨거운 물체는 가시광선을 많이 내지만, 지구처럼 온도가 낮은 물체는 주로 적외선을 내보내요. 온실 기체는 이 적외선을 잘 흡수해요.');
  }
}

/// 유형 5: 반사 · 흡수가 바뀔 때의 새 복사 평형.
DrillOx _tReflect(Random r) {
  switch (r.nextInt(6)) {
    case 0:
    case 1:
      final rr = _pick(r, [20, 25, 35, 40]);
      final up = rr < 30;
      final why = '흡수 = 100 − $rr = ${100 - rr}예요. 새 복사 평형에서는 흡수한 만큼 내보내니 지구 복사도 ${100 - rr}예요. 흡수가 ${up ? '늘어' : '줄어'} 평균 기온은 ${up ? '올라간' : '내려간'} 상태에서 평형을 이뤄요.';
      final fig = rr == 25 ? _flow(U17Flow.ice, hl: 'earth') : rr == 35 ? _flow(U17Flow.cloud, hl: 'earth') : _flow(U17Flow.base, hl: 'earth');
      return switch (r.nextInt(3)) {
        0 => _num(r, 100 - rr, [70, rr, 100, 100 - rr + 5], (v) => '반사가 30에서 $rr이 되면 지구가 흡수하는 태양 복사 에너지는 $v가 된다.', why, fig: fig),
        1 => _num(r, 100 - rr, [70, rr, 100 - rr - 5], (v) => '반사가 30에서 $rr이 된 뒤 새 복사 평형을 이루면, 지구가 내보내는 지구 복사 에너지는 $v이다.', why, fig: fig),
        _ => (() {
            final sayUp = _coin(r);
            return DrillOx('반사가 30에서 $rr이 되면 새 복사 평형에서 지구의 평균 기온은 전보다 ${sayUp ? '높다' : '낮다'}.', sayUp == up, why, figure: fig);
          })(),
      };
    case 2:
      return _tf(r, '빙하와 눈이 줄면 햇빛을 반사하는 양이 줄어 지구가 흡수하는 양이 늘어난다.', '빙하와 눈이 줄면 반사가 늘어 지구가 흡수하는 양이 줄어든다.',
          '흰 빙하 · 눈은 햇빛을 잘 반사해요. 줄어들면 반사가 줄고(예: 30 → 25), 흡수는 100 − 25 = 75로 늘어요.', fig: _flow(U17Flow.ice));
    case 3:
      return _tf(r, '구름이 늘어 반사가 35가 되면, 새 평형에서 지표 복사는 114보다 작아진다.', '구름이 늘어 반사가 35가 되면, 새 평형에서 지표 복사는 114보다 커진다.',
          '흡수가 65로 줄어 지표가 받는 에너지가 줄어요. 그림의 새 평형에서 지표 복사는 97 + 11 = 108로 114보다 작고, 지표 온도도 낮아요.', fig: _flow(U17Flow.cloud, hl: 'surf'));
    case 4:
      const f = U17Flow.ice;
      final t = f.surfIn;
      return _num(r, t, [144, t + 4, t - 6], (v) => '빙하 · 눈이 줄어 반사가 25가 된 새 평형에서, 지표가 받는 에너지(태양 복사 + 재복사)는 $v이다.',
          '지표가 받는 건 태양 복사 ${f.as_}와 재복사 ${f.back}라서 ${f.as_} + ${f.back} = $t예요. 나가는 ${f.sAtm} + ${f.sSp} + ${f.conv} + ${f.lat}도 $t으로 같아요.',
          fig: _flow(f, hl: 'surf'));
    default:
      final a = _pick(r, [15, 25]);
      return _num(r, 70 - a, [50, 70 - a + 5, a], (v) => '반사는 30 그대로이고 대기가 흡수하는 태양 복사가 20에서 $a로 바뀌면, 지표가 흡수하는 태양 복사는 $v가 된다.',
          '대기와 지표가 함께 흡수하는 양은 100 − 30 = 70 그대로예요. 지표 흡수 = 70 − $a = ${70 - a}예요.');
  }
}

/// 유형 6: 온실 기체가 늘 때의 변화.
DrillOx _tGhg(Random r) {
  const g = U17Flow.ghg, b = U17Flow.base;
  final fig = _flow(g);
  switch (r.nextInt(6)) {
    case 0:
      return _tf(r, '온실 기체가 늘면 대기가 지표로 재복사하는 에너지가 늘어난다.', '온실 기체가 늘면 대기가 지표로 재복사하는 에너지가 줄어든다.',
          '온실 기체가 지표 복사를 더 많이 흡수하고, 그만큼 지표로 더 많이 되돌려 보내요. 그림에서 ${b.back} → ${g.back}로 늘었어요.', fig: fig);
    case 1:
      return _tf(r, '온실 기체가 늘어도 지구가 흡수하는 태양 복사 에너지 70은 그대로다.', '온실 기체가 늘면 지구가 흡수하는 태양 복사 에너지가 크게 늘어난다.',
          '반사는 30 그대로라서 흡수한 태양 복사도 70 그대로예요. 바뀌는 건 지구 복사가 대기에 붙잡히는 양이에요.', fig: fig);
    case 2:
      return _num(r, 70, [76, 64, 80], (v) => '온실 기체가 늘어 새 복사 평형에 이르면, 지구가 우주로 내보내는 지구 복사 에너지는 $v이다.',
          '흡수가 70 그대로이니 새 평형에서도 방출은 70이에요. 그림에서 ${g.sSp} + ${g.aSp} = ${g.earthRad}예요. 다만 지표 온도는 더 높아요.', fig: _flow(g, hl: 'earth'));
    case 3:
      return _tf(r, '온실 기체가 늘면 지표 복사 가운데 우주로 바로 빠져나가는 양이 줄어든다.', '온실 기체가 늘면 지표 복사 가운데 우주로 바로 빠져나가는 양이 늘어난다.',
          '대기가 더 많이 흡수하니 대기를 그냥 지나가는 몫이 줄어요. 그림에서 ${b.sSp} → ${g.sSp}로 줄었어요.', fig: fig);
    case 4:
      return _tf(r, '온실 기체가 늘면 새 복사 평형은 지표 온도가 더 높은 상태에서 이루어진다.', '온실 기체가 늘면 새 복사 평형은 지표 온도가 더 낮은 상태에서 이루어진다.',
          '되돌아오는 에너지가 늘어 지표가 더 데워지고, 지표 복사가 ${b.sTot}에서 ${g.sTot}로 커진 뒤에야 다시 평형이 맞아요. 지표 복사가 크다는 건 지표가 더 뜨겁다는 뜻이에요.', fig: fig);
    default:
      return _tf(r, '온실 기체가 늘어나는 동안에는 잠시 흡수가 방출보다 많아 기온이 오른다.', '온실 기체가 늘어나는 동안에도 흡수와 방출은 늘 같아서 기온이 변하지 않는다.',
          '우주로 나가는 지구 복사가 잠깐 70보다 적어지면 남는 에너지만큼 기온이 올라요. 기온이 오르면 방출이 다시 늘어 70에서 새 평형을 이뤄요.', fig: fig);
  }
}

// ───────────────────────── 자료 2 · 높이에 따른 기온 ─────────────────────────

const _layerNames = ['대류권', '성층권', '중간권', '열권'];
String _layerAt(int km) => km < 11 ? '대류권' : km < 50 ? '성층권' : km < 80 ? '중간권' : '열권';
const _warmsUp = {'대류권': false, '성층권': true, '중간권': false, '열권': true};

DrillOx _tLayersRead(Random r) {
  switch (r.nextInt(5)) {
    case 0:
      return _tf(r, '이 그래프에서 높이는 세로축, 기온은 가로축이다.', '이 그래프에서 높이는 가로축, 기온은 세로축이다.',
          '높이에 따른 기온 그래프는 높이를 세로축에 두어요. 위로 갈수록 높은 곳이라 실제 대기처럼 읽을 수 있어요.');
    case 1:
      return _num(r, 3, [2, 4], (v) => '그래프에서 선이 꺾이는 곳은 $v군데이고, 꺾이는 곳이 층의 경계이다.',
          '선은 약 11 km, 50 km, 80 km에서 세 번 꺾여요. 꺾인 곳을 경계로 대기권이 네 층으로 나뉘어요.');
    case 2:
      final l = _pick(r, _layerNames);
      final up = _warmsUp[l]!;
      final say = _coin(r);
      return DrillOx('$l에서는 높이 올라갈수록 기온이 ${say ? '올라간다' : '내려간다'}.', say == up,
          '$l의 선은 위로 갈수록 ${up ? '오른쪽(높은 기온)' : '왼쪽(낮은 기온)'}으로 기울어요. 그래서 기온이 ${up ? '올라가요' : '내려가요'}. 기온이 올라가는 층은 성층권과 열권이에요.');
    case 3:
      final km = _pick(r, [5, 8, 20, 30, 40, 60, 70, 90, 100]);
      final l = _layerAt(km);
      final claim = _coin(r) ? l : _pick(r, [for (final x in _layerNames) if (x != l) x]);
      return DrillOx('지표에서 약 $km km 높이는 $claim에 속한다.', claim == l, '경계는 약 11 km, 50 km, 80 km예요. $km km는 $l이에요.');
    default:
      return _tf(r, '대기권에서 기온이 가장 낮은 곳은 중간권의 맨 위(약 80 km)이다.', '대기권에서 기온이 가장 낮은 곳은 지표 근처이다.',
          '중간권은 위로 갈수록 기온이 내려가서 맨 위(약 80 km)가 약 −90 °C로 가장 낮아요.');
  }
}

DrillOx _tLayersFeature(Random r) {
  switch (r.nextInt(7)) {
    case 0:
      final l = _pick(r, _layerNames);
      final t = l == '대류권' || l == '중간권';
      return DrillOx('$l에서는 대류가 일어난다.', t,
          '위가 차갑고 아래가 따뜻하면 대류가 일어나요. 위로 갈수록 기온이 내려가는 대류권과 중간권에서 대류가 일어나요. $l은 ${t ? '여기에 들어요' : '위로 갈수록 기온이 올라가서 대류가 거의 없어요'}.');
    case 1:
      final l = _pick(r, _layerNames);
      return DrillOx('$l에서는 구름 · 비 같은 기상 현상이 나타난다.', l == '대류권',
          '기상 현상은 대류가 일어나고 수증기도 있는 대류권에서만 나타나요.${l == '중간권' ? ' 중간권은 대류는 있지만 수증기가 거의 없어요.' : ''}');
    case 2:
      return _tf(r, '중간권은 대류가 일어나지만 수증기가 거의 없어 기상 현상이 나타나지 않는다.', '중간권은 대류가 일어나지 않아서 기상 현상이 나타나지 않는다.',
          '중간권도 위로 갈수록 기온이 내려가서 대류는 일어나요. 기상 현상이 없는 까닭은 수증기가 거의 없기 때문이에요.');
    case 3:
      return _tf(r, '성층권은 공기가 위아래로 잘 섞이지 않아 비행기 항로로 쓰이고, 옆으로 부는 바람은 있다.', '성층권에는 바람이 전혀 불지 않는다.',
          '성층권은 아래가 차갑고 위가 따뜻해 위아래로 잘 섞이지 않아요(대류가 거의 없음). 하지만 옆으로 부는 바람은 있어요.');
    case 4:
      final say = _pick(r, ['성층권', '중간권', '대류권']);
      return DrillOx('오존층은 $say에 있으며 태양의 자외선을 흡수한다.', say == '성층권',
          '오존층은 성층권(약 20 ~ 30 km)에 있어요. 자외선을 흡수해 성층권 위쪽의 기온을 높여요.');
    case 5:
      return _tf(r, '성층권에서 위로 갈수록 기온이 올라가는 까닭은 오존층이 자외선을 흡수하기 때문이다.',
          '성층권에서 위로 갈수록 기온이 올라가는 까닭은 지표의 열이 위로 올라오기 때문이다.',
          '지표에서 멀어지는데도 기온이 오르는 건 오존이 자외선을 흡수해 데우기 때문이에요.');
    default:
      final say = _pick(r, ['열권', '대류권', '성층권']);
      return DrillOx('오로라는 $say에서 나타난다.', say == '열권', '오로라는 공기가 매우 희박한 열권에서 나타나요. 열권은 낮과 밤의 기온 차도 커요.');
  }
}

// ───────────────────────── 자료 3 · 이산화 탄소와 평균 기온 ─────────────────────────

DrillOx _tCo2Read(Random r) {
  switch (r.nextInt(6)) {
    case 0:
    case 1:
      final i = r.nextInt(kU17Co2.length - 1);
      final j = i + 1 + r.nextInt(kU17Co2.length - 1 - i);
      final (y1, c1, _) = kU17Co2[i];
      final (y2, c2, _) = kU17Co2[j];
      final d = (c2 - c1).round();
      return _num(r, d, [d + 5, d - 5, d + 10], (v) => '$y1년부터 $y2년까지 이산화 탄소 농도는 약 $v ppm 늘었다.',
          '왼쪽 축으로 읽어요. $y1년 ${c1.round()} ppm, $y2년 ${c2.round()} ppm이라 ${c2.round()} − ${c1.round()} = $d ppm 늘었어요.');
    case 2:
      return _tf(r, '두 선은 세로축의 눈금이 서로 달라서, 선의 높이를 서로 비교하면 안 된다.', '평균 기온 선이 이산화 탄소 선보다 위에 있는 해에는 기온 변화가 농도 변화보다 크다.',
          '왼쪽 축은 ppm, 오른쪽 축은 °C예요. 단위와 눈금이 달라서 두 선의 높이 차이는 아무 뜻이 없어요. 선마다 자기 축으로 읽어요.');
    case 3:
      return _num(r, 1, [2, 3], (v) => '1960년부터 2020년까지 지구 평균 기온은 약 $v °C 올랐다.',
          '오른쪽 축으로 읽어요. 1960년 0.0, 2020년 1.0이라 약 1 °C 올랐어요.');
    case 4:
      return _tf(r, '1960년부터 1970년까지는 이산화 탄소 농도가 늘었지만 평균 기온 변화는 거의 없었다.', '이산화 탄소 농도가 늘어난 모든 10년 동안 평균 기온도 반드시 올랐다.',
          '1960년과 1970년의 기온 변화는 둘 다 0.0이에요. 길게 보면 함께 늘지만, 짧은 기간마다 똑같이 움직이지는 않아요.');
    default:
      return _tf(r, '이 그래프는 두 값이 함께 늘었음을 보여 주며, 그 까닭은 온실 효과로 설명한다.', '이 그래프만으로 이산화 탄소가 기온 상승의 유일한 원인임을 증명할 수 있다.',
          '함께 늘었다는 건 관계가 있다는 뜻이에요. 원인을 말하려면 온실 효과 같은 과학적 설명이 함께 있어야 해요.');
  }
}

DrillOx _tGases(Random r) {
  switch (r.nextInt(5)) {
    case 0:
      final say = _pick(r, ['수증기', '이산화 탄소', '메테인']);
      return DrillOx('대기 중에 가장 많은 온실 기체는 $say이다.', say == '수증기', '양이 가장 많은 온실 기체는 수증기예요. 이산화 탄소는 사람이 가장 많이 늘린 온실 기체예요.');
    case 1:
      return _tf(r, '같은 양일 때 메테인은 이산화 탄소보다 온실 효과가 더 크다.', '이산화 탄소가 주된 온실 기체로 꼽히는 까닭은 온실 효과가 가장 강한 기체이기 때문이다.',
          '같은 양이면 메테인의 효과가 더 커요. 이산화 탄소가 중요한 건 사람이 화석 연료를 태워 가장 많이 늘렸고 대기에 오래 머물기 때문이에요.');
    case 2:
      return _tf(r, '이산화 탄소는 사람이 화석 연료를 태워 가장 많이 늘렸고, 대기에 오래 머문다.', '이산화 탄소는 대기에 머무는 시간이 짧아서 금방 사라진다.',
          '이산화 탄소는 한번 늘면 대기에 오래 남아요. 그래서 줄이기 어렵고 중요하게 다뤄요.');
    case 3:
      return _tf(r, '질소와 산소는 온실 기체가 아니다.', '질소와 산소는 대표적인 온실 기체이다.',
          '대기의 대부분인 질소와 산소는 지구 복사(적외선)를 거의 흡수하지 않아 온실 기체가 아니에요. 수증기 · 이산화 탄소 · 메테인 등이 온실 기체예요.');
    default:
      return _tf(r, '숲이 줄면 광합성으로 흡수되는 이산화 탄소가 줄어 대기 중 농도가 늘어난다.', '숲이 줄어도 대기 중 이산화 탄소 농도와는 관계가 없다.',
          '식물은 광합성으로 이산화 탄소를 흡수해요. 숲이 줄면 흡수가 줄어 농도가 늘어요.');
  }
}

// ───────────────────────── 자료 4 · 복사 평형 실험 ─────────────────────────

DrillOx _tCupGraph(Random r) {
  switch (r.nextInt(6)) {
    case 0:
      final say = _coin(r);
      return DrillOx('A 구간에서 컵은 흡수하는 에너지가 방출하는 에너지보다 ${say ? '많다' : '적다'}.', say,
          'A 구간은 온도가 오르고 있어요. 들어오는 에너지가 나가는 것보다 많아야 온도가 올라요.');
    case 1:
      final c = _pick(r, [('흡수량과 방출량이 같다', true), ('에너지를 흡수만 한다', false), ('에너지를 흡수하지도 방출하지도 않는다', false), ('방출하는 에너지가 더 많다', false)]);
      return DrillOx('B 구간에서 컵은 ${c.$1}.', c.$2, 'B 구간은 온도가 일정해요. 컵은 계속 흡수하고 방출하는데, 두 양이 같아서 온도가 변하지 않아요(복사 평형).');
    case 2:
      return _num(r, 8, [4, 6, 2], (v) => '거리 20 cm일 때 컵의 온도가 일정해지기 시작한 때는 $v분이다.', '20 cm 그래프는 8분에 40 °C가 된 뒤로 더 오르지 않아요.');
    case 3:
      final d = _pick(r, [20, 30]);
      final t = u17CupTemp(d, 20).round();
      return _num(r, t, [d == 20 ? 32 : 40, 20, t + 5], (v) => '거리 $d cm일 때 복사 평형 온도는 약 $v °C이다.', '$d cm 그래프가 평평해진 높이를 읽으면 $t °C예요.');
    case 4:
      final t1 = _pick(r, [0, 2, 4]);
      final t2 = t1 + _pick(r, [2, 4]);
      final a = u17CupTemp(20, t1.toDouble()).round(), b = u17CupTemp(20, t2.toDouble()).round();
      return _num(r, b - a, [b - a + 2, b - a - 2, b - a + 4], (v) => '거리 20 cm일 때 $t1분부터 $t2분까지 온도가 $v °C 올랐다.', '$t1분 $a °C, $t2분 $b °C라서 $b − $a = ${b - a} °C 올랐어요.');
    default:
      return _tf(r, '처음 2분 동안 오른 온도가 그다음 2분 동안 오른 온도보다 크다.', '컵의 온도는 일정해질 때까지 같은 빠르기로 오른다.',
          '20 cm에서 0 ~ 2분은 8 °C, 2 ~ 4분은 6 °C, 4 ~ 6분은 4 °C 올라요. 온도가 높아질수록 방출이 늘어 점점 천천히 올라요.');
  }
}

DrillOx _tCupVar(Random r) {
  switch (r.nextInt(7)) {
    case 0:
      return _tf(r, '이 실험에서 적외선등은 태양, 컵은 지구에 해당한다.', '이 실험에서 적외선등은 지구, 컵은 태양에 해당한다.', '에너지를 보내는 적외선등이 태양, 받아서 데워지고 다시 내보내는 컵이 지구예요.');
    case 1:
      return _tf(r, '거리를 30 cm로 멀리하면 복사 평형 온도는 20 cm일 때보다 낮다.', '거리를 30 cm로 멀리하면 복사 평형 온도는 20 cm일 때보다 높다.',
          '멀어지면 컵이 받는 에너지가 줄어요. 그래서 32 °C처럼 더 낮은 온도에서 흡수 = 방출이 돼요.');
    case 2:
      return _tf(r, '거리를 멀리해도 시간이 지나면 컵의 온도는 일정해진다.', '거리를 멀리하면 컵은 복사 평형에 이르지 못한다.', '거리가 달라도 결국 흡수량 = 방출량이 되어 온도가 일정해져요. 평형 온도만 달라요.');
    case 3:
      return _tf(r, '적외선등을 더 가깝게 두면 더 높은 온도에서 복사 평형을 이룬다.', '적외선등을 더 가깝게 두면 더 낮은 온도에서 복사 평형을 이룬다.',
          '가까우면 받는 에너지가 많아져 더 뜨거워져야 그만큼 내보낼 수 있어요. 그래서 평형 온도가 높아요.');
    case 4:
      return _tf(r, '컵을 투명한 비닐로 감싸면 빠져나가는 에너지가 줄어 더 높은 온도에서 평형을 이룬다.', '컵을 투명한 비닐로 감싸면 평형 온도가 낮아진다.',
          '비닐이 대기처럼 에너지를 붙잡아 주는 온실 효과 모형이에요. 같은 등을 써도 평형 온도가 높아져요.');
    case 5:
      return _tf(r, '더 약한 적외선등으로 바꾸면 복사 평형 온도는 낮아진다.', '더 약한 적외선등으로 바꾸면 복사 평형 온도는 높아진다.', '받는 에너지가 줄면 더 낮은 온도에서 흡수 = 방출이 돼요.');
    default:
      return _tf(r, '검은 컵 대신 흰 컵을 쓰면 반사가 늘어 더 낮은 온도에서 평형을 이룬다.', '검은 컵 대신 흰 컵을 쓰면 더 높은 온도에서 평형을 이룬다.',
          '흰 컵은 에너지를 많이 반사해 흡수가 줄어요. 그래서 평형 온도가 낮아요. 실험에 검은 컵을 쓰는 까닭이에요.');
  }
}

// ───────────────────────── 자료 5 · 지구 온난화의 결과 ─────────────────────────

DrillOx _tWarm(Random r) {
  switch (r.nextInt(6)) {
    case 0:
      final i = r.nextInt(kU17Sea.length - 1);
      final j = i + 1 + r.nextInt(kU17Sea.length - 1 - i);
      final (y1, a) = kU17Sea[i];
      final (y2, b) = kU17Sea[j];
      return _num(r, b - a, [b - a + 5, b - a + 10, b - a - 5 > 0 ? b - a - 5 : b - a + 15], (v) => '$y1년부터 $y2년까지 평균 해수면은 약 $v cm 올라갔다.',
          '$y1년 $a cm, $y2년 $b cm라서 $b − $a = ${b - a} cm 올라갔어요.');
    case 1:
      return _tf(r, '2000 ~ 2020년에는 1900 ~ 1980년보다 해수면이 더 빨리 올라갔다.', '해수면은 1900년부터 2020년까지 늘 같은 빠르기로 올라갔다.',
          '1900 ~ 1980년은 80년에 10 cm(10년에 약 1.3 cm), 2000 ~ 2020년은 20년에 5 cm(10년에 2.5 cm)예요. 최근이 더 빨라요.');
    case 2:
      final i = r.nextInt(kU17Ice.length - 1);
      final j = i + 1 + r.nextInt(kU17Ice.length - 1 - i);
      final (y1, a) = kU17Ice[i];
      final (y2, b) = kU17Ice[j];
      return _num(r, a - b, [a - b + 1, a - b + 2], (v) => '$y1년부터 $y2년까지 9월 북극 바다 얼음은 약 $v백만 km² 줄었다.',
          '$y1년 $a, $y2년 $b(백만 km²)라서 $a − $b = ${a - b}${a - b == 0 ? '(변화 없음)' : '백만 km² 줄었어요'}.');
    case 3:
      return _tf(r, '해수면이 올라가는 까닭은 빙하가 녹아 바다로 흘러들고, 바닷물이 데워져 부피가 늘어나기 때문이다.', '해수면 상승은 바닷물의 온도와는 관계가 없다.',
          '빙하가 녹은 물이 더해지고, 데워진 바닷물은 부피가 늘어요. 두 가지가 함께 해수면을 높여요.');
    case 4:
      return _tf(r, '바다 얼음이 줄면 반사가 줄고 흡수가 늘어 온난화가 더 빨라질 수 있다.', '바다 얼음이 줄면 반사가 늘어 온난화가 느려진다.',
          '흰 얼음 대신 어두운 바다가 드러나면 햇빛을 더 많이 흡수해요. 기온이 오르고 얼음이 더 녹는 되먹임이 생겨요.');
    default:
      return _tf(r, '지구 온난화로 폭염 · 가뭄 · 집중 호우 같은 기상 이변이 잦아지고 생물이 사는 곳이 바뀐다.', '지구 온난화는 기온만 올릴 뿐 날씨나 생물에는 영향이 없다.',
          '기온이 오르면 물의 순환과 기후가 바뀌어 기상 이변이 잦아지고, 생물의 서식지도 북쪽 · 높은 곳으로 옮겨 가요.');
  }
}

// ───────────────────────── 유형 목록 ─────────────────────────

const _flowFig = ElemExternalFigure('u17_flow', args: ['base']);

final kU17DrillTypes = <String, List<DrillOxType>>{
  'flow': [
    const DrillOxType(id: 'earth', label: '지구 전체의 수지', example: '지구가 흡수한 태양 복사 에너지는 70이다. (O)', figure: _flowFig, next: _tEarth),
    const DrillOxType(id: 'blank', label: '층별 수지 빈칸 구하기', example: '그림에서 대기가 지표로 재복사한 양(?)의 값은 94이다. (O, 지표: 144 − 50)', figure: _flowFig, next: _tBlank),
    const DrillOxType(id: 'which', label: '어느 층의 수지인가', example: '「20 + 102 + 7 + 23 = 94 + 58」 식은 지표의 에너지 수지를 나타낸다. (X, 대기)', figure: _flowFig, next: _tWhich),
    const DrillOxType(id: 'green', label: '재복사 · 온실 효과 화살표', example: '지표가 방출한 복사 에너지는 모두 대기에 흡수된다. (X, 12는 우주로)', figure: _flowFig, next: _tGreen),
    const DrillOxType(id: 'reflect', label: '반사 · 흡수가 바뀔 때 새 복사 평형', example: '반사가 30에서 25가 되면 새 평형에서 지구 복사 에너지는 75이다. (O)', figure: _flowFig, next: _tReflect),
    const DrillOxType(id: 'ghg', label: '온실 기체가 늘 때의 변화', example: '온실 기체가 늘면 지구가 흡수하는 태양 복사 에너지가 크게 늘어난다. (X)', figure: _flowFig, next: _tGhg),
  ],
  'layers': [
    const DrillOxType(id: 'layers_read', label: '기온 그래프 읽기 · 층 구분', example: '지표에서 약 60 km 높이는 성층권에 속한다. (X, 중간권)', figure: _layers, next: _tLayersRead),
    const DrillOxType(id: 'layers_feature', label: '층마다의 특징', example: '중간권은 대류가 일어나지 않아서 기상 현상이 나타나지 않는다. (X)', figure: _layers, next: _tLayersFeature),
  ],
  'co2': [
    const DrillOxType(id: 'co2_read', label: '이중축 그래프 읽기', example: '1960년부터 2020년까지 이산화 탄소 농도는 약 90 ppm 늘었다. (O)', figure: _co2, next: _tCo2Read),
    const DrillOxType(id: 'gases', label: '온실 기체 바르게 구분하기', example: '대기 중에 가장 많은 온실 기체는 이산화 탄소이다. (X, 수증기)', figure: _co2, next: _tGases),
  ],
  'cup': [
    const DrillOxType(id: 'cup_graph', label: '실험 그래프 구간 해석', example: 'B 구간에서 컵은 에너지를 흡수만 한다. (X, 흡수 = 방출)', figure: _cup, next: _tCupGraph),
    const DrillOxType(id: 'cup_var', label: '거리 · 전등 · 덮개 등 조건 바꾸기', example: '거리를 30 cm로 멀리하면 복사 평형 온도는 20 cm일 때보다 높다. (X)', figure: _cup, next: _tCupVar),
  ],
  'warm': [
    const DrillOxType(id: 'warm', label: '온난화 결과 자료 읽기', example: '1980년부터 2020년까지 9월 북극 바다 얼음은 약 3백만 km² 줄었다. (O)', figure: _warm, next: _tWarm),
  ],
};

// ───────────────────────── 실전 ─────────────────────────

const _jamo = ['ㄱ', 'ㄴ', 'ㄷ'];

/// 보기 ㄱ · ㄴ · ㄷ 문제(옳은 것만 고르기). 문장 셋을 서로 다른 생성기에서 뽑는다.
ElemConceptStep _gnd(Random r, String title, String lead, List<DrillOx Function(Random)> gens, {ElemFigure? fig}) {
  late List<DrillOx> xs;
  var ans = '';
  for (var k = 0; k < 80; k++) {
    xs = [for (final g in gens) g(r)];
    final texts = {for (final x in xs) x.text};
    ans = [for (var i = 0; i < 3; i++) if (xs[i].isTrue) _jamo[i]].join(', ');
    if (texts.length == 3 && kSciGndChoices.contains(ans)) break;
  }
  if (!kSciGndChoices.contains(ans)) {
    // 같은 문장 세트의 ㄱ·ㄴ·ㄷ 자리만 바꿔 표준 선지에 맞는 정답을 만든다.
    outer:
    for (var a = 0; a < 3; a++) {
      for (var b = 0; b < 3; b++) {
        if (b == a) continue;
        final c = 3 - a - b;
        final cand = [xs[a], xs[b], xs[c]];
        final texts = {for (final x in cand) x.text};
        final a2 = [for (var i = 0; i < 3; i++) if (cand[i].isTrue) _jamo[i]].join(', ');
        if (texts.length == 3 && kSciGndChoices.contains(a2)) {
          xs = cand;
          ans = a2;
          break outer;
        }
      }
    }
  }
  const choices = kSciGndChoices;
  final why = drillJosa([for (var i = 0; i < 3; i++) '${_jamo[i]}. ${xs[i].isTrue ? 'O' : 'X'} — ${xs[i].explain}'].join('\n'));
  // 실전 배치(t3246u): 자료는 왼쪽 위, 〈보기〉 ㄱ · ㄴ · ㄷ 는 그 아래(폰은 「자료 | 보기·문제」 탭) — [kSciExamType].
  const q = '옳은 것만을 〈보기〉에서 있는 대로 고른 것은?';
  return ElemConceptStep(title: title, type: kSciExamType, fields: {
    'question': q,
    'bogi': drillJosa([for (var i = 0; i < 3; i++) '${_jamo[i]}. ${xs[i].text}'].join('\n')),
  }, beats: [
    ElemStepBeat(
      speech: lead,
      figure: fig ?? xs.first.figure,
      prompt: ElemStepPrompt(
        question: q,
        answer: ans,
        choices: choices,
        hint: '문장을 하나씩 O/X로 판단한 뒤 O만 모아요.',
        reveal: '답: $ans\n$why',
        reactions: {ans: '맞아요!\n$why'},
      ),
    ),
  ]);
}

ElemConceptStep _numStep(String title, String lead, ElemFigure? fig, String q, int ans, String hint, String why, {String fill = ''}) =>
    ElemConceptStep(title: title, beats: [
      ElemStepBeat(
        speech: lead,
        figure: fig,
        prompt: ElemStepPrompt(question: drillJosa(q), answer: '$ans', hint: hint, reveal: drillJosa(why), boardFill: fill, reactions: {'$ans': drillJosa('맞아요! $why')}),
      ),
    ]);

ElemConceptStep _choiceStep(String title, String lead, ElemFigure? fig, String q, String ans, List<String> wrong, String hint, String why, Random r) {
  final cs = [ans, ...wrong]..shuffle(r);
  return ElemConceptStep(title: title, beats: [
    ElemStepBeat(
      speech: lead,
      figure: fig,
      prompt: ElemStepPrompt(question: drillJosa(q), answer: ans, choices: cs, hint: hint, reveal: drillJosa(why), reactions: {ans: drillJosa('맞아요! $why')}),
    ),
  ]);
}

ElemLessonPlan _plan(String title, List<ElemConceptStep> steps) =>
    ElemLessonPlan(unitId: 'msci-g3u17', treeId: '중3-날씨와기후변화-1실전', title: title, steps: steps);

/// 두 번 풀이 ①: 빙하 · 눈이 줄어 반사 25 — 새 평형의 대기 → 우주.
DrillTwoPassPart _tpIce() {
  const f = U17Flow.ice;
  final fig = _flow(f, hide: 'aSp');
  return DrillTwoPassPart('빙하가 줄 때 새 복사 평형', problem: ElemProblem(
    prompt: '빙하 · 눈이 줄어 반사가 30에서 25(대기 · 구름 23, 지표 2)가 되었고, 지구는 새 복사 평형을 이루었어요. 대기가 흡수한 태양 복사는 20, 지표 복사 가운데 우주로 바로 나간 양은 13이에요. 대기가 우주로 방출하는 에너지(?)는 얼마일까요?',
    answer: '${f.aSp}',
    explanation: '흡수 = 100 − 25 = 75, 지구 복사 = 75 = 13 + ?, ? = 62예요.',
    figure: fig,
  ), guide: ElemTwoPass(
    kind: '반사가 바뀐 뒤의 층별 수지',
    asked: '새 복사 평형에서 대기 → 우주 화살표의 값을 물어요. 온도가 오르는지 묻는 게 아니라 수를 구하는 문제예요.',
    data: '반사 25(23 + 2), 대기 흡수 20, 지표 → 우주 13이 주어졌어요. 들어온 태양 복사는 늘 100이에요.',
    firstMove: '지구 전체의 수지부터 써요. 흡수한 양을 먼저 구하면, 우주로 나가는 지구 복사의 합을 알 수 있어요.',
    figure: fig,
    steps: [
      ElemTwoPassStep(
        ask: '지구가 흡수하는 태양 복사 에너지는 얼마일까요?',
        choices: ['70', '75', '100'],
        answer: 1,
        ifRight: '맞아요. 100 − 25 = 75예요.',
        ifWrong: '반사가 30이 아니라 25로 바뀌었어요. 100에서 새 반사를 빼요.',
        board: '흡수 = 100 − 25 = 75',
        explain: '들어온 100 가운데 반사 25를 빼면 흡수는 75예요. 빙하가 줄어 반사가 줄었으니 흡수가 70에서 75로 늘었어요.',
      ),
      ElemTwoPassStep(
        ask: '새 복사 평형에서 지구가 우주로 내보내는 지구 복사의 합은?',
        choices: ['70', '75', '100'],
        answer: 1,
        ifRight: '맞아요. 평형이면 흡수 75 = 방출 75예요.',
        ifWrong: '복사 평형에서는 흡수한 만큼 내보내요. 반사는 지구 복사에 넣지 않아요.',
        board: '지구 복사 = 흡수 = 75',
        explain: '복사 평형이니 흡수한 75만큼 지구 복사로 내보내요. 반사 25는 지구 복사가 아니라 따로 세요.',
      ),
      ElemTwoPassStep(
        ask: '지구 복사 75는 어떤 두 화살표의 합일까요?',
        choices: ['지표 → 우주 + 대기 → 우주', '지표 → 대기 + 대기 → 지표', '반사 + 대기 → 우주'],
        answer: 0,
        ifRight: '맞아요. 75 = 13 + ?, 뺄셈은 직접 해 봐요.',
        ifWrong: '우주로 나가는 빨간 화살표 두 개를 찾아요.',
        board: '75 = 지표 → 우주 13 + 대기 → 우주 ?',
        explain: '우주로 나가는 빨간 화살표는 지표 → 우주 13과 대기 → 우주 ?예요. 그래서 75 = 13 + ?, ? = 62예요. 대기의 수지(20 + 107 + 7 + 23 = 157 = 95 + 62)로도 확인할 수 있어요.',
      ),
    ],
    handoff: '대기의 수지로도 확인해 봐요. 대기로 들어오는 20 + 107 + 7 + 23과 나가는 95 + ?가 같아야 해요. 직접 구해 봐요.',
  ));
}

/// 두 번 풀이 ②: 온실 기체 증가 — 지표 → 우주 화살표와 지표 온도.
DrillTwoPassPart _tpGhg() {
  const f = U17Flow.ghg;
  final fig = _flow(f, hide: 'sSp');
  return DrillTwoPassPart('온실 기체가 늘 때 새 복사 평형', problem: ElemProblem(
    prompt: '온실 기체가 늘어 지구가 새 복사 평형을 이루었어요. 반사는 30 그대로이고, 대기가 우주로 방출하는 에너지는 61이에요. 지표 복사 가운데 우주로 바로 나가는 양(?)은 얼마일까요?',
    answer: '${f.sSp}',
    explanation: '흡수 = 100 − 30 = 70 = ? + 61, ? = 9예요.',
    figure: fig,
  ), guide: ElemTwoPass(
    kind: '온실 기체 증가와 층별 수지',
    asked: '새 평형에서 지표 → 우주 화살표의 값을 물어요.',
    data: '반사 30 그대로, 대기 → 우주 61이 주어졌어요. 온실 기체가 늘어도 들어온 100과 반사 30은 바뀌지 않아요.',
    firstMove: '지구 전체의 수지에서 흡수한 양과 지구 복사의 합이 같다는 것부터 써요.',
    figure: fig,
    steps: [
      ElemTwoPassStep(
        ask: '온실 기체가 늘어난 뒤 지구가 흡수하는 태양 복사는?',
        choices: ['70', '76', '61'],
        answer: 0,
        ifRight: '맞아요. 반사가 30 그대로라 흡수도 70이에요.',
        ifWrong: '온실 기체는 태양 복사의 반사를 바꾸지 않아요. 100 − 30을 해요.',
        board: '흡수 = 100 − 30 = 70',
        explain: '온실 기체는 주로 지구 복사(적외선)를 붙잡아요. 반사는 30 그대로라서 흡수한 태양 복사도 70 그대로예요.',
      ),
      ElemTwoPassStep(
        ask: '새 평형에서 지구 복사의 합과 빈칸을 구하는 식은?',
        choices: ['70 = ? + 61', '100 = ? + 61', '70 = ? − 61'],
        answer: 0,
        ifRight: '맞아요. 계산은 직접 해 봐요.',
        ifWrong: '지구 복사는 흡수와 같아요. 반사 30은 넣지 않아요.',
        board: '70 = 지표 → 우주 ? + 대기 → 우주 61',
        explain: '복사 평형이니 지구 복사도 70이에요. 70 = ? + 61, ? = 9예요. 지표 → 우주가 12에서 9로 줄었어요. 대기가 더 많이 붙잡기 때문이에요.',
      ),
      ElemTwoPassStep(
        ask: '지표 복사가 114에서 120으로 커졌어요. 지표 온도는 어떻게 되었을까요?',
        choices: ['높아졌다', '낮아졌다', '그대로다'],
        answer: 0,
        ifRight: '맞아요. 더 뜨거워야 더 많이 내보내요.',
        ifWrong: '물체는 뜨거울수록 복사 에너지를 더 많이 내보내요.',
        board: '지표 복사 114 → 120 ⇒ 지표 온도 상승',
        explain: '지표는 재복사를 100이나 받아서(94 → 100) 더 데워지고, 지표 복사가 120이 되어서야 50 + 100 = 120 + 7 + 23으로 평형이 맞아요. 그래서 지표 온도는 높아졌어요.',
      ),
    ],
    handoff: '지표의 수지로도 확인해 봐요. 50 + 100 = 111 + ? + 7 + 23에서 빈칸이 같은 값인지 직접 구해 봐요.',
  ));
}

/// 실전(호롱이 예제는 따로). 자료마다 3 ~ 4문제 + 두 번 풀이 2개 = 14개.
List<DrillPart> u17DrillPractice(Random r) {
  // 자료 1: 에너지 흐름
  final f = _pick(r, U17Flow.all);
  final k = _pick(r, ['back', 'aSp', 'sAtm', 'lat']);
  final (layer, hl, work) = _blankWork(f, k);
  final rr = _pick(r, [20, 25, 35, 40]);
  final p1 = _plan('실전 · 에너지 흐름', [
    _numStep('2번 · 층별 수지', '그림의 빈칸을 층별 수지로 구해 보세요.', _flow(f, hide: k),
        '${f.id == 'base' ? '' : '(${f.name}) '}그림에서 ${kU17FlowNames[k]}(?)의 값은 얼마일까요?', f.value(k), '$layer의 들어온 양과 나간 양이 같다는 식을 세워요.', '$work예요.'),
    _gnd(r, '3번 · ㄱㄴㄷ', '그림을 보고 문장을 하나씩 판단해 보세요.', [_tEarth, _tWhich, _tGreen], fig: _flow(U17Flow.base)),
    _choiceStep('4번 · 온실 효과 화살표', '화살표의 뜻을 떠올려 보세요.', _flow(U17Flow.base), '그림에서 온실 효과를 가장 직접 보여 주는 화살표는?',
        '대기 → 지표 재복사 94', ['구름 · 대기 반사 25', '지표 → 우주 12', '전도 · 대류 7'], '대기가 붙잡았다가 지표로 되돌려 보내는 화살표를 찾아요.',
        '온실 효과는 대기가 지표 복사를 흡수했다가 지표로 다시 내보내는 현상이라 대기 → 지표 94가 그 화살표예요.', r),
    _numStep('5번 · 반사가 바뀔 때', '반사가 바뀐 뒤의 새 평형을 생각해 보세요.', _flow(U17Flow.base, hl: 'earth'),
        '${rr < 30 ? '빙하와 눈이 줄어' : '구름이 늘어'} 반사가 30에서 $rr이 되었어요. 새 복사 평형에서 지구가 우주로 내보내는 지구 복사 에너지는 얼마일까요?',
        100 - rr, '흡수 = 100 − 반사, 평형이면 방출 = 흡수예요.', '흡수 = 100 − $rr = ${100 - rr}, 새 평형에서 방출도 ${100 - rr}예요. 흡수가 ${rr < 30 ? '늘어 기온이 오른' : '줄어 기온이 내려간'} 상태에서 평형을 이뤄요.',
        fill: '100 − $rr = ${100 - rr}'),
  ]);
  // 자료 2 · 3
  final km = _pick(r, [5, 30, 60, 90]);
  final i = r.nextInt(kU17Co2.length - 2);
  final (y1, c1, _) = kU17Co2[i];
  final (y2, c2, _) = kU17Co2.last;
  final p2 = _plan('실전 · 기온 분포와 이산화 탄소', [
    _choiceStep('7번 · 층 찾기', '그래프의 꺾인 곳을 기준으로 생각해 보세요.', _layers, '지표에서 약 $km km 높이는 어느 층일까요?', _layerAt(km),
        [for (final x in _layerNames) if (x != _layerAt(km)) x], '경계는 약 11 km, 50 km, 80 km예요.', '$km km는 ${_layerAt(km)}이에요.', r),
    _gnd(r, '8번 · ㄱㄴㄷ', '층마다의 특징을 떠올려 보세요.', [_tLayersRead, _tLayersFeature, _tLayersFeature], fig: _layers),
    _numStep('9번 · 농도 변화', '왼쪽 축으로 읽어요.', _co2, '$y1년부터 $y2년까지 이산화 탄소 농도는 몇 ppm 늘었을까요?', (c2 - c1).round(), '$y2년 값에서 $y1년 값을 빼요.',
        '${c2.round()} − ${c1.round()} = ${(c2 - c1).round()} ppm이에요.', fill: '${c2.round()} − ${c1.round()} = ${(c2 - c1).round()}'),
    _gnd(r, '10번 · ㄱㄴㄷ', '축과 온실 기체를 정확히 구분해 보세요.', [_tCo2Read, _tGases, _tGases], fig: _co2),
  ]);
  // 자료 4 · 5
  final p3 = _plan('실전 · 실험과 온난화', [
    _gnd(r, '12번 · ㄱㄴㄷ', '구간마다 흡수와 방출을 비교해 보세요.', [_tCupGraph, _tCupGraph, _tCupVar], fig: _cup),
    _choiceStep('13번 · 평형 온도 높이기', '컵이 받는 에너지와 빠져나가는 에너지를 생각해 보세요.', _cup, '컵의 복사 평형 온도를 더 높이는 방법은?', '적외선등을 10 cm로 더 가깝게 둔다',
        ['적외선등을 30 cm로 멀리 둔다', '더 약한 적외선등으로 바꾼다', '검은 컵을 흰 컵으로 바꾼다'], '받는 에너지가 늘어나는 쪽을 골라요.',
        '가까우면 받는 에너지가 늘어 더 높은 온도에서 흡수 = 방출이 돼요. 멀리 두기 · 약한 등 · 흰 컵은 모두 받는 에너지를 줄여요.', r),
    _numStep('14번 · 바다 얼음', '오른쪽 그래프로 읽어요.', _warm, '1980년부터 2020년까지 9월 북극 바다 얼음의 넓이는 몇 백만 km² 줄었을까요?', 3, '1980년 7, 2020년 4예요.',
        '7 − 4 = 3, 약 300만 km²가 줄었어요. 얼음이 줄면 반사가 줄어 온난화가 더 빨라질 수 있어요.', fill: '7 − 4 = 3'),
    _gnd(r, '15번 · ㄱㄴㄷ', '자료와 원인을 함께 생각해 보세요.', [_tWarm, _tWarm, _tGhg], fig: _warm),
  ]);
  return [
    DrillPlanPart('에너지 흐름', p1),
    _tpIce(),
    DrillPlanPart('기온 분포와 이산화 탄소', p2),
    _tpGhg(),
    DrillPlanPart('실험과 온난화', p3),
  ];
}

/// 1차시 문제 노드 데이터. [read] 는 원고(content/g3u17_lesson1_problems.md)의 Step 하나씩.
MathDrillSpec u17L1Drill(ElemLessonPlan Function() script) {
  ElemLessonPlan one(int i) {
    final p = script();
    final steps = [for (final s in p.steps) if (s.title.startsWith('Step') || s.type != 'intro') s];
    return ElemLessonPlan(unitId: p.unitId, treeId: p.treeId, title: p.title, steps: [steps[i]]);
  }

  return MathDrillSpec(
    data: [
      DrillData(id: 'flow', title: '지구의 에너지 흐름', read: () => one(0), types: kU17DrillTypes['flow']!),
      DrillData(id: 'layers', title: '높이에 따른 기온', read: () => one(1), types: kU17DrillTypes['layers']!),
      DrillData(id: 'co2', title: '이산화 탄소와 평균 기온', read: () => one(2), types: kU17DrillTypes['co2']!),
      DrillData(id: 'cup', title: '복사 평형 실험', read: () => one(3), types: kU17DrillTypes['cup']!),
      DrillData(id: 'warm', title: '지구 온난화의 결과', read: () => one(4), types: kU17DrillTypes['warm']!),
    ],
    warmup: () => one(5),
    practice: u17DrillPractice,
  );
}
