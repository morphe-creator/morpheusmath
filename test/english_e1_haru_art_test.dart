import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/features/english/presentation/elementary_english_reading_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class QuietTts implements WordTtsService {
  @override Future<void> stop() async {}
  @override dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
class QuietSounds implements QuizSoundService {
  int played = 0;
  @override Future<void> playCorrect() async { played++; }
  @override dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
Finder k(String id) => find.byKey(ValueKey(id));
Future<List<Map<String,dynamic>>> rows() async =>
  (jsonDecode(await rootBundle.loadString('assets/english_reading/elementary_reading_e1_e6_reviewed.json'))['lessons'] as List).cast<Map<String,dynamic>>();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('all twenty first-grade images decode and have matching hotspots', () async {
    final source = await rows();
    final art = source.where((r)=>r['grade']==1 && r['hideSceneDuringQuiz']==true).toList();
    expect(art.length,20);
    expect(art.map((e)=>e['episodeId']).toSet(), {for(var i=1;i<=20;i++) 'ER1-D'+i.toString().padLeft(2,'0')});
    for(final r in art) {
      final l=ElementaryEnglishLesson.fromJson(r);
      expect(l.hideSceneDuringQuiz,true);
      expect(l.hotspot.isEmpty,false);
      expect(r['image'],r['hotspotImage']);
      final data=await rootBundle.load('assets/english_reading/'+l.image);
      final codec=await ui.instantiateImageCodec(data.buffer.asUint8List(data.offsetInBytes,data.lengthInBytes));
      final f=await codec.getNextFrame();
      expect(f.image.width,1600);
      expect(f.image.height,1600);
      f.image.dispose(); codec.dispose();
    }
    expect(source.firstWhere((e)=>e['episodeId']=='ER1-D07')['image'],'haru_er1_d07_20261230_v3.webp');
    expect(source.length,200);
  });
  for(final size in [const Size(844,390),const Size(1280,800)]) {
    testWidgets('actual catalog image, tap and quiz isolation $size', (t) async {
      t.view.physicalSize=size;t.view.devicePixelRatio=1;
      addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({'direct_content_unlocks_v1':<String>['learningPass:elem_english_reading:all']});
      final sound=QuietSounds();
      final out=Platform.environment['ENGLISH_ART_CAPTURE_DIR'];
      if(out!=null) await t.runAsync(() async {
        final font=FontLoader('MopheCapture')..addFont(rootBundle.load('assets/fonts/worksheet/GothicA1-Regular.ttf'));
        await font.load();
        final icons=FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(File(Platform.environment['MOPHE_TEST_ICONS']!).readAsBytesSync())));
        await icons.load();
      });
      await t.runAsync(() async {
        await t.pumpWidget(RepaintBoundary(key:const ValueKey('art-capture'),child:ProviderScope(overrides:[wordTtsServiceProvider.overrideWithValue(QuietTts()),quizSoundServiceProvider.overrideWithValue(sound)],child:MaterialApp(debugShowCheckedModeBanner:false,theme:out==null?null:ThemeData(fontFamily:'MopheCapture'),home:const ElementaryEnglishReadingScreen(enableReviewedPreview:true)))));
        for(var i=0;i<600&&k('english-reading-grade-1').evaluate().isEmpty;i++){await Future<void>.delayed(const Duration(milliseconds:25));await t.pump();}
      });
      await t.pumpAndSettle();
      Future<void> tap(String id)async{expect(k(id),findsOneWidget,reason:id);await t.ensureVisible(k(id));await t.pumpAndSettle();await t.tap(k(id));await t.pumpAndSettle();expect(t.takeException(),isNull);}
      Future<void> capture(String name)async{
        if(out==null)return;
        await t.runAsync(()async{for(final im in t.widgetList<Image>(find.byType(Image))){await precacheImage(im.image,t.element(k('art-capture')));}});
        await t.pumpAndSettle();
        await t.runAsync(()async{final b=t.renderObject<RenderRepaintBoundary>(k('art-capture'));final im=await b.toImage(pixelRatio:1);try{final data=(await im.toByteData(format:ui.ImageByteFormat.png))!;File('$out/${size.width.toInt()}_$name.png').writeAsBytesSync(data.buffer.asUint8List(data.offsetInBytes,data.lengthInBytes));}finally{im.dispose();}});
      }
      await tap('english-reading-grade-1');
      await t.tap(find.byTooltip('수업 검색'));await t.pumpAndSettle();
      await t.enterText(find.byType(TextFormField),'새 세 마리');
      await t.tap(find.widgetWithText(FilledButton,'검색'));await t.pumpAndSettle();
      await tap('english-reading-episode-ER1-D07');
      await t.runAsync(() async {await precacheImage(const AssetImage('assets/english_reading/haru_er1_d07_20261230_v3.webp'),t.element(k('english-reading-scene')));});
      await t.pumpAndSettle();
      expect(k('english-reading-scene'),findsOneWidget);
      await capture('scene');
      final r=t.getRect(k('english-reading-scene'));
      final frame=Alignment.center.inscribe(applyBoxFit(BoxFit.contain,const Size(1600,1600),r.size).destination,r);
      final count=sound.played;
      await t.tapAt(frame.center);await t.pumpAndSettle();
      expect(k('english-reading-horongi-correct'),findsNothing);
      await t.tapAt(frame.topLeft+Offset(frame.width*.9415,frame.height*.7945));await t.pumpAndSettle();
      expect(k('english-reading-horongi-correct'),findsOneWidget);
      expect(sound.played,count+1);
      await tap('english-reading-open-questions');
      expect(k('english-reading-decorative-scene-hidden'),findsOneWidget);
      expect(k('english-reading-scene'),findsNothing);
      expect(find.textContaining('I see three birds in a tree.'),findsWidgets);
      await capture('quiz');
      final rr=(await t.runAsync(rows))!.firstWhere((e)=>e['episodeId']=='ER1-D07');
      final l=ElementaryEnglishLesson.fromJson(rr);
      for(final q in l.questions){
        await tap('english-reading-answer-${q.answerIndex}');
        await tap('english-reading-confirm');
        expect(k('english-reading-decorative-scene-hidden'),findsOneWidget);
        await tap('english-reading-confirm');
      }
      expect(k('english-reading-decorative-scene-hidden'),findsNothing);
      expect(k('english-reading-scene'),findsOneWidget);
      expect(t.takeException(),isNull);
    });
  }
}