import 'dart:convert';
import 'dart:ui' as ui;
import 'package:morpheusmath/core/tts/english_reading_voice.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/features/english/presentation/elementary_english_reading_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
class QuietTts implements WordTtsService {
 @override Future<void> stop() async {}
 @override dynamic noSuchMethod(Invocation invocation)=>super.noSuchMethod(invocation);
}
class QuietSounds implements QuizSoundService {
 int played=0;
 @override Future<void> playCorrect() async {played++;}
 @override dynamic noSuchMethod(Invocation invocation)=>super.noSuchMethod(invocation);
}
Finder k(String id)=>find.byKey(ValueKey(id));
Future<List<Map<String,dynamic>>> rows() async=>(jsonDecode(await rootBundle.loadString('assets/english_reading/elementary_reading_e1_e6_reviewed.json'))['lessons'] as List).cast<Map<String,dynamic>>();
void main(){
 TestWidgetsFlutterBinding.ensureInitialized();
 test('actual approved Elia names preserve original question indices and speaker voice roles',()async{
 final source=await rows();
 final ko=jsonDecode(await rootBundle.loadString('assets/english_reading/elementary_reading_question_ko.json'));
 for(final id in ['ER3-D02','ER3-D04','ER3-D06']){
  final r=source.singleWhere((e)=>e['episodeId']==id);
  final all=jsonEncode(r);
  expect(all,contains('Elia'));
  final forbidden={'ER3-D02':'Sora','ER3-D04':'Hana','ER3-D06':'Yuna'}[id]!;
  expect(all,isNot(contains(forbidden)));
  final qk=(ko[id] as List).join(' ');
  expect(qk,contains('엘리아'));
  expect(qk,isNot(contains({'ER3-D02':'소라','ER3-D04':'하나는','ER3-D06':'유나'}[id]!)));
  final l=ElementaryEnglishLesson.fromJson(r);
  expect(l.questions.map((e)=>e.answerIndex).toList(),{'ER3-D02':[2,2,0],'ER3-D04':[2,1,0],'ER3-D06':[3,1,3]}[id]);
  if(id=='ER3-D04') expect(ko[id][1],'엘리아는 집에서 무엇을 하나요?');
  if(id=='ER3-D02'){
    expect(l.scriptSpeakers,['Elia','Elia','Mr. Kim','Mr. Kim','Elia','Mr. Kim','Mr. Kim','Elia','Elia']);
    expect(readingRoleForSpeaker(l.scriptSpeakers.first),EnglishReadingRole.elia);
    expect(readingRoleForSpeaker('Mr. Kim'),EnglishReadingRole.adultMale); expect(readingVoiceGender(EnglishReadingRole.elia),'female'); expect(readingVoiceGender(EnglishReadingRole.adultMale),'male');
  }
 }
 });
 test('sixty grade 3 source images decode, all earlier grade 1 and 2 art present',()async{
 final source=await rows();
 expect(source.length,200);
 expect(source.where((r)=>r['grade']==1&&r['hideSceneDuringQuiz']==true).length,20);
 expect(source.where((r)=>r['grade']==2&&r['hideSceneDuringQuiz']==true).length,60);
 final art=source.where((r)=>r['grade']==3&&r['hideSceneDuringQuiz']==true).toList();
 expect(art.map((r)=>r['episodeId']).toSet(),{for(final theme in ['D','S','C']) for(var i=1;i<=20;i++) 'ER3-$theme${i.toString().padLeft(2,'0')}'});
 for(final r in art){final l=ElementaryEnglishLesson.fromJson(r);expect(r['image'],r['hotspotImage']);expect(l.hotspot.isEmpty,false);final data=await rootBundle.load('assets/english_reading/'+l.image);final c=await ui.instantiateImageCodec(data.buffer.asUint8List(data.offsetInBytes,data.lengthInBytes));final f=await c.getNextFrame();expect(f.image.width,1600);expect(f.image.height,1600);f.image.dispose();c.dispose();}
 });
 for(final size in [const Size(844,390),const Size(1280,800)]) {
  for(final id in ['ER3-D02','ER3-D04','ER3-D06']) {
   testWidgets('$id actual catalog, full visible hotspot, duplicate, quiz isolation $size',(t)async{
    t.view.physicalSize=size;t.view.devicePixelRatio=1;addTearDown(t.view.reset);
    SharedPreferences.setMockInitialValues({'direct_content_unlocks_v1':<String>['learningPass:elem_english_reading:all']});
    final source=(await t.runAsync(rows))!;final row=source.singleWhere((e)=>e['episodeId']==id);final l=ElementaryEnglishLesson.fromJson(row);final sound=QuietSounds();
    await t.runAsync(()async{await t.pumpWidget(ProviderScope(overrides:[wordTtsServiceProvider.overrideWithValue(QuietTts()),quizSoundServiceProvider.overrideWithValue(sound)],child:const MaterialApp(home:ElementaryEnglishReadingScreen(enableReviewedPreview:true))));for(var i=0;i<600&&k('english-reading-grade-3').evaluate().isEmpty;i++){await Future<void>.delayed(const Duration(milliseconds:25));await t.pump();}});
    await t.pumpAndSettle();
    Future<void> tap(String key)async{expect(k(key),findsOneWidget,reason:key);await t.ensureVisible(k(key));await t.pumpAndSettle();await t.tap(k(key));await t.pumpAndSettle();expect(t.takeException(),isNull);}
    await tap('english-reading-grade-3');await t.tap(find.byTooltip('수업 검색'));await t.pumpAndSettle();await t.enterText(find.byType(TextFormField),row['title'] as String);await t.tap(find.widgetWithText(FilledButton,'검색'));await t.pumpAndSettle();await tap('english-reading-episode-$id');
    await t.runAsync(()async{await precacheImage(AssetImage('assets/english_reading/'+l.image),t.element(k('english-reading-scene')));});await t.pumpAndSettle();
    final r=t.getRect(k('english-reading-scene'));final frame=Alignment.center.inscribe(applyBoxFit(BoxFit.contain,const Size(1600,1600),r.size).destination,r);
    final initial=sound.played;await t.tapAt(frame.center);await t.pumpAndSettle();expect(sound.played,initial);expect(k('english-reading-horongi-correct'),findsNothing);
    final pt=frame.topLeft+Offset(frame.width*l.hotspot.center.dx,frame.height*l.hotspot.center.dy);await t.tapAt(pt);await t.pumpAndSettle();expect(k('english-reading-horongi-correct'),findsOneWidget);expect(sound.played,initial+1);await t.tapAt(pt);await t.pumpAndSettle();expect(sound.played,initial+1);
    await tap('english-reading-open-questions');expect(k('english-reading-decorative-scene-hidden'),findsOneWidget);expect(k('english-reading-scene'),findsNothing);expect(find.textContaining((row['scriptLines'] as List).first['fullEn'] as String),findsWidgets);
    for(final q in l.questions){await tap('english-reading-answer-${q.answerIndex}');await tap('english-reading-confirm');expect(k('english-reading-decorative-scene-hidden'),findsOneWidget);await tap('english-reading-confirm');}
    expect(k('english-reading-decorative-scene-hidden'),findsNothing);expect(k('english-reading-scene'),findsOneWidget);expect(t.takeException(),isNull);
   });
  }
 }
}






