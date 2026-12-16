import 'dart:io';
import 'package:morpheusmath/features/social/data/social_integrated2_catalog.dart';
void main() {
 for (final u in socialIntegrated2Units) {
 final p = File('docs/social_concepts/${u.id}.txt');
 final l = p.existsSync()?p.readAsLinesSync():<String>[];
 final h = l.where((s)=>s.startsWith('호롱:')).toList();
 final long = h.where((s)=>s.substring(3).trim().runes.length>65).length;
 final s=l.where((x)=>x.startsWith('## Step ')).length;
 final t=l.where((x)=>x.startsWith('표:')||x.startsWith('그래프:')).length;
 final r=l.where((x)=>x.startsWith('## 마지막 정리')).length;
 final eq=u.examQuestions; final qids=eq.map((q)=>q.id).toSet();
 final e5=eq.where((q)=>q.choices.length==5).length;
 print('${u.id}\t${u.title}\t${p.existsSync()}\t$s\t$long/${h.length}\t$t\t$r\t${u.conceptQuestions.length}\t${u.practiceQuestions.length}\t${eq.length}\t$e5\t${eq.length-qids.length}');
 }
}
