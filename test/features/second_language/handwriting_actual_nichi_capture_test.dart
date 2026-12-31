import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/quiz_sound_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/second_language/data/second_language_repository.dart';
import 'package:morpheusmath/features/second_language/presentation/kanji_study_screen.dart';
import 'package:morpheusmath/features/second_language/services/japanese_ink_hook.dart';
import 'package:morpheusmath/features/second_language/services/japanese_tts_client.dart';
import 'package:morpheusmath/features/second_language/services/pronunciation_recorder_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Sound implements QuizSoundService {
  int correct=0;
  int wrong=0;
  @override bool get shouldPlaySfx=>true;
  @override Future<void> playCorrect() async {correct++;}
  @override Future<void> playWrong() async {wrong++;}
  @override dynamic noSuchMethod(Invocation invocation)=>super.noSuchMethod(invocation);
}
class Tts implements JapaneseTtsClient {
  int speaks=0;
  @override Future<bool> speakNormal(String text) async {speaks++;return true;}
  @override Future<bool> speakSlow(String text)=>speakNormal(text);
  @override Future<void> stop() async {}
}
class Recorder implements PronunciationRecorderService {
  @override dynamic noSuchMethod(Invocation invocation)=>super.noSuchMethod(invocation);
}
class Ink implements JapaneseInkRecognizer {
  @override bool get isSupported=>true;
  @override Future<List<String>> recognizeCandidates(List<List<Offset>> strokes,Size size) async {
    expect(strokes.length,4);
    return ['日'];
  }
  @override Future<void> dispose() async {}
}
Future<void> loadFonts() async {
  Future<void> load(String family,List<String> paths) async {
    final loader=FontLoader(family);
    final existing=paths.where((p)=>File(p).existsSync()).toList();
    if(existing.isEmpty)return;
    for(final p in existing) {
      loader.addFont(Future.value(ByteData.sublistView(File(p).readAsBytesSync())));
    }
    await loader.load();
  }
  await load('CaptureKo',['assets/fonts/worksheet/GothicA1-Regular.ttf',r'C:\Windows\Fonts\malgun.ttf',r'C:\Windows\Fonts\YuGothM.ttc']);
  await load('Malgun Gothic',[r'C:\Windows\Fonts\malgun.ttf']);
  await load('Yu Gothic',[r'C:\Windows\Fonts\YuGothM.ttc']);
  await load('Roboto',[r'C:\Windows\Fonts\malgun.ttf']);
  await load('Noto Sans KR',[r'C:\Windows\Fonts\malgun.ttf']);
  await load('Noto Sans JP',[r'C:\Windows\Fonts\YuGothM.ttc']);
  await load('MaterialIcons',[r'C:\flutter\bin\cache\artifacts\material_fonts\MaterialIcons-Regular.otf']);
}
Future<void> capture(WidgetTester t,GlobalKey key,String name) async {
  final dir=Platform.environment['JAPANESE_CAPTURE_DIR'];
  if(dir==null)return;
  await t.runAsync(() async {
    final image=await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio:1.0);
    final bytes=await image.toByteData(format:ui.ImageByteFormat.png);
    File('$dir/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}
void main(){
  setUpAll(loadFonts);
  for(final portrait in [false,true]){
    testWidgets('actual 日 lesson portrait=$portrait automatic examples, no TTS',(t)async{
      final catalog=await t.runAsync(()=>SecondLanguageRepository().loadCatalog());
      final unit=catalog!.kanjiUnits.firstWhere((u)=>u.entries.any((e)=>e.id=='kanji_nichi'));
      final entry=unit.entries.firstWhere((e)=>e.id=='kanji_nichi');
      expect(entry.strokes.length,4);
      expect(entry.japaneseExamples.map((e)=>e.word),containsAll(['日本','日曜日']));
      final sound=Sound();final tts=Tts();final key=GlobalKey();
      t.view.physicalSize=portrait?const Size(470,820):const Size(1024,600);
      t.view.devicePixelRatio=1;
      addTearDown(t.view.reset);
      SharedPreferences.setMockInitialValues({});
      final prefs=await SharedPreferences.getInstance();
      await t.pumpWidget(ProviderScope(overrides:[
        sharedPreferencesProvider.overrideWithValue(prefs),
        quizSoundServiceProvider.overrideWithValue(sound),
      ],child:MaterialApp(theme:ThemeData(fontFamily:'CaptureKo',fontFamilyFallback:['Malgun Gothic','Yu Gothic']),home:RepaintBoundary(key:key,child:KanjiStudyScreen(unit:unit,initialEntryId:entry.id,inkRecognizer:Ink(),ttsClient:tts,recorderService:Recorder())))));
      await t.pumpAndSettle();
      Future<void> write() async {
        for(final stroke in entry.strokes){
          final rect=t.getRect(find.byKey(const ValueKey('second-lang-tracing-pad')));
          Offset pos(Offset o)=>rect.topLeft+Offset(rect.width*o.dx,rect.height*o.dy);
          final g=await t.startGesture(pos(stroke.points.first));
          await t.pump();
          for(var j=1;j<stroke.points.length;j++){
            for(var k=1;k<=10;k++){
              await g.moveTo(pos(Offset.lerp(stroke.points[j-1],stroke.points[j],k/10)!));
              await t.pump();
            }
          }
          await g.up();
          await t.pumpAndSettle();
        }
      }
      for(var i=0;i<3;i++) { await write(); }
      await write();
      final check=find.byKey(const ValueKey('second-lang-ink-check'));
      await t.ensureVisible(check);await t.tap(check);await t.pumpAndSettle();
      expect(sound.correct,1);
      await write();
      expect(find.byKey(const ValueKey('second-lang-tracing-popup')),findsOneWidget);
      await capture(t,key,portrait?'nichi_portrait_before':'nichi_landscape_before');
      await t.ensureVisible(check);await t.tap(check);await t.pumpAndSettle();
      expect(sound.correct,2);expect(sound.wrong,0);expect(tts.speaks,0);
      expect(find.byKey(const ValueKey('second-lang-tracing-popup')),findsNothing);
      final pane=find.byKey(const ValueKey('second-lang-explain-panel'));
      expect(pane,findsOneWidget);
      final heading=find.text('대표 단어 · 발음 듣기');
      expect(heading,findsOneWidget);
      expect(t.getRect(heading).top,greaterThanOrEqualTo(t.getRect(pane).top));
      expect(t.getRect(heading).bottom,lessThanOrEqualTo(t.getRect(pane).bottom));
      expect(find.textContaining('日本'),findsWidgets);
      expect(find.textContaining('日曜日'),findsWidgets);
      await capture(t,key,portrait?'nichi_portrait_after':'nichi_landscape_after');
      expect(t.takeException(),isNull);
    });
  }
}
