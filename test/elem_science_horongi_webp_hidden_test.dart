import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/widgets/study_template/study_template.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_courses.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_science_models.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_concept_screen.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_practice_screen.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_speech.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_webp_slot.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Mute implements ElemSciSpeaker {
  @override Future<void> speak(String text,{double volume=1}) async {}
  @override Future<void> stop() async {}
}
class Sounds implements QuizSoundService {
  int count=0;
  @override Future<void> playCorrect() async { count++; }
  @override dynamic noSuchMethod(Invocation invocation)=>super.noSuchMethod(invocation);
}
Finder k(String id)=>find.byKey(ValueKey(id));
const safetyId='g1-senses-s5';
const rainbowId='s1-o4';
const soundId='g3-sound-s4';
const capturePath=r'C:\Users\janghwi\ai-commons\board\attachments\hongryeon-elem-science-art-20261230';
const stringphoneCapturePath=r'C:\Users\janghwi\ai-commons\board\attachments\hongryeon-science-stringphone-v6-candidate-20261231';
Future<void> capture(WidgetTester t,String name,{String folder=capturePath}) async {
  if(Platform.environment['SCIENCE_CAPTURE']!='1') return;
  await t.runAsync(()async {
    final b=t.renderObject<RenderRepaintBoundary>(k('science-capture'));
    final im=await b.toImage(pixelRatio:1);
    final bytes=(await im.toByteData(format:ui.ImageByteFormat.png))!;
    File('$folder/$name.png').writeAsBytesSync(bytes.buffer.asUint8List(bytes.offsetInBytes,bytes.lengthInBytes)); im.dispose();
  });
}
Future<void> settleScience(WidgetTester t) async { for(var i=0;i<6;i++){await t.pump(const Duration(milliseconds:100));} expect(t.takeException(),isNull); }
Future<void> verifyNarrowRead(WidgetTester t,List<Finder> fields,Finder exit,Finder advance) async {
  final pane=find.byType(StudyScrollPane);
  expect(pane,findsOneWidget);
  final scroll=find.descendant(of:pane,matching:find.byType(Scrollable));
  expect(scroll,findsOneWidget);
  final state=t.state<ScrollableState>(scroll),pos=state.position;
  expect(pos.maxScrollExtent,greaterThan(8));
  final first=<int>{},last=<int>{};
  for(var attempt=0;attempt<32;attempt++){
    final viewport=t.getRect(scroll);
    for(var i=0;i<fields.length;i++){
      expect(fields[i],findsOneWidget);
      final field=t.getRect(fields[i]);
      if(field.top>=viewport.top-1 && field.top<viewport.bottom) first.add(i);
      if(field.bottom<=viewport.bottom+1 && field.bottom>viewport.top) last.add(i);
    }
    expect(exit.hitTestable(),findsOneWidget);
    expect(advance.hitTestable(),findsOneWidget);
    if(pos.extentAfter<=1) break;
    await t.dragFrom(viewport.center,const Offset(0,-42));
    await settleScience(t);
  }
  expect(pos.extentAfter,lessThanOrEqualTo(1));
  expect(first.length,fields.length,reason:'Each text start is reachable by scrolling');
  expect(last.length,fields.length,reason:'Each text end is reachable by scrolling');
  expect(find.byType(StudyMoreBelowHint),findsNothing);
  expect(t.takeException(),isNull);
}
void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  test('approved G1/G3 WebP assets decode as 1024 square, correct map/no quiz hotspot',() async {
    for(final id in [safetyId,rainbowId,soundId]){
      final path=elemSciWebpFor(id)!;
      final f=await rootBundle.load(path);
      expect(f.lengthInBytes,lessThanOrEqualTo(150*1024));
      final codec=await ui.instantiateImageCodec(f.buffer.asUint8List(f.offsetInBytes,f.lengthInBytes));
      final frame=await codec.getNextFrame();expect(frame.image.width,1024);expect(frame.image.height,1024);frame.image.dispose();codec.dispose();
    }
    final s=elemSciHiddenObjectFor(safetyId)!;
    expect(s.asset,elemSciWebpFor(safetyId));
    expect(s.target.contains(const Offset(.924,.921)),true);
    final sound=elemSciHiddenObjectFor(soundId)!;
    expect(sound.asset,elemSciWebpFor(soundId));
    expect(sound.name,'분홍색 리본');
    expect(sound.target,const Rect.fromLTWH(.829,.663,.058,.055));
    expect(sound.target.contains(const Offset(.857,.686)),isTrue);
    expect(sound.target.contains(const Offset(.668,.519)),isFalse);
    expect(sound.target.contains(const Offset(.930,.414)),isFalse);
    final unit=ElemScienceCourses.grade3.units.singleWhere((u)=>u.steps.any((s)=>s.id==soundId));
    for(final p in unit.allProblems){expect(elemSciHiddenObjectFor(p.id),isNull,reason:p.id);}
    expect(elemSciHiddenObjectFor('g3-sound-s3'),isNull);
    expect(elemSciHiddenObjectFor(rainbowId),isNull);
    expect(elemSciHiddenObjectFor('unapproved'),isNull);
  });
  for(final size in [const Size(844,390),const Size(1280,800)]){
    testWidgets('actual concept screen optional hunt $size', (t)async{
      t.view.physicalSize=size;t.view.devicePixelRatio=1;addTearDown(t.view.reset);
      SharedPreferences.setMockInitialValues({StorageKeys.elemReadAloudEnabled:false});final prefs=await SharedPreferences.getInstance();final sound=Sounds();
      final out=Platform.environment['SCIENCE_CAPTURE']=='1';
      if(out) await t.runAsync(()async{final font=FontLoader('MopheScienceCapture')..addFont(rootBundle.load('assets/fonts/worksheet/GothicA1-Regular.ttf'));await font.load();});
      await t.pumpWidget(RepaintBoundary(key:const ValueKey('science-capture'),child:ProviderScope(overrides:[sharedPreferencesProvider.overrideWithValue(prefs),elemSciSpeakerProvider.overrideWithValue(Mute()),quizSoundServiceProvider.overrideWithValue(sound)],child:MaterialApp(theme:out?ThemeData(fontFamily:'MopheScienceCapture'):null,home:ElemScienceConceptScreen(unit:ElemScienceCourses.grade1.units.first)))));
      await t.pump(const Duration(milliseconds:500));
      for(var i=0;i<4;i++){await t.tap(k('elem-sci-concept-next'));await t.pump();await t.pump(const Duration(milliseconds:500));}
      expect(find.text('안전하게 관찰해요'),findsOneWidget);
      expect(k('elem-sci-hidden-object-image'),findsNothing);
      expect(k('elem-sci-hunt-invitation'),findsNothing);
      await t.tap(k('elem-sci-concept-finish'));await t.pump();await t.pump(const Duration(milliseconds: 500));
      expect(k('elem-sci-hunt-invitation'),findsOneWidget);
      expect(k('elem-sci-hidden-object-hit'),findsNothing);
      await capture(t,'safety-invitation-${size.width.toInt()}');
      await t.tap(k('elem-sci-hunt-start'));await t.pump();await t.pump(const Duration(milliseconds: 500));
      final pic=k('elem-sci-hidden-object-image');
      expect(pic,findsOneWidget);
      await t.runAsync(()async{await precacheImage(AssetImage(elemSciWebpFor(safetyId)!),t.element(pic));});
      await t.pumpAndSettle();
      expect(k('elem-sci-hidden-object-hit'),findsOneWidget);
      final imageRect=t.getRect(pic),hit=t.getRect(k('elem-sci-hidden-object-hit'));
      expect(imageRect.contains(hit.center),true);
      await capture(t,'safety-square-${size.width.toInt()}');
      await t.tapAt(imageRect.center);await t.pumpAndSettle();
      expect(sound.count,0);expect(k('elem-sci-hidden-object-correct'),findsNothing);
      await t.tap(k('elem-sci-hidden-object-hint'));await t.pumpAndSettle();
      expect(k('elem-sci-hidden-object-hint-ring'),findsOneWidget);expect(sound.count,0);
      await t.tapAt(hit.center);await t.pumpAndSettle();
      expect(sound.count,1);expect(k('elem-sci-hidden-object-correct'),findsOneWidget);
      await t.tapAt(hit.center);await t.pumpAndSettle();expect(sound.count,1);
      expect(k('elem-sci-hunt-continue').hitTestable(),findsOneWidget);
      await capture(t,'safety-found-${size.width.toInt()}');
      expect(k('elem-sci-hunt-decline').hitTestable(),findsOneWidget);
      expect(sound.count,1);
      expect(t.takeException(),isNull);
    });
  }
  for(final size in [const Size(640,360),const Size(844,390),const Size(1280,800)]){
    testWidgets('grade3 approved stringphone art, concept-only optional ribbon hunt $size',(t)async{
      t.view.physicalSize=size;t.view.devicePixelRatio=1;addTearDown(t.view.reset);
      SharedPreferences.setMockInitialValues({StorageKeys.elemReadAloudEnabled:false});
      final prefs=await SharedPreferences.getInstance(),sound=Sounds();
      int done=0;
      final unit=ElemScienceCourses.grade3.units.singleWhere((u)=>u.steps.any((s)=>s.id==soundId));
      final out=Platform.environment['SCIENCE_CAPTURE']=='1';
      if(out || size.width==640) await t.runAsync(()async{final font=FontLoader('MopheScienceCapture')..addFont(rootBundle.load('assets/fonts/worksheet/GothicA1-Regular.ttf'));await font.load();});
      await t.pumpWidget(RepaintBoundary(key:const ValueKey('science-capture'),child:ProviderScope(overrides:[sharedPreferencesProvider.overrideWithValue(prefs),elemSciSpeakerProvider.overrideWithValue(Mute()),quizSoundServiceProvider.overrideWithValue(sound)],child:MaterialApp(theme:(out || size.width==640)?ThemeData(fontFamily:'MopheScienceCapture'):null,home:ElemScienceConceptScreen(unit:unit,layout:StudyTemplateLayout.upperGrades,onFinished:()=>done++)))));
      await t.pump(const Duration(milliseconds:500));
      for(var i=0;i<unit.steps.length-1;i++){
        expect(k('elem-sci-hidden-object-hit'),findsNothing);
        expect(k('elem-sci-hunt-invitation'),findsNothing);
        if(unit.steps[i].id==soundId){
          final img=k('elem-sci-webp-img-$soundId');expect(img,findsOneWidget);
          expect((t.widget<Image>(img).image as AssetImage).assetName,elemSciWebpFor(soundId));
          expect(t.widget<Image>(img).fit,BoxFit.contain);
          expect(find.text('실 전화기 놀이'),findsOneWidget);
          await t.runAsync(()async{await precacheImage(AssetImage(elemSciWebpFor(soundId)!),t.element(img));});
          await settleScience(t);
          await capture(t,'stringphone-v6-concept-${size.width.toInt()}',folder:stringphoneCapturePath);
          if(size.width==640){
            final step=unit.steps[i];
            await verifyNarrowRead(t,[for(final line in step.lines) find.text(line),find.text(step.point)],k('elem-sci-concept-prev'),k('elem-sci-concept-next'));
            expect(k('elem-sci-concept-title'),findsOneWidget);expect(done,0);
            await capture(t,'stringphone-v6-concept-scrollbottom-640',folder:stringphoneCapturePath);
          }
        }
        await t.tap(k('elem-sci-concept-next'));await t.pump();await t.pump(const Duration(milliseconds:500));
      }
      expect(done,0);expect(k('elem-sci-hunt-invitation'),findsNothing);
      await t.tap(k('elem-sci-concept-finish'));await t.pump();await t.pump(const Duration(milliseconds:500));
      expect(done,0);expect(k('elem-sci-hunt-invitation'),findsOneWidget);
      expect(find.textContaining('분홍색 리본'),findsWidgets);
      expect(k('elem-sci-hidden-object-hit'),findsNothing);
      await capture(t,'stringphone-v6-invite-${size.width.toInt()}',folder:stringphoneCapturePath);
      if(size.width==640){
        await verifyNarrowRead(t,[k('elem-sci-hunt-invitation')],k('elem-sci-hunt-decline'),k('elem-sci-hunt-start'));
        expect(done,0);expect(sound.count,0);expect(k('elem-sci-hidden-object-hit'),findsNothing);
        await capture(t,'stringphone-v6-invite-scrollbottom-640',folder:stringphoneCapturePath);
      }
      await t.tap(k('elem-sci-hunt-start'));await t.pump();await t.pump(const Duration(milliseconds:500));
      final pic=k('elem-sci-hidden-object-image');
      expect(pic,findsOneWidget);
      await t.runAsync(()async{await precacheImage(AssetImage(elemSciWebpFor(soundId)!),t.element(pic));});
      await settleScience(t);
      final hit=k('elem-sci-hidden-object-hit');expect(hit,findsOneWidget);
      final bounds=t.getRect(pic),frame=Alignment.center.inscribe(applyBoxFit(BoxFit.contain,const Size(1024,1024),bounds.size).destination,bounds);
      Offset at(double x,double y)=>Offset(frame.left+x*frame.width,frame.top+y*frame.height);
      final hitRect=t.getRect(hit);
      expect(hitRect.center.dx,closeTo(at(.858,.6905).dx,1));
      expect(hitRect.center.dy,closeTo(at(.858,.6905).dy,1));
      expect(hitRect.contains(at(.857,.686)),isTrue);
      expect(hitRect.contains(at(.668,.519)),isFalse); // hair clip
      expect(hitRect.contains(at(.930,.414)),isFalse); // owl blue bow
      await capture(t,'stringphone-v6-hunt-${size.width.toInt()}',folder:stringphoneCapturePath);
      await t.tapAt(frame.center);await settleScience(t);expect(sound.count,0);
      await t.tapAt(at(.668,.519));await settleScience(t);expect(sound.count,0);
      await t.tapAt(at(.930,.414));await settleScience(t);expect(sound.count,0);
      expect(k('elem-sci-hidden-object-correct'),findsNothing);
      await t.tap(k('elem-sci-hidden-object-hint'));await settleScience(t);
      expect(k('elem-sci-hidden-object-hint-ring'),findsOneWidget);expect(sound.count,0);
      await t.tapAt(at(.857,.686));await settleScience(t);
      expect(k('elem-sci-hidden-object-correct'),findsOneWidget);expect(sound.count,1);expect(done,0);
      await t.tapAt(hitRect.center);await settleScience(t);expect(sound.count,1);
      await capture(t,'stringphone-v6-found-${size.width.toInt()}',folder:stringphoneCapturePath);
      await t.tap(k('elem-sci-hunt-continue'));await settleScience(t);
      expect(done,1);expect(sound.count,1);expect(t.takeException(),isNull);
    });
    testWidgets('grade3 invitation may be declined, no sound or score $size',(t)async{
      t.view.physicalSize=size;t.view.devicePixelRatio=1;addTearDown(t.view.reset);
      SharedPreferences.setMockInitialValues({StorageKeys.elemReadAloudEnabled:false});final prefs=await SharedPreferences.getInstance(),sound=Sounds();
      var done=0;
      final unit=ElemScienceCourses.grade3.units.singleWhere((u)=>u.steps.any((s)=>s.id==soundId));
      await t.pumpWidget(ProviderScope(overrides:[sharedPreferencesProvider.overrideWithValue(prefs),elemSciSpeakerProvider.overrideWithValue(Mute()),quizSoundServiceProvider.overrideWithValue(sound)],child:MaterialApp(home:ElemScienceConceptScreen(unit:unit,layout:StudyTemplateLayout.upperGrades,onFinished:()=>done++))));
      await settleScience(t);
      for(var i=0;i<unit.steps.length-1;i++){await t.tap(k('elem-sci-concept-next'));await settleScience(t);}
      await t.tap(k('elem-sci-concept-finish'));await settleScience(t);
      expect(k('elem-sci-hunt-invitation'),findsOneWidget);expect(done,0);
      await t.tap(k('elem-sci-hunt-decline'));await settleScience(t);
      expect(done,1);expect(sound.count,0);expect(k('elem-sci-hidden-object-hit'),findsNothing);expect(t.takeException(),isNull);
    });
    testWidgets('grade3 stringphone quiz unchanged and no ribbon hunt $size',(t)async{
      t.view.physicalSize=size;t.view.devicePixelRatio=1;addTearDown(t.view.reset);
      SharedPreferences.setMockInitialValues({StorageKeys.elemReadAloudEnabled:false});final prefs=await SharedPreferences.getInstance(),sound=Sounds();
      final unit=ElemScienceCourses.grade3.units.singleWhere((u)=>u.steps.any((s)=>s.id==soundId));
      final p=unit.allProblems.singleWhere((p)=>p.id=='g3s2-o2');expect(p.answer,1);
      expect(elemSciHiddenObjectFor(p.id),isNull);expect(elemSciWebpFor(p.id),isNull);
      final tree=ElemScienceTree(id:'test-stringphone-quiz',title:'실 전화기 문제',subtitle:unit.title,pool:[p],oxPerSession:1,otherPerSession:0);
      await t.pumpWidget(ProviderScope(overrides:[sharedPreferencesProvider.overrideWithValue(prefs),elemSciSpeakerProvider.overrideWithValue(Mute()),quizSoundServiceProvider.overrideWithValue(sound)],child:MaterialApp(home:ElemSciencePracticeScreen(unit:unit,tree:tree,random:Random(5),layout:StudyTemplateLayout.upperGrades))));
      await settleScience(t);expect(find.textContaining('실 전화기의 실이 느슨할수록 소리가 잘 들려요.'),findsOneWidget);
      expect(k('elem-sci-hidden-object-image'),findsNothing);expect(k('elem-sci-hidden-object-hit'),findsNothing);
      expect(k('elem-sci-webp-img-$soundId'),findsNothing);expect(k('elem-sci-art-mark'),findsNothing);
      await t.tap(k('elem-sci-choice-1'));await settleScience(t);expect(k('elem-sci-explain'),findsOneWidget);expect(t.takeException(),isNull);
    });
  }
  for(final size in [const Size(844,390),const Size(1280,800)]){
    testWidgets('actual rainbow OX uses approved picture but no hunt/answer mark $size',(t)async{
      t.view.physicalSize=size;t.view.devicePixelRatio=1;addTearDown(t.view.reset);
      SharedPreferences.setMockInitialValues({StorageKeys.elemReadAloudEnabled:false});final prefs=await SharedPreferences.getInstance();
      final unit=ElemScienceCourses.grade1.units.first,p=unit.allProblems.singleWhere((p)=>p.id==rainbowId);
      expect(p.answer,1);
      final tree=ElemScienceTree(id:'test-rainbow',title:'그림 검증',subtitle:unit.title,pool:[p],oxPerSession:1,otherPerSession:0);
      final sound=Sounds(),out=Platform.environment['SCIENCE_CAPTURE']=='1';
      if(out) await t.runAsync(()async{final font=FontLoader('MopheScienceCapture')..addFont(rootBundle.load('assets/fonts/worksheet/GothicA1-Regular.ttf'));await font.load();});
      await t.pumpWidget(RepaintBoundary(key:const ValueKey('science-capture'),child:ProviderScope(overrides:[sharedPreferencesProvider.overrideWithValue(prefs),elemSciSpeakerProvider.overrideWithValue(Mute()),quizSoundServiceProvider.overrideWithValue(sound)],child:MaterialApp(theme:out?ThemeData(fontFamily:'MopheScienceCapture'):null,home:ElemSciencePracticeScreen(unit:unit,tree:tree,random:Random(5))))));
      await t.pumpAndSettle();
      final art=k('elem-sci-webp-img-$rainbowId');expect(art,findsOneWidget);
      await t.runAsync(()async{await precacheImage(AssetImage(elemSciWebpFor(rainbowId)!),t.element(art));});
      await t.pumpAndSettle();
      expect(k('elem-sci-hidden-object-image'),findsNothing);
      expect(k('elem-sci-art-mark'),findsNothing);
      expect(find.textContaining('무지개 색깔은 손으로 알아요.'),findsOneWidget);
      expect(k('elem-sci-choice-1').hitTestable(),findsOneWidget);
      await capture(t,'rainbow-square-${size.width.toInt()}');
      await t.tap(k('elem-sci-choice-1'));await t.pumpAndSettle();
      expect(k('elem-sci-explain'),findsOneWidget);expect(t.takeException(),isNull);
    });
  }
}
