import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/main/presentation/classroom_hub_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_courses.dart';
import 'package:morpheusmath/features/math_training/elementary/data/elem_progress_store.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_high_subject.dart';
import 'package:morpheusmath/features/math_training/elementary/domain/elem_grade_label.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_course_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_lab_grade_picker.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/mid_lab_entry_screen.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/high_lab_entry_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
const dialog=ValueKey('math-lab-subject-dialog');
const open=ValueKey('math-lab-subject-open');
const all=ValueKey('math-lab-subject-all');
const pane=ValueKey('math-lab-subject-pane');
const rec='7|m1-integer|중1-정수-01|개념정리';
final capture=GlobalKey();
Finder card(ElemHighSubject s)=>find.byKey(ValueKey('math-lab-subject-'+s.name));
void gradeCards(int first,int last){for(var g=first;g<=last;g++){expect(find.byKey(ValueKey(elemLabGradeKey(g))),findsOneWidget);}}
void noDialog(){expect(find.byKey(dialog),findsNothing);expect(find.byType(AlertDialog),findsNothing);expect(find.text('어떤 과목을 공부할까요?'),findsNothing);}
void dimensions(WidgetTester t,Size view){t.view.devicePixelRatio=1;t.view.physicalSize=view;addTearDown(t.view.resetPhysicalSize);addTearDown(t.view.resetDevicePixelRatio);}
Future<SharedPreferences> setupPrefs() async {SharedPreferences.setMockInitialValues({ElemLabRecent.keyFor(middle:true):rec});return SharedPreferences.getInstance();}
Future<void> mount(WidgetTester t,Widget home,{bool readable=false})async{
 if(readable){final f=FontLoader('PickerReviewFont')..addFont(rootBundle.load('assets/fonts/worksheet/GothicA1-Regular.ttf'));await f.load();}
 await t.pumpWidget(RepaintBoundary(key:capture,child:ProviderScope(child:MaterialApp(theme:readable?ThemeData(fontFamily:'PickerReviewFont'):null,home:home))));
 await t.pumpAndSettle();noDialog();expect(t.takeException(),isNull);
}
Future<void> snapshot(WidgetTester t,String name) async {if(!Directory('render').existsSync()) return;await t.runAsync(()async{final boundary=capture.currentContext!.findRenderObject() as RenderRepaintBoundary;final img=await boundary.toImage(pixelRatio:1.25);final data=await img.toByteData(format:ui.ImageByteFormat.png);await File('render/'+name+'.png').writeAsBytes(data!.buffer.asUint8List());img.dispose();});}
Future<void> toggle(WidgetTester t,Size view)async{
 await t.tap(find.byKey(open));await t.pumpAndSettle();noDialog();expect(find.byKey(pane),findsOneWidget);expect(find.byKey(all),findsOneWidget);expect(find.text('학년별 보기'),findsOneWidget);
 final rects=<Rect>[];
 for(final s in ElemHighSubject.values){expect(card(s).hitTestable(),findsOneWidget);expect(find.text(s.label),findsOneWidget);expect(find.text(s.description),findsOneWidget);final r=t.getRect(card(s));expect(r.width,greaterThan(44));expect(r.height,greaterThan(44));expect(r.left,greaterThanOrEqualTo(0));expect(r.top,greaterThanOrEqualTo(0));expect(r.right,lessThanOrEqualTo(view.width));expect(r.bottom,lessThanOrEqualTo(view.height));for(final q in rects){expect(r.overlaps(q),isFalse);}rects.add(r);}
 expect(rects[0].top,rects[1].top);expect(rects[2].top,rects[3].top);expect(rects[2].top,greaterThan(rects[0].bottom));expect(t.takeException(),isNull);
}
void main(){
 TestWidgetsFlutterBinding.ensureInitialized();
 test('four subject projections retain their registered unit IDs without overlap',(){final seen=<String>{};for(final s in ElemHighSubject.values){final subset=ElemCourses.forGrade(s.grade)!.units.where((u)=>s.unitIds.contains(u.id));expect(subset.map((u)=>u.id).toSet(),s.unitIds);for(final u in subset){expect(seen.add(u.id),isTrue);expect(u.allTrees,isNotEmpty);expect(u.id,isNot(contains('-ai-')));}}});
 for(final subject in ElemHighSubject.values){testWidgets('legacy combined flag does not show popup; elective '+subject.label+' keeps routes and recents',(t)async{
  final view=subject==ElemHighSubject.geometry?const Size(1100,688):const Size(892,412);dimensions(t,view);final prefs=await setupPrefs();
  await mount(t,MidLabEntryScreen(enableSound:false,showSubjectPickerOnEntry:true,store:ElemProgressStore(prefs)));
  gradeCards(7,12);expect(find.byKey(pane),findsNothing);expect(find.byKey(open),findsOneWidget);
  await toggle(t,view);expect(find.byKey(const ValueKey('mid-lab-grade-1')),findsNothing);expect(prefs.getString(ElemLabRecent.keyFor(middle:true)),rec);
  await t.tap(card(subject));await t.pumpAndSettle();final lesson=t.widget<ElemCourseScreen>(find.byType(ElemCourseScreen));
  expect(lesson.subject,subject);expect(lesson.grade,subject.grade);expect(lesson.h3AiOnly,isFalse);expect(find.textContaining(subject.label+' · 개념정리와 연산'),findsOneWidget);expect(prefs.getString(ElemLabRecent.keyFor(middle:true)),rec);
  final correct=ElemCourses.forGrade(subject.grade)!.units.firstWhere((u)=>subject.unitIds.contains(u.id)).title;
  final another=ElemCourses.forGrade(subject.grade)!.units.firstWhere((u)=>!subject.unitIds.contains(u.id)).title;
  expect(find.text(correct),findsWidgets);expect(find.text(another),findsNothing);expect(t.takeException(),isNull);
  await t.tap(find.byTooltip('뒤로'));await t.pumpAndSettle();noDialog();gradeCards(7,12);expect(find.byKey(open),findsOneWidget);expect(find.byKey(pane),findsNothing);expect(find.byType(ElemCourseScreen),findsNothing);
 });}
 testWidgets('small landscape all four visible; toggle returns grade and exact grade route',(t)async{
  const view=Size(800,360);dimensions(t,view);final prefs=await setupPrefs();await mount(t,MidLabEntryScreen(enableSound:false,store:ElemProgressStore(prefs)),readable:true);gradeCards(7,12);await snapshot(t,'combined-grade-800x360');await toggle(t,view);await snapshot(t,'combined-subject-800x360');
  await t.tap(find.byKey(all));await t.pumpAndSettle();gradeCards(7,12);noDialog();expect(find.byKey(pane),findsNothing);await t.tap(find.byKey(const ValueKey('mid-lab-grade-1')));await t.pumpAndSettle();final c=t.widget<ElemCourseScreen>(find.byType(ElemCourseScreen));expect(c.grade,7);expect(c.subject,isNull);expect(t.takeException(),isNull);
 });
 testWidgets('continue from left pane preserves recent unit and standard route even while elective pane visible',(t)async{
  const view=Size(892,412);dimensions(t,view);final prefs=await setupPrefs();await mount(t,MidLabEntryScreen(enableSound:false,store:ElemProgressStore(prefs)));await toggle(t,view);expect(find.byKey(const ValueKey('mid-lab-continue')),findsOneWidget);await t.tap(find.byKey(const ValueKey('mid-lab-continue')));await t.pumpAndSettle();final c=t.widget<ElemCourseScreen>(find.byType(ElemCourseScreen));expect(c.grade,7);expect(c.subject,isNull);expect(c.initialUnitId,'m1-integer');expect(t.takeException(),isNull);
 });
 testWidgets('actual high lab entry shows grade cards first and optional elective pane',(t)async{
  const view=Size(892,412);dimensions(t,view);final prefs=await setupPrefs();await mount(t,HighLabEntryScreen(enableSound:false,store:ElemProgressStore(prefs)));gradeCards(10,12);expect(find.byKey(pane),findsNothing);await toggle(t,view);await t.tap(find.byKey(all));await t.pumpAndSettle();gradeCards(10,12);noDialog();
 });
 testWidgets('elementary and standalone middle pickers unchanged with no elective button',(t)async{
  const view=Size(892,412);dimensions(t,view);final prefs=await setupPrefs();final store=ElemProgressStore(prefs);await mount(t,ElemLabGradePicker(enableSound:false,store:store));gradeCards(1,6);expect(find.byKey(open),findsNothing);await mount(t,ElemLabGradePicker(middle:true,enableSound:false,store:store));gradeCards(7,9);expect(find.byKey(open),findsNothing);
 });
 testWidgets('actual math classroom board leads directly to combined grade cards',(t)async{
  const view=Size(1280,720);dimensions(t,view);final prefs=await setupPrefs();
  t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform,(call)async=>null);addTearDown(()=>t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform,null));
  await t.pumpWidget(ProviderScope(overrides:[sharedPreferencesProvider.overrideWithValue(prefs)],child:const MaterialApp(home:ClassroomHubScreen.math())));await t.pump();await t.pump(const Duration(milliseconds:50));expect(find.text('중고등 수학학습소'),findsOneWidget);await t.tap(find.text('중고등 수학학습소'));await t.pump();await t.pump(const Duration(milliseconds:800));await t.pumpAndSettle();expect(find.byType(MidLabEntryScreen),findsOneWidget);gradeCards(7,12);noDialog();expect(find.byKey(open),findsOneWidget);expect(t.takeException(),isNull);
 });
}
