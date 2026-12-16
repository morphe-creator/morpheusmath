/// 그래프 · 도형 다시 보기(중3 m3-quadfn · m3-quadrel 에서 만들고, 중3 m3-trig · m3-circle 도형으로 넓힘).
///
/// - 문제 화면의 [문제 | 도형] 단추는 그림이 포물선 그래프이면 [문제 | 그래프]로 이름만 바꾼다([elemFigureTabLabel]).
/// - 개념 화면에서 설명이 다음 장면 · 다음 Step으로 이어져 그림이 화면에서 사라지면(계산 줄이 칠판을 차지하거나,
///   그림 없는 물음 틀이거나, 다른 그림이 나올 때) 아래 줄에 [그래프] 또는 [도형] 단추를 띄워 직전 그림을 확대창으로 다시 본다([elemFigureRecall]).
/// - 다시 볼 그림: 포물선 그래프(모든 트리)와 중1~중3 도형 단원 트리의 도형 그림([elemIsGeometryFigure]).
///   중3 1학기(수 · 식 단원의 넓이 모형 등)는 그대로 둔다.
/// - 중3 통계(m3-stat): 문제 화면 단추는 표이면 [문제 | 자료], 막대 · 히스토그램 · 꺾은선 · ○ 그래프 · 산점도 · 상자그림이면
///   [문제 | 그래프]. 개념 화면에서는 [elemStatRecallTrees] 트리의 표 · 그래프를 [자료] · [그래프] 단추로 다시 본다.
/// 수직선 등 다른 그림에는 아무것도 바꾸지 않는다.
library;

import 'dart:math' as math;

import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_lesson.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_page_types.dart';

/// 이차함수 그래프(포물선이 있는 좌표평면)인지.
bool elemIsGraph(ElemFigure? f) => f is ElemPlaneFigure && f.parabolas.isNotEmpty;

/// 통계 그림(표 · 막대 · 히스토그램 · 꺾은선 · ○ 그래프 · 산점도 · 상자그림)인지.
bool elemIsStatFigure(ElemFigure? f) =>
    f is ElemTableFigure ||
    f is ElemBarGraphFigure ||
    f is ElemLineGraphFigure ||
    f is ElemGraphFigure ||
    f is ElemScatterFigure ||
    f is ElemBoxPlotFigure;

/// 문제 화면 그림 단추 이름: 포물선 그래프 · 통계 그래프이면 '그래프', 표이면 '자료', 아니면 '도형'.
String elemFigureTabLabel(ElemFigure? f) => f is ElemTableFigure
    ? '자료'
    : (elemIsGraph(f) || elemIsStatFigure(f) ? '그래프' : '도형');

/// 틀 [type] 의 페이지에 지금 보이는 그림.
/// 그림 틀(인포그래픽 · 비교 · 그림 객관식 · 그림 주관식)은 페이지 그림, 그림 없는 물음 틀과 시작 틀은 없음, 나머지(대화 · 보충)는 칠판 그림.
ElemFigure? elemShownFigure(String? type, {required ElemFigure? stepFigure, required ElemFigure? boardFigure}) {
  final t = ElemPageTypes.resolve(type);
  if (t == ElemPageTypes.infographic || t == ElemPageTypes.compare || t == ElemPageTypes.choiceFigure || t == ElemPageTypes.inputFigure) {
    return stepFigure;
  }
  if (t == ElemPageTypes.choice || t == ElemPageTypes.input || t == ElemPageTypes.intro) return null;
  return boardFigure;
}

/// 도형 다시 보기 · 단계 간 참고 도형 유지를 쓰는 트리 이름 앞부분(중1~중3 도형 단원).
const List<String> elemGeoRecallTrees = [
  '중1-도형',
  '중1-작도',
  '중1-평면',
  '중2-삼각형',
  '중2-사각형',
  '중2-닮음',
  '중2-피타고라스',
  '중3-삼각비',
  '중3-원의성질',
];

/// 중등 도형 개념 화면에 쓰는 도형 그림인지.
bool elemIsGeometryFigure(ElemFigure? f) =>
    f is ElemGeoFigure ||
    f is ElemLinesFigure ||
    f is ElemAngleFigure ||
    f is ElemCircleFigure ||
    f is ElemPolyFigure ||
    f is ElemCuboidFigure ||
    f is ElemSolidFigure ||
    f is ElemNetFigure;

/// 표 · 그래프 다시 보기를 쓰는 트리 이름 앞부분(중3 통계).
const List<String> elemStatRecallTrees = ['중3-통계'];

/// 다시 볼 수 있는 그림인지: 포물선 그래프, [elemGeoRecallTrees] 트리의 도형 그림, [elemStatRecallTrees] 트리의 표 · 그래프.
bool elemRecallable(ElemFigure? f, {String treeId = ''}) =>
    elemIsGraph(f) ||
    (elemIsGeometryFigure(f) && elemGeoRecallTrees.any(treeId.startsWith)) ||
    (elemIsStatFigure(f) && elemStatRecallTrees.any(treeId.startsWith));

/// 같은 수업(트리)에서 이전 Step의 도형을 참고용으로 이어서 보여줄지.
bool elemCarryGeometryFigure(String treeId) => elemGeoRecallTrees.any(treeId.startsWith);

/// 다시 보기 단추 · 확대창 이름: '그래프' · '자료' · '도형'.
String elemRecallLabel(ElemFigure f) => elemFigureTabLabel(f);

/// 다시 띄울 직전 그림. 지금 보이는 그림 [shown] 이 다시 볼 수 있는 그림이면(이미 화면에 있으니) null.
/// 아니면 [track] 의 [step] 번째 페이지에서 [beat] 장면까지 거꾸로, 그다음 앞 페이지들을 거꾸로 훑어 가장 가까운 그림을 돌려준다.
ElemFigure? elemFigureRecall(List<ElemConceptStep> track, int step, int beat, {required ElemFigure? shown, String treeId = ''}) {
  bool ok(ElemFigure? f) => elemRecallable(f, treeId: treeId);
  if (ok(shown) || step < 0 || step >= track.length) return null;
  final cur = track[step].beats;
  for (var i = math.min(beat, cur.length - 1); i >= 0; i--) {
    if (ok(cur[i].figure)) return cur[i].figure;
  }
  for (var s = step - 1; s >= 0; s--) {
    final bs = track[s].beats;
    for (var i = bs.length - 1; i >= 0; i--) {
      if (ok(bs[i].figure)) return bs[i].figure;
    }
  }
  return null;
}

/// 그래프만 다시 보기(이차함수 단원 그대로). [elemFigureRecall] 에서 도형을 뺀 것.
ElemFigure? elemGraphRecall(List<ElemConceptStep> track, int step, int beat, {required ElemFigure? shown}) =>
    elemFigureRecall(track, step, beat, shown: shown);
