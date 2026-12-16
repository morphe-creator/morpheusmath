
import 'dart:io';
import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_concept_sources.g.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';

const d = 'docs/math/20261212_common_math2_review_export/';
const letters = ['①','②','③','④','⑤','⑥'];
String opt(int i) => i < letters.length ? letters[i] : '(${i+1})';

String figureText(ElemFigure figure) {
  final desc = <String>[];
  if (figure.caption case final String cap when cap.trim().isNotEmpty) desc.add(cap);
  if (figure is ElemPlaneFigure) {
    if (figure.points.isNotEmpty) desc.add('점 ${figure.points.join(', ')}');
    if (figure.dots.isNotEmpty) desc.add('표시점 ${figure.dots.map((e)=>'${e.name}(${e.x}, ${e.y})').join(', ')}');
    if (figure.lines.isNotEmpty) desc.add('직선 y = mx+b의 (m,b): ${figure.lines.join(', ')}');
    if (figure.verticals.isNotEmpty) desc.add('수직선 x = ${figure.verticals.join(', ')}');
    if (figure.circles.isNotEmpty) desc.add('원 (중심 x, 중심 y, 반지름): ${figure.circles.join(', ')}');
    if (figure.parabolas.isNotEmpty) desc.add('포물선 y = a(x-p)²+q의 (a,p,q): ${figure.parabolas.map((e)=>(e.a,e.p,e.q)).join(', ')}');
    if (figure.curves.isNotEmpty) desc.add('함수곡선 (형태, k, p, q, 부호): ${figure.curves.map((e)=>(e.kind.name,e.k,e.p,e.q,e.sign)).join(', ')}');
    if (figure.segs.isNotEmpty) desc.add('선분 ${figure.segs.map((e)=>'(${e.x1}, ${e.y1})→(${e.x2}, ${e.y2})').join(', ')}');
    if (figure.labels.isNotEmpty) desc.add('라벨 ${figure.labels.join(', ')}');
  } else if (figure is ElemVennFigure) {
    desc.add('전체집합 ${figure.universe}, 집합 ${figure.sets.join(', ')}, 영역 ${figure.regions}, 색칠 ${figure.shaded.join(', ')}');
  } else if (figure is ElemTableFigure) {
    desc.add([figure.header, ...figure.rows].map((r)=>r.join(' | ')).join(' / '));
  } else if (figure is ElemExternalFigure) {
    desc.add('${figure.name}: ${figure.args.join(', ')}');
  } else if (figure is ElemIneqLineFigure) {
    desc.add('수직선 ${figure.min}~${figure.max}, 구간 ${figure.from}~${figure.to} (끝점 포함: ${figure.fromClosed}, ${figure.toClosed})');
  }
  return desc.isEmpty ? '${figure.runtimeType}: 원본 그림에서 확인' : desc.join(' / ');
}

String normalized(String raw) => raw.replaceFirst('\uFEFF','').replaceAll('\r\n','\n').trimRight();

void main() {
  test('export current Common Math 2 concepts and representative practice from all registered stages', () {
    final units = high1Course.unitsForTerm(2);
    expect(units.map((u)=>u.id), ['h1-line','h1-circle','h1-set','h1-prop','h1-fn','h1-absfn']);
    final index = StringBuffer();
    var totalLessons=0, totalPrompts=0, totalStages=0, totalItems=0, totalGuides=0;
    for (final (uindex,u) in units.indexed) {
      final raw = normalized(elemConceptSources[u.id]!);
      final path = '${u.id}.md';
      expect(raw, normalized(File('docs/elementary_concepts/$path').readAsStringSync()), reason: u.id);
      expect(raw, normalized(File('assets/elementary_concepts/$path').readAsStringSync()), reason: u.id);
      final lessonTitles=RegExp(r'^@title (.+)$',multiLine:true).allMatches(raw).map((m)=>m.group(1)!).toList();
      final trees=RegExp(r'^@tree (.+)$',multiLine:true).allMatches(raw).map((m)=>m.group(1)!).toList();
      expect(trees, u.trees.map((t)=>t.id), reason:u.id);
      final prompts=RegExp(r'^물음:',multiLine:true).allMatches(raw).length;
      totalLessons+=lessonTitles.length; totalPrompts+=prompts;
      if (u.id=='h1-fn'){
        expect(raw, contains('x = 0이 세로 점근선이면'));
        expect(raw, contains('분모가 0인 곳과 분자 확인 → x의 계수 비'));
      }
      var stages=0, count=0, guides=0;
      final work=StringBuffer('공통수학2 · ${u.title} · 앱 출제 예시\n'
          '아래는 실제 연습·응용 단계의 생성기를 고정된 시드로 실행해, 각 단계의 서로 다른 대표 문항을 최대 3개씩 뽑은 검토용 표본입니다.\n'
          '그림 데이터는 텍스트로 별도 표시했습니다. 그래프 자체를 읽는 문항은 앱 화면과 함께 검토하세요.\n');
      for (final (tIndex,tree) in u.allTrees.indexed) {
        work.writeln('\n# ${tree.title} [${tree.id}]');
        for (final (sIndex,stage) in tree.stages.indexed){
          final r=Random(121200 + 101*uindex + 41*tIndex + 7*sIndex);
          final seen=<String>{};
          if(stages==0 && stage.title.isEmpty) fail('빈 단계명: ${tree.id}');
          stages++;
          work.writeln('\n## ${stage.title} [${stage.typeId}]');
          for (var i=0;i<32 && seen.length<3;i++){
            final q=stage.gen(r,i);
            expect(q.prompt.trim(),isNotEmpty,reason:stage.id);
            expect(q.answer.trim(),isNotEmpty,reason:stage.id);
            expect(q.explanation.trim(),isNotEmpty,reason:stage.id);
            expect(q.isCorrect(q.answer),isTrue,reason:stage.id);
            if (q.choices case final choices?) {
              expect(choices.where(q.isCorrect),hasLength(1),reason:'${stage.id}: ${q.prompt}');
            }
            final figKey=q.figure == null ? '' : figureText(q.figure!);
            if(!seen.add('${q.prompt}|${q.answer}|$figKey')) continue;
            count++;
            work.writeln('\n[${seen.length}] ${q.prompt}');
            if(figKey.isNotEmpty) work.writeln('그림 자료: $figKey');
            final choices=q.choices;
            if(choices!=null){
              for(final (j,choice) in choices.indexed){
                work.writeln('${opt(j)} $choice');
                final f=q.choiceFigures?[j];
                if(f!=null) work.writeln('   그림 보기: ${figureText(f)}');
              }
            }
            final answerIndex=choices?.indexWhere(q.isCorrect)??-1;
            work.writeln('정답: ${answerIndex==-1?'':opt(answerIndex)+' '}${q.answer}');
            work.writeln('해설: ${q.explanation}');
            if(q.solutionFigure case final f?) work.writeln('해설 그림: ${figureText(f)}');
            if(q.choiceFeedback case final feedback?) { 
              for(final entry in feedback.entries) {
                work.writeln('보기 반응 (${entry.key}): ${entry.value}');
              }
            }
            if(q.twoPass case final guide?){
              guides++;
              work.writeln('풀이 안내: ${guide.firstMove}');
              for(final step in guide.steps){
                work.writeln('  · ${step.ask} → ${step.choices[step.answer]} / ${step.ifRight}');
              }
              for(final alt in guide.alternatives) {work.writeln('  · 다른 풀이(${alt.name}): ${alt.how}');}
              if(guide.comparison case final c?) work.writeln('  · 비교: $c');
              if(guide.whyNot case final why?) work.writeln('  · 주의: $why');
            }
          }
          expect(seen,isNotEmpty,reason:stage.id);
        }
      }
      final n=(uindex+1).toString().padLeft(2,'0');
      final prefix='${n}_${u.title.replaceAll(RegExp(r'[<>:"/\\|?*]'),'').replaceAll(' ','_')}';
      File('$d${prefix}_개념대화.txt').writeAsStringSync('$raw\n');
      File('$d${prefix}_연습심화_문항예시.txt').writeAsStringSync(work.toString());
      index.writeln('$n. ${u.title} — 개념 ${lessonTitles.length}차시 · 본문 확인 $prompts개 · 앱 연습/응용 $stages단계 · 생성 예시 $count문항');
      for(final (i,title) in lessonTitles.indexed){index.writeln('   ${i+1}. $title');}
      index.writeln();
      totalStages+=stages; totalItems+=count; totalGuides+=guides;
    }
    final summary='현재 개발 앱 개념 원문 $totalLessons차시 · 대화 속 확인 $totalPrompts개 · 등록 연습/응용 $totalStages단계의 생성 문항 예시 $totalItems개 · 예시 중 별도 풀이 도움말 $totalGuides개';
    File('${d}00_집계.txt').writeAsStringSync('$summary\n\n$index');
    print(summary);
  });
}
