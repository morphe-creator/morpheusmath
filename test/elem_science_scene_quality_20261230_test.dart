import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/elementary/data/elem_science_courses.dart';
import 'package:morpheusmath/features/science/elementary/domain/elem_science_models.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_art.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_props.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_scene_sticker.dart';
import 'package:morpheusmath/features/science/elementary/presentation/elem_science_webp_slot.dart';

final out=Directory(r'C:\Users\janghwi\ai-commons\board\attachments\hongryeon-elem-science-art-20261230');
String q(Object? v) => '"${(v??'').toString().replaceAll('"','""')}"';
void main() {
  test('all grade 1-6 art model inventory and prop validation', () {
    final rows=<String>['grade,unit,kind,id,prompt,bg,stickers,webp,answer'];
    final unknown=<String>[];
    final missing=<String>[];
    final totals=<String>[];
    for(final course in ElemScienceCourses.all) {
      var steps=0,problems=0,artCount=0,stickers=0,people=0,rainbows=0,webp=0;
      void check(String id,String kind,String prompt,ElemSciArt? art,int? answer,String unit) {
        if(art==null){missing.add('$id $prompt');}
        else {
          artCount++;
          for(final s in art.stickers){
            stickers++;
            expect(s.x.isFinite&&s.y.isFinite&&s.size.isFinite&&s.size>0,isTrue,reason:id);
            expect(s.x,inInclusiveRange(0,1),reason:id);
            expect(s.y,inInclusiveRange(0,1),reason:id);
            if(ElemSciSceneStickerPainter.people.contains(s.glyph))people++;
            if(s.glyph=='🌈')rainbows++;
            if(!ElemSciSceneStickerPainter.handles(s.glyph)&&ElemSciProp.isProp(s.emoji)&&!ElemSciProp.canDraw(ElemSciProp.codeOf(s.emoji)))unknown.add('$id ${s.emoji}');
          }
        }
        final asset=kind=='concept'?elemSciWebpFor(id):null;
        if(asset!=null){
          webp++;
          final f=File(asset);
          expect(f.existsSync(),isTrue,reason:id);
          final b=f.readAsBytesSync();
          expect(b.length,greaterThan(12),reason:id);
          expect(String.fromCharCodes(b.sublist(8,12)),'WEBP',reason:id);
        }
        rows.add([course.grade,unit,kind,id,prompt,art?.bg.name,art?.stickers.map((s)=>'${s.emoji}:${s.x},${s.y},${s.size}').join('|'),asset,answer].map(q).join(','));
      }
      for(final unit in course.units){
        for(final s in unit.steps){steps++;check(s.id,'concept',s.lines.join(' '),s.art,null,unit.id);}
        for(final p in unit.allProblems){problems++;check(p.id,'quiz',p.prompt,p.art,p.answer,unit.id);}
      }
      totals.add('grade ${course.grade}: units=${course.units.length} steps=$steps questions=$problems art=$artCount stickers=$stickers person=$people rainbow=$rainbows webp=$webp');
    }
    out.createSync(recursive:true);
    File('${out.path}/grade1-6-art-inventory.csv').writeAsStringSync(rows.join('\n'));
    File('${out.path}/grade1-6-art-audit.txt').writeAsStringSync([...totals,'missing=${missing.length}','unknown=${unknown.length}',...missing,...unknown].join('\n'));
    for(final line in totals){print(line);}
    print('missing art=${missing.length}; unknown props=${unknown.length}');
    expect(unknown,isEmpty);
  });
  testWidgets('rainbow and child render completely at phone and tablet ratios', (tester) async {
    final p=ElemScienceCourses.grade1.units.first.allProblems.singleWhere((p)=>p.id=='s1-o4');
    expect(p.answer,1);
    expect(p.art!.stickers.map((s)=>s.emoji), containsAll(['🌈','🧒']));
    for(final size in [const Size(300,220),const Size(420,200),const Size(180,240)]){
      final rootKey=GlobalKey();
      await tester.pumpWidget(MaterialApp(home:Center(child:RepaintBoundary(key:rootKey, child:SizedBox.fromSize(size:size,child:ElemSciArtView(art:p.art!))))));
      final rect=tester.getRect(find.byType(ElemSciArtView));
      for(final glyph in ['🌈','🧒']){
        final f=find.byKey(ValueKey('elem-sci-scene-$glyph'));
        expect(f,findsOneWidget);
        final r=tester.getRect(f);
        expect(rect.inflate(.1).contains(r.topLeft),isTrue);
        expect(rect.inflate(.1).contains(r.bottomRight),isTrue);
      }
      expect(find.text('🧒'),findsNothing);
      expect(find.text('🌈'),findsNothing);
      expect(tester.takeException(),isNull);
      await tester.runAsync(() async {
        final boundary=rootKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image=await boundary.toImage(pixelRatio:2);
        final bytes=await image.toByteData(format:ui.ImageByteFormat.png);
        File('${out.path}/rainbow-${size.width.toInt()}x${size.height.toInt()}.png').writeAsBytesSync(bytes!.buffer.asUint8List());
        image.dispose();
      });
    }
  });
  testWidgets('safety concept has all three scenes as concept only', (tester) async {
    final step=ElemScienceCourses.grade1.units.first.steps.last;
    expect(step.id,'g1-senses-s5');
    expect(step.art.stickers.single.glyph,'@safe-observation');
    expect(step.lines.length,3);
    final rootKey=GlobalKey();
    await tester.pumpWidget(MaterialApp(home:Center(child:RepaintBoundary(key:rootKey,child:SizedBox(width:340,height:230,child:ElemSciArtView(art:step.art))))));
    expect(find.byKey(const ValueKey('elem-sci-scene-@safe-observation')),findsOneWidget);
    expect(tester.takeException(),isNull);
    await tester.runAsync(() async {
      final boundary=rootKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image=await boundary.toImage(pixelRatio:2);
      final bytes=await image.toByteData(format:ui.ImageByteFormat.png);
      File('${out.path}/safe-observation.png').writeAsBytesSync(bytes!.buffer.asUint8List());
      image.dispose();
    });
  });
  testWidgets('all replacement people and all registered props stay inside art viewport', (tester) async {
    final glyphs=ElemSciSceneStickerPainter.people;
    for(final g in [...glyphs,'🌈','@safe-observation','@skies','@stringphone']){
      final art=ElemSciArt(ElemSciBg.park,stickers:[ElemSciSticker(g,.95,.95,.65)]);
      await tester.pumpWidget(MaterialApp(home:Center(child:SizedBox(width:180,height:160,child:ElemSciArtView(art:art)))));
      final root=tester.getRect(find.byType(ElemSciArtView));
      final key=ElemSciSceneStickerPainter.handles(g)?'elem-sci-scene-$g':'elem-sci-prop-${ElemSciProp.codeOf(g)}';
      final r=tester.getRect(find.byKey(ValueKey(key)));
      expect(root.inflate(.1).contains(r.topLeft),isTrue,reason:g);
      expect(root.inflate(.1).contains(r.bottomRight),isTrue,reason:g);
      expect(tester.takeException(),isNull);
    }
  });
}
