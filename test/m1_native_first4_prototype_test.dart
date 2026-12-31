import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_course.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_figure.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_figure_view.dart';

const ids=['M1-GEO-01-C','M1-GEO-02-C','M1-GEOX-A2','M1-PL-04-C'];
final sourceFile=File(r'C:\Users\janghwi\ai-commons\board\attachments\hongryeon-math-astra-m1-scripts-20261229\actual_type_samples.json');
final rows=(jsonDecode(sourceFile.readAsStringSync()) as List).cast<Map<String,dynamic>>();
ElemStage stage(String id)=>ElemCourses.forGrade(7)!.units.expand((u)=>u.allTrees).expand((t)=>t.stages).singleWhere((s)=>s.typeId==id);
Map<String,dynamic> source(String id)=>rows.singleWhere((r)=>r['typeId']==id);
ElemProblem example(String id)=>stage(id).gen(Random(20261229),0);
Map<String,dynamic> record(ElemProblem p,int seed,int slot)=>{'seed':seed,'slot':slot,'question':p.prompt,'answer':p.answer,'choices':p.choices,'explanation':p.explanation,'figureType':p.figure?.runtimeType.toString(),'figureCaption':p.figure?.caption,'solutionFigureType':p.solutionFigure?.runtimeType.toString(),'solutionFigureCaption':p.solutionFigure?.caption,'twoPassPresent':p.twoPass!=null};
Map<String,dynamic> payload(ElemFigure? f) {
 if(f is ElemGeoFigure)return {'class':'ElemGeoFigure','points':f.points.map((e)=>[e.$1,e.$2,e.$3]).toList(),'polygon':f.polygon,'segments':f.segments.map((e)=>[e.$1,e.$2]).toList(),'dashed':f.dashed.map((e)=>[e.$1,e.$2]).toList(),'ticks':f.ticks.map((e)=>[e.$1,e.$2,e.$3]).toList(),'sideLabels':f.sideLabels.map((e)=>[e.$1,e.$2,e.$3]).toList(),'angles':f.angles.map((e)=>[e.$1,e.$2,e.$3,e.$4]).toList(),'rightAngles':f.rightAngles.map((e)=>[e.$1,e.$2,e.$3]).toList(),'circles':f.circles.map((e)=>[e.$1,e.$2]).toList(),'dots':f.dots,'caption':f.caption};
 if(f is ElemCuboidFigure)return {'class':'ElemCuboidFigure','w':f.w,'d':f.d,'h':f.h,'cube':f.cube,'caption':f.caption};
 return {'class':f?.runtimeType.toString(),'caption':f?.caption};
}
void contract(String id,ElemProblem p) {
 expect(p.solutionFigure,isNull);
 expect(p.figure!.caption,isEmpty);
 if(id==ids[3]){
  final f=p.figure as ElemCuboidFigure;
  expect([f.w,f.d,f.h],['12 cm','3 cm','11 cm']);expect(p.answer,'396');return;
 }
 final g=p.figure as ElemGeoFigure;
 expect(g.circles,isEmpty);expect(g.polygon,isEmpty);
 if(id==ids[0]){
  expect(g.segments,[('A','B')]);expect(g.ticks,[('A','M',1),('M','B',1)]);
  expect(g.sideLabels,[('A','B','50 cm')]);expect(g.angles,isEmpty);
  final a=g.at('A')!,m=g.at('M')!,b=g.at('B')!;
  expect(m.$1,(a.$1+b.$1)/2);expect(m.$2,(a.$2+b.$2)/2);expect(p.answer,'25');
 } else if(id==ids[1]) {
  expect(g.sideLabels,isEmpty);expect(g.angles.map((e)=>e.$4),['a','b']);expect(p.answer,'14');
  expect(4*14+17,14+59);expect(4*14+17,73);
 } else {
  expect(g.sideLabels,isEmpty);expect(g.angles.map((e)=>e.$4),['65°']);expect(p.answer,'295');expect(360-65,295);
 }
}
// Review-only harness. Source object supplies public figure; private solution
// is not mounted until an explicit attempted step and a separate reveal.
class Prototype extends StatefulWidget {
 const Prototype(this.p,{super.key});
 final ElemProblem p;
 @override State<Prototype> createState()=>_PrototypeState();
}
class _PrototypeState extends State<Prototype>{
 int phase=0;
 Widget panel(Widget child)=>Card(margin:const EdgeInsets.all(8),child:Padding(padding:const EdgeInsets.all(10),child:child));
 Widget left()=>panel(Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
  Text(widget.p.prompt,key:const ValueKey('source-prompt'),style:const TextStyle(fontSize:17,fontWeight:FontWeight.w600)),
  const SizedBox(height:12),
  SizedBox(height:190,child:ElemFigureView(widget.p.figure!,key:const ValueKey('given-figure'),showCaption:false,hideComputedLabels:true,nativeLabelFontFamily:'ElemKoK')),
  if(phase==2)...[const Divider(),Text('정답: ${widget.p.answer}',key:const ValueKey('private-answer')),Text(widget.p.explanation,key:const ValueKey('private-explanation')),if(widget.p.solutionFigure!=null)SizedBox(height:190,child:ElemFigureView(widget.p.solutionFigure!,key:const ValueKey('post-figure'),showCaption:false))],
 ]));
 Widget right()=>panel(Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
  const Text('호롱이랑 유형 알아보기',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
  const SizedBox(height:10),
  if(phase==0)...[const Text('그림과 문제를 읽고, 먼저 스스로 생각해 보자.'),const SizedBox(height:8),TextField(key:const ValueKey('try-field'),decoration:const InputDecoration(labelText:'나의 풀이',border:OutlineInputBorder())),const SizedBox(height:8),FilledButton(key:const ValueKey('try'),onPressed:()=>setState(()=>phase=1),child:const Text('스스로 풀어 봤어'))],
  if(phase==1)...[const Text('이제 원래 문제의 풀이를 확인할 수 있어.'),FilledButton(key:const ValueKey('reveal'),onPressed:()=>setState(()=>phase=2),child:const Text('풀이 보기'))],
  if(phase==2)...[const Text('정답과 조건을 다시 비교해 보자.'),OutlinedButton(key:const ValueKey('reset'),onPressed:()=>setState(()=>phase=0),child:const Text('다시 생각하기'))],
 ]));
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('수학 유형정리')),body:LayoutBuilder(builder:(_,c)=>c.maxWidth>=650?Row(crossAxisAlignment:CrossAxisAlignment.start,children:[Expanded(child:SingleChildScrollView(child:left())),Expanded(child:SingleChildScrollView(child:right()))]):SingleChildScrollView(child:Column(children:[left(),right()]))));
}
Future<void> shot(WidgetTester t,GlobalKey k,String name)async{
 await t.runAsync(()async{
  final b=k.currentContext!.findRenderObject() as RenderRepaintBoundary;
  final image=await b.toImage(pixelRatio:1);final bytes=await image.toByteData(format:ui.ImageByteFormat.png);
  File('m1_native_first4_render/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());image.dispose();
 });
}
Future<void> tap(WidgetTester t,String key)async{
 final f=find.byKey(ValueKey(key));await t.ensureVisible(f);await t.pumpAndSettle();await t.tap(f);await t.pumpAndSettle();expect(t.takeException(),isNull);
}
void main(){
 test('40 actual source samples parity and four exact native public fields',(){
  final evidence=[];
  for(final id in ids){
   final r=source(id),s=stage(id);expect(s.id,r['stageId']);
   for(final x in (r['samples'] as List)){
    final p=s.gen(Random(x['seed'] as int),x['slot'] as int);
    expect(record(p,x['seed'] as int,x['slot'] as int),x,reason:'$id/${x['slot']}');
    evidence.add({'id':id,'stageId':s.id,'source':x,'figure':payload(p.figure),'solutionFigure':payload(p.solutionFigure)});
   }
   contract(id,example(id));
  }
  expect(evidence.length,40);
  File('m1_native_first4_render/sample_parity.json').writeAsStringSync(const JsonEncoder.withIndent('  ').convert(evidence));
 });
 for(final size in [const Size(320,568),const Size(380,650),const Size(800,1024),const Size(844,390)]){
  for(final id in ids){
   testWidgets('$id native staged ${size.width}x${size.height}',(t)async{
    t.view.devicePixelRatio=1;t.view.physicalSize=size;addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);
    final f=FontLoader('ElemKoK')..addFont(rootBundle.load('assets/fonts/worksheet/GothicA1-Regular.ttf'));await f.load();
    final font=FontLoader('M1Native')..addFont(rootBundle.load('assets/fonts/worksheet/GothicA1-Regular.ttf'));await font.load();
    final p=example(id);contract(id,p);
    final k=GlobalKey();
    await t.pumpWidget(RepaintBoundary(key:k,child:MaterialApp(theme:ThemeData(fontFamily:'M1Native',colorSchemeSeed:Colors.teal),home:Prototype(p))));await t.pumpAndSettle();
    final fig=find.byKey(const ValueKey('given-figure'));
    expect(t.widget<ElemFigureView>(fig).figure,same(p.figure));
    expect(find.byKey(const ValueKey('private-answer')),findsNothing);expect(find.byKey(const ValueKey('private-explanation')),findsNothing);
    expect(find.byKey(const ValueKey('reveal')),findsNothing);expect(find.byKey(const ValueKey('post-figure')),findsNothing);
    expect(find.text(p.prompt),findsOneWidget);expect(find.textContaining('publicExampleTag'),findsNothing);
    final name='$id-${size.width.toInt()}';
    await shot(t,k,'$name-pre');
    await tap(t,'try');
    expect(find.byKey(const ValueKey('private-answer')),findsNothing);expect(find.byKey(const ValueKey('private-explanation')),findsNothing);
    await tap(t,'reveal');
    expect(find.text('정답: ${p.answer}'),findsOneWidget);expect(find.text(p.explanation),findsOneWidget);
    // source solution figure absent: never imply a teaching diagram exists.
    expect(find.byKey(const ValueKey('post-figure')),findsNothing);
    expect(t.widget<ElemFigureView>(fig).figure,same(p.figure));
    await t.ensureVisible(find.byKey(const ValueKey('private-answer')));await t.pumpAndSettle();await shot(t,k,'$name-post');
    await tap(t,'reset');expect(find.byKey(const ValueKey('private-answer')),findsNothing);expect(find.byKey(const ValueKey('reveal')),findsNothing);
    await t.pumpWidget(const SizedBox.shrink());await t.pumpAndSettle();expect(t.takeException(),isNull);
   });
  }
 }
}
