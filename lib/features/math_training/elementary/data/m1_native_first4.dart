import 'dart:math';
import 'elem_courses.dart';
import '../domain/elem_course.dart';
import '../domain/elem_figure.dart';

// Exact approved replay of four source seed/slot examples; all other figures fail closed.
// Do not accept caller-supplied geometry or expand this allowlist automatically.
const m1NativePrototypeIds={'M1-GEO-01-C','M1-GEO-02-C','M1-GEOX-A2','M1-PL-04-C'};
bool _same<T>(List<T> a,List<T> b)=>a.length==b.length&&List.generate(a.length,(i)=>a[i]==b[i]).every((x)=>x);
ElemProblem? m1NativeReplay(Map<String,dynamic> raw){
 final id=raw['typeId'];
 if(!m1NativePrototypeIds.contains(id)||raw['liveApproved']!=true)return null;
 final expected=raw['nativeSource'];
 if(expected is! Map||expected['seed']!=20261229||expected['slot']!=0)return null;
 final matches=ElemCourses.forGrade(7)!.units.expand((u)=>u.allTrees).expand((t)=>t.stages).where((s)=>s.typeId==id).toList();
 if(matches.length!=1||matches.single.id!=raw['stageId'])return null;
 final p=matches.single.gen(Random(20261229),0);
 if(p.prompt!=raw['pre']['prompt']||p.prompt!=expected['question']||p.answer!=raw['exampleAnswer']||p.answer!=expected['answer']||p.explanation!=expected['explanation']||p.choices!=null||expected['choices']!=null||p.twoPass!=null||expected['twoPassPresent']!=false||p.solutionFigure!=null||expected['solutionFigureType']!=null||expected['solutionFigureCaption']!=null||p.figure?.runtimeType.toString()!=expected['figureType']||p.figure?.caption!=''||expected['figureCaption']!='')return null;
 final f=p.figure;
 if(id=='M1-PL-04-C'){
  if(f is! ElemCuboidFigure||f.w!='12 cm'||f.d!='3 cm'||f.h!='11 cm'||f.cube||p.answer!='396')return null;
 }else{
  if(f is! ElemGeoFigure||f.polygon.isNotEmpty||f.circles.isNotEmpty||f.dashed.isNotEmpty||f.rightAngles.isNotEmpty)return null;
  if(id=='M1-GEO-01-C'){
   if(!_same(f.points,const [('A',0.0,0.0),('M',6.0,0.0),('B',12.0,0.0),('z',6.0,-5.4)])||!_same(f.dots,const ['A','M','B'])||f.segments.length!=1||f.segments.single!=('A','B')||f.ticks.length!=2||f.ticks[0]!=('A','M',1)||f.ticks[1]!=('M','B',1)||f.sideLabels.length!=1||f.sideLabels.single!=('A','B','50 cm')||f.angles.isNotEmpty||p.answer!='25')return null;
  }else if(id=='M1-GEO-02-C'){
   if(!_same(f.points,const [('O',0.0,0.0),('p',-4.019,2.974),('s',-4.019,-2.974),('q',4.019,-2.974),('t',4.019,2.974)])||!_same(f.segments,const [('p','q'),('s','t')])||!_same(f.dots,const ['O'])||f.sideLabels.isNotEmpty||f.ticks.isNotEmpty||!_same(f.angles,const [('p','O','s','a'),('q','O','t','b')])||p.answer!='14')return null;
  }else if(!_same(f.points,const [('O',0.0,0.0),('p',-4.217,2.686),('s',-4.217,-2.686),('q',4.217,-2.686),('t',4.217,2.686)])||!_same(f.segments,const [('p','q'),('s','t')])||!_same(f.dots,const ['O'])||f.sideLabels.isNotEmpty||f.ticks.isNotEmpty||!_same(f.angles,const [('p','O','s','65°')])||p.answer!='295')return null;
 }
 return p;
}
