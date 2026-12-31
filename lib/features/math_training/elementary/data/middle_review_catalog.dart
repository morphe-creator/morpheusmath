library;

import 'dart:convert';
import 'm1_native_first4.dart';
import 'm3_trig4_native.dart';
import '../domain/elem_course.dart';

typedef MiddleReviewJson = Map<String, dynamic>;

class MiddleReviewEntry {
  MiddleReviewEntry(this.raw);
  late final ElemProblem? nativePrototype = m1NativeReplay(raw);
  late final bool m3NativeReview = m3Trig4NativeReplay(raw);
  final MiddleReviewJson raw;
  String get typeId => raw['typeId'] as String;
  String? get stageId => raw['stageId'] as String?;
  String? get progressStageKey => raw['progressStageKey'] as String?;
  MiddleReviewJson get meta => raw['sourceMetadata'] as MiddleReviewJson;
  String get unit => meta['unit'] as String;
  String get tree => meta['treeId'] as String;
  String get title => typeId=='M3-TRGX-A4'&&m3NativeReview?'정삼각형의 넓이':meta['title'] as String;
  int get grade => unit.startsWith('m1-') ? 7 : unit.startsWith('m2-') ? 8 : unit.startsWith('m3-') ? 9 : 0;
  MiddleReviewJson get pre => raw['pre'] as MiddleReviewJson;
  MiddleReviewJson get evaluation => raw['privateEvaluation'] as MiddleReviewJson;
  MiddleReviewJson? get prerequisite {
    final p=raw['prerequisite'];
    if(p is! MiddleReviewJson || p['kind']!='mini' || p['verified']!=true) return null;
    for(final k in ['question','immediateAnswer','why']){
      final t=p[k];if(t is! String||t.trim().isEmpty)return null;
    }
    return p;
  }
  MiddleReviewJson? get predictionMini {
    final p=raw['predictionMini'];
    if(grade!=9||p is! MiddleReviewJson||p['verified']!=true)return null;
    for(final k in ['question','immediateAnswer']){final t=p[k];if(t is! String||t.trim().isEmpty)return null;}
    return p;
  }
  String? get variantComparison {
    final v=variant;if(grade!=9||v==null||v['requiresComparisonPhase']!=true)return null;
    final c=v['claimsAfterOwnAttempt'];return c is String&&c.trim().isNotEmpty?c:null;
  }
  List<MiddleReviewJson> get verificationRows {
    final v=raw['privateVerificationRows'];
    if(v is! List)return const [];
    return v.whereType<MiddleReviewJson>().where((r)=>r['value'] is String && (r['value'] as String).trim().isNotEmpty).toList(growable:false);
  }
  String get prompt => pre['prompt'] as String;
  List<MiddleReviewJson> get solution => (raw['privateUntilSolution'] as List).cast<MiddleReviewJson>();
  MiddleReviewJson? get comparison => raw['comparison'] as MiddleReviewJson?;
  MiddleReviewJson? get extra => raw['extraVerified'] == true ? raw['extra'] as MiddleReviewJson? : null;
  MiddleReviewJson? get variant => raw['variantVerified'] == true ? raw['variant'] as MiddleReviewJson? : null;
  String get check => raw['check'] as String;
  int? get level => int.tryParse(meta['level'].toString());
  int? get slot {
    final m = RegExp(r'/L([2-6])/T([1-9][0-9]*)$').firstMatch(typeId);
    return m == null ? null : int.tryParse(m.group(2)!);
  }
}

/// Only rows whose representative passed the independent review enter this
/// catalog. Unknown schemas, duplicates, figures with no live renderer and
/// every HOLD fail closed. No student progress keys or generators are created.
class MiddleReviewCatalog {
  MiddleReviewCatalog._(this.entries, this.rejected);
  final List<MiddleReviewEntry> entries;
  final Map<String, String> rejected;

  factory MiddleReviewCatalog.read(String source) {
    final decoded = jsonDecode(source);
    if (decoded is! List) throw const FormatException('Review source must be a list');
    final duplicateCounts = <String,int>{};
    for (final row in decoded) {
      if(row is MiddleReviewJson && row['typeId'] is String) {
        final id = row['typeId'] as String;
        duplicateCounts.update(id, (n)=>n+1, ifAbsent:()=>1);
      }
    }
    final entries=<MiddleReviewEntry>[];
    final rejected=<String,String>{};
    for(final raw in decoded) {
      if(raw is! MiddleReviewJson) continue;
      final id=raw['typeId']?.toString()??'(missing)';
      if(duplicateCounts[id] != 1) {rejected[id]='duplicate ID';continue;}
      try {
        final e=MiddleReviewEntry(raw);
        String? why=_validate(e);
        if(why!=null) {rejected[id]=why;continue;}
        entries.add(e);
      } on Object {
        rejected[id]='malformed typed row';
      }
    }
    // A direct/advanced slot maps to exactly one type. Conflicting identities
    // are rejected together, independent of file input order.
    final routes=<String,int>{};
    String route(MiddleReviewEntry e)=>e.stageId??'${e.progressStageKey}/type-${e.slot}';
    for(final e in entries) {routes.update(route(e),(n)=>n+1,ifAbsent:()=>1);}
    for(final e in entries.where((e)=>routes[route(e)]!=1)) {rejected[e.typeId]='duplicate route';}
    return MiddleReviewCatalog._(
      List.unmodifiable(entries.where((e)=>routes[route(e)]==1)),
      Map.unmodifiable(rejected),
    );
  }

  static bool _text(dynamic s)=> s is String && s.trim().isNotEmpty;
  static bool _texts(dynamic v)=>v is List && v.every(_text);
  static bool _optional(dynamic v,{bool variant=false})=>v is MiddleReviewJson &&
      _text(v['prompt']) && _texts(v['privateUntilTry']) &&
      (v['privateUntilTry'] as List).isNotEmpty && (!variant||_text(v['id']));
  static String? _validate(MiddleReviewEntry e) {
    final r=e.raw;
    if(r['representativeVerified']!=true) return 'representative HOLD';
    if(r['blocks'] is! List || (r['blocks'] as List).isNotEmpty) return 'explicit HOLD';
    if(r.containsKey('nativeM3Review')&&!e.m3NativeReview)return 'M3 exact native identity HOLD';
    if(r['figureState'] is! MiddleReviewJson) return 'figure route unverified';
    if(r['figureState']['requiresFigure']!=false && !(r['figureState']['nativePrototype']==true && r['figureState']['verified']==true && e.nativePrototype!=null)&&!e.m3NativeReview)return 'figure route unverified';
    if(e.meta['typeId']!=e.typeId || !_text(e.title) ||
       !(e.grade==7||e.grade==8||e.grade==9) ||
       !e.tree.startsWith('중${e.grade-6}-')) return 'identity mismatch';
    if(e.stageId!=null) {
      if(e.progressStageKey!=null || e.meta['stageId']!=e.stageId ||
          !e.stageId!.startsWith('${e.tree}/') ||
          !(e.level==1||e.meta['level']=='legacy_applied') ||
          !e.typeId.startsWith('M${e.grade-6}-')) return 'direct route mismatch';
    } else {
      final match=RegExp(r'^(.+)/L([2-6])/T([1-9][0-9]*)$').firstMatch(e.typeId);
      if(match==null || match.group(1)!=e.unit || int.parse(match.group(2)!)!=e.level ||
          e.progressStageKey!='${e.tree}/adv${e.level}' ||
          e.meta['progressStageKey']!=e.progressStageKey) return 'advanced route mismatch';
    }
    if(e.grade==9){
      if(r['prerequisiteVerified']!=true||e.prerequisite==null||e.predictionMini==null)return 'M3 prerequisite/mini HOLD';
      if(!e.m3NativeReview&&(r['figureState']['typeHold']!=false||r['figureState']['originalSampleCount']!=0))return 'M3 source figure HOLD';
      if(r['safeCandidate']!=true||r['sourceMetadata']['originalCourse']!='중3'||e.unit=='m3-quadrel')return 'M3 scope HOLD';
      if(r['variantVerified']!=true||e.variant==null)return 'M3 variant HOLD';
      final compareType=e.typeId.endsWith('/T5');
      if(compareType&&(e.comparison==null||e.variantComparison==null||e.pre['originalProblemChoices'] is! List||(e.pre['originalProblemChoices'] as List).isNotEmpty))return 'M3 comparison HOLD';
      if(!compareType&&(e.comparison!=null||e.variantComparison!=null))return 'M3 unexpected comparison';
    }
    if(!_text(e.prompt)||!_text(e.pre['concept'])||!_text(e.pre['question'])||
       !_texts(e.pre['originalProblemChoices'])||!_text(e.check)||!_text(r['exampleAnswer']))return 'missing core content';
    final options=(e.pre['options'] as List).cast<MiddleReviewJson>();
    if(options.length<2||options.length>3 ||
       options.any((o)=>!_text(o['id'])||!_text(o['text']))||
       options.map((o)=>o['id']).toSet().length!=options.length||
       options.map((o)=>o['text']).toSet().length!=options.length||
       options.where((o)=>o['id']==e.evaluation['answerId']).length!=1||
       !_text(e.evaluation['correctFeedback'])||!_text(e.evaluation['wrongFeedback'])) return 'prediction invalid';
    if(e.solution.isEmpty||e.solution.any((s)=>s['kind']!='field'||!_text(s['key'])||!_text(s['value'])))return 'solution invalid';
    if(e.grade==9&&(e.solution.last['key']!='예제답'||e.solution.where((s)=>s['key']=='왼쪽').any((s)=>!_text(s['coaching']))||e.verificationRows.isEmpty))return 'M3 ordered solution HOLD';
    if(e.comparison!=null && (!_texts(e.comparison!['privateUntilIndependent'])||
       (e.comparison!['privateUntilIndependent'] as List).isEmpty||
       !_texts(e.comparison!['privateUntilCompare'])||
       (e.comparison!['privateUntilCompare'] as List).isEmpty))return 'comparison missing gate';
    if(r['extraVerified']==true&&!_optional(r['extra']))return 'extra invalid';
    if(r['variantVerified']==true&&!_optional(r['variant'],variant:true))return 'variant invalid';
    return null;
  }

  List<MiddleReviewEntry> direct({required int grade,required String tree,required String stage,required String type}) =>
    entries.where((e)=>e.grade==grade&&e.tree==tree&&e.stageId==stage&&e.typeId==type).toList(growable:false);
  List<MiddleReviewEntry> advanced({required int grade,required String unit,required String tree,required int level,required int slots}) {
    final matches=entries.where((e)=>e.grade==grade&&e.unit==unit&&e.tree==tree&&e.level==level&&
      e.stageId==null&&e.progressStageKey=='$tree/adv$level'&&e.slot!=null&&e.slot!>=1&&e.slot!<=slots).toList();
    matches.sort((a,b)=>a.slot!.compareTo(b.slot!));
    return matches;
  }
}
