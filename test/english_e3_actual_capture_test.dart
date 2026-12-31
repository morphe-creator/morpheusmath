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
import 'package:morpheusmath/core/theme/app_theme.dart';
import 'package:morpheusmath/features/english/presentation/elementary_english_reading_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
class QuietTts implements WordTtsService {
 @override Future<void> stop() async {}
 @override dynamic noSuchMethod(Invocation invocation)=>super.noSuchMethod(invocation);
}
class QuietSounds implements QuizSoundService {
 @override Future<void> playCorrect() async {}
 @override dynamic noSuchMethod(Invocation invocation)=>super.noSuchMethod(invocation);
}
Finder k(String id)=>find.byKey(ValueKey(id));
Future<List<Map<String,dynamic>>> rows() async=>(jsonDecode(await rootBundle.loadString('assets/english_reading/elementary_reading_e1_e6_reviewed.json'))['lessons'] as List).cast<Map<String,dynamic>>();
void main(){
 TestWidgetsFlutterBinding.ensureInitialized();
 final out=Platform.environment['MOPHE_ENGLISH_SCREENSHOTS'];
 for(final size in [const Size(844,390),const Size(1280,800)]) {
  for(final id in ['ER3-D02','ER3-D03','ER3-D04','ER3-D10']) {
   testWidgets('actual app $id capture $size',(t)async{
    t.view.physicalSize=size;t.view.devicePixelRatio=1;addTearDown(t.view.reset);
    SharedPreferences.setMockInitialValues({'direct_content_unlocks_v1':<String>['learningPass:elem_english_reading:all']});
    final source=(await t.runAsync(rows))!;final row=source.singleWhere((e)=>e['episodeId']==id);final l=ElementaryEnglishLesson.fromJson(row);
    await t.runAsync(()async{
      final font=FontLoader('MopheCapture')..addFont(rootBundle.load('assets/fonts/worksheet/GothicA1-Regular.ttf'));await font.load();
      final icons=FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(File(Platform.environment['MOPHE_TEST_ICONS']!).readAsBytesSync())));await icons.load();
    });
    final theme=AppTheme.dark;
    await t.runAsync(()async{
      await t.pumpWidget(RepaintBoundary(key:const ValueKey('e3-art-capture'),child:ProviderScope(overrides:[wordTtsServiceProvider.overrideWithValue(QuietTts()),quizSoundServiceProvider.overrideWithValue(QuietSounds())],child:MaterialApp(debugShowCheckedModeBanner:false,theme:theme.copyWith(textTheme:theme.textTheme.apply(fontFamily:'MopheCapture'),appBarTheme:theme.appBarTheme.copyWith(titleTextStyle:theme.appBarTheme.titleTextStyle?.copyWith(fontFamily:'MopheCapture'))),home:const ElementaryEnglishReadingScreen(enableReviewedPreview:true)))));
      for(var i=0;i<600&&k('english-reading-grade-3').evaluate().isEmpty;i++){await Future<void>.delayed(const Duration(milliseconds:25));await t.pump();}
    });
    await t.pumpAndSettle();
    Future<void> tap(String id)async{expect(k(id),findsOneWidget,reason:id);await t.ensureVisible(k(id));await t.pumpAndSettle();await t.tap(k(id));await t.pumpAndSettle();expect(t.takeException(),isNull);}
    await tap('english-reading-grade-3');await t.tap(find.byTooltip('수업 검색'));await t.pumpAndSettle();await t.enterText(find.byType(TextFormField),row['title'] as String);await t.tap(find.widgetWithText(FilledButton,'검색'));await t.pumpAndSettle();await tap('english-reading-episode-$id');
    await t.runAsync(()async{for(final im in t.widgetList<Image>(find.byType(Image))){await precacheImage(im.image,t.element(k('e3-art-capture')));}await precacheImage(AssetImage('assets/english_reading/'+l.image),t.element(k('english-reading-scene')));});await t.pumpAndSettle();
    expect(k('english-reading-scene'),findsOneWidget);
    Future<void> capture(String name)async{await t.runAsync(()async{final b=t.renderObject<RenderRepaintBoundary>(k('e3-art-capture'));final im=await b.toImage(pixelRatio:1);try{final data=(await im.toByteData(format:ui.ImageByteFormat.png))!;File('$out/${size.width.toInt()}_${id}_$name.png').writeAsBytesSync(data.buffer.asUint8List(data.offsetInBytes,data.lengthInBytes));}finally{im.dispose();}});}
    await capture('scene');
    if(id=='ER3-D02'){await tap('english-reading-open-questions');expect(k('english-reading-scene'),findsNothing);expect(k('english-reading-decorative-scene-hidden'),findsOneWidget);await capture('quiz');}
    expect(t.takeException(),isNull);
   },skip:out==null);
  }
 }
}
