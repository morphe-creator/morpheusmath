library;
import 'dart:convert';
import 'h1_astra_batch1_data.g.dart';
import 'h1_astra_batch2_data.g.dart';
import 'h1_approved_type_review.dart';
import 'h2_astra_text24_data.g.dart';
import 'h2_graph4_native_data.g.dart';
import 'h2_graph4b_native_data.g.dart';
import 'h2_graph4c_native_data.g.dart';
import 'h2_static4_native_data.g.dart';

typedef AstraJson = Map<String, dynamic>;
const h1AstraPilotCodes = {'C3', 'D2', 'H9'};
const h1AstraBatch1Codes = {'B1','B2','B3','B5','BV3','BV3_2','C1','C2','C3','C4','CJ2','CN1','CN2','CN3','CN4','CP1','CP2','CP3','D1','D2','D3','D5','DC1','DC2','DC3','DC4','DC5','E2','E2_2','E3','F1','F2','F3','F4','G1','G2','G3','H2','H3','H8','H9'};
const h1AstraBatch2Codes = {'CJ5','CP4','CP5','CQ1','CQ2','CQ3','CQ4','CQ5','CR1','CR2','CR3','CR4','CR5','CS1','CS2','CS3','CT1','CT2','CT3','CT4','CU1','CU2','CV1','CV2','CV3','CV4','D4','DA5','DD2','DD4','H4','H7','I1','I2','I3','I4','I5','J2','J2_2','J3','J3_2','J4'};
final Map<String, List<AstraJson>> h1AstraFigures = Map.unmodifiable(
  (jsonDecode(h1AstraBatch1FiguresRaw) as AstraJson).map(
    (k,v) => MapEntry(k, List<AstraJson>.unmodifiable((v as List).cast<AstraJson>())),
  ),
);
final Map<String, List<AstraJson>> h1AstraBatch2Figures = Map.unmodifiable(
  (jsonDecode(h1AstraBatch2FiguresRaw) as AstraJson).map(
    (k,v) => MapEntry(k,List<AstraJson>.unmodifiable((v as List).cast<AstraJson>())),
  ),
);
List<AstraJson> h1AstraFigureFor(String name) =>
  h1AstraFigures[name] ?? h1AstraBatch2Figures[name]!;
bool h1AstraHasFigure(String name) =>
  h1AstraFigures.containsKey(name) || h1AstraBatch2Figures.containsKey(name);
bool h1AstraNewFigure(String name) => h1AstraBatch2Figures.containsKey(name);
enum H1AstraPrereqAction { begin, review, exit }
H1AstraPrereqAction h1AstraPrereqAction(AstraJson route) {
  final next=route['next'];
  final review=route['review'];
  final label=route['label'];
  if(label is! String||label.trim().isEmpty) throw StateError('Missing prerequisite label');
  if(next=='안내 읽기'||next=='복습을 마치고 시작'){
    if(review is String&&review.trim().isNotEmpty)return H1AstraPrereqAction.review;
  }else if(next=='예측 시작'||next=='바로 시작'){
    if(review==null)return H1AstraPrereqAction.begin;
  }else if(next=='목록으로 돌아가기'||next=='미완료 복귀'){
    if(review==null)return H1AstraPrereqAction.exit;
  }
  throw StateError('Invalid prerequisite transition');
}
class H1AstraReview {
  H1AstraReview(this.raw);
  final AstraJson raw;
  bool get isH2Graph4 => raw['adapterKind'] == 'h2_graph4_native';
  bool get isH2Graph4b => raw['adapterKind'] == 'h2_graph4b_native';
  bool get isH2Graph4c => raw['adapterKind'] == 'h2_graph4c_native';
  bool get isH2Static4 => raw['adapterKind'] == 'h2_static4_native';
  bool get isH2Text => raw['adapterKind'] == 'h2_text24';
  String get code => raw['code'] as String;
  String get title => raw['title'] as String;
  String get displayTitle => raw['displayTitle'] as String;
  String get difficulty => raw['difficulty'] as String;
  String get problem => raw['problem'] as String;
  List<String> get stageIds => (raw['stageIds'] as List).cast<String>();
  AstraJson get prerequisite => raw['prerequisite'] as AstraJson;
  List<AstraJson> get steps => (raw['steps'] as List).cast<AstraJson>();
  AstraJson get variant => raw['variant'] as AstraJson;
}
Map<String, H1AstraReview> _read(String source, Set<String> codes) {
  final out = <String, H1AstraReview>{};
  for (final row in (jsonDecode(source) as List).cast<AstraJson>()) {
    final r = H1AstraReview(row);
    if (out.containsKey(r.code) || !codes.contains(r.code) ||
        row['status'] != 'review_candidate' || row['source_approved_code'] != r.code ||
        h1ApprovedReviews[r.code]?.title != r.title ||
        h1ApprovedReviews[r.code]?.difficulty != r.difficulty ||
        r.steps.length != 6 || r.problem.isEmpty ||
        r.prerequisite['scored'] != false) {
      throw StateError('Astra pilot identity mismatch: ${r.code}');
    }
    final prereqRoutes=(r.prerequisite['routes'] as List).cast<AstraJson>();
    if(prereqRoutes.length!=3||prereqRoutes.map(h1AstraPrereqAction).toSet().length!=3) {
      throw StateError('Invalid prerequisite branches');
    }
    final exactStages = h1ApprovedStageReviews.entries
        .where((e) => e.value.contains(r.code)).map((e) => e.key).toSet();
    if (exactStages.length != r.stageIds.length ||
        !exactStages.containsAll(r.stageIds)) {
      throw StateError('Astra pilot stage mismatch: ${r.code}');
    }
    for (final s in r.steps) {
      final opts = (s['choices'] as List).cast<String>();
      final fb = (s['feedback'] as List).cast<String>();
      final board = (s['boardAfter'] as List).cast<String>();
      final ans = s['answer'] as String?;
      if (board.isEmpty || board.any((x) => x.isEmpty) ||
          (s['question'] == null
            ? (opts.isNotEmpty || fb.isNotEmpty || ans != null)
            : (opts.length < 2 || opts.toSet().length != opts.length ||
               fb.length != opts.length || !opts.contains(ans) ||
               fb.any((x) => x.isEmpty)))) {
        throw StateError('Astra pilot step invalid: ${r.code}');
      }
      for (final field in ['figureBeforeAsset', 'figureAfterAsset']) {
        if (s[field] != null && !h1AstraHasFigure(s[field] as String)) {
          throw StateError('Astra asset missing: ${s[field]}');
        }
      }
    }
    if (r.variant['figureAfterAsset'] != null &&
        !h1AstraHasFigure(r.variant['figureAfterAsset'] as String)) {
      throw StateError('Astra variant asset missing');
    }
    out[r.code] = r;
  }
  if (out.length != codes.length) throw StateError('Astra pilot count');
  return Map.unmodifiable(out);
}
final h1AstraBatch1Reviews = _read(h1AstraBatch1Raw,h1AstraBatch1Codes);
final h1AstraBatch2Reviews = _read(h1AstraBatch2Raw,h1AstraBatch2Codes);
final h1AstraPilotReviews = Map<String,H1AstraReview>.unmodifiable({for(final code in h1AstraPilotCodes) code:h1AstraBatch1Reviews[code]!});
H1AstraReview? h1AstraReviewFor(String stageId, String code) {
  if (stageId.startsWith('고2-')) {
    final r = h2AstraText24Reviews[code] ?? h2Graph4Reviews[code] ?? h2Graph4bReviews[code] ?? h2Graph4cReviews[code] ?? h2Static4Reviews[code];
    return r != null && r.stageIds.contains(stageId) ? r : null;
  }
  if (!h1AstraBatch1Codes.contains(code) && !h1AstraBatch2Codes.contains(code)) return null;
  final r = h1AstraBatch1Codes.contains(code) ? h1AstraBatch1Reviews[code] : h1AstraBatch2Reviews[code];
  return r != null && r.stageIds.contains(stageId) ? r : null;
}
const h2AstraText24Codes = {'K1','K3','K4','L4','M1','M2','M3','M4','M5','CY1','CY2','M5_2','N2A','N2B','N3','Q1','N2B_2','O1','O2','S3','P1','P2','P3','T1'};
Map<String,H1AstraReview> _readH2Text24() {
  final out=<String,H1AstraReview>{};
  for (final row in (jsonDecode(h2AstraText24Raw) as List).cast<AstraJson>()) {
    final r=H1AstraReview(row);
    final exactStages=h1ApprovedStageReviews.entries.where((e)=>e.value.contains(r.code)).map((e)=>e.key).toSet();
    final novice=row['novicePrerequisiteCandidate'] as AstraJson;
    if(!r.isH2Text || out.containsKey(r.code) || !h2AstraText24Codes.contains(r.code) ||
        row['source_approved_code']!=r.code || row['liveApproved']!=false ||
        h1ApprovedReviews[r.code]?.title!=r.title || h1ApprovedReviews[r.code]?.difficulty!=r.difficulty ||
        exactStages.length!=r.stageIds.length || !exactStages.containsAll(r.stageIds) ||
        r.stageIds.any((x)=>!x.startsWith('고2-')) || r.steps.length!=6 ||
        novice['scored']!=false || novice['affectsProgress']!=false ||
        r.prerequisite['scored']!=false || r.variant['scored']!=false ||
        row.containsKey('optionalVariants') || row.containsKey('figureReviewOnly')) {
      throw StateError('H2 text identity/gate: ${r.code}');
    }
    for(var i=0;i<6;i++){
      final s=r.steps[i];
      for(final k in ['figureBefore','figureAfter','figureBeforeAsset','figureAfterAsset','tableBefore','tableAfter']){
        if(s[k]!=null)throw StateError('H2 text asset not held: ${r.code}');
      }
      final board=(s['boardAfter'] as List).cast<String>();
      if(board.isEmpty || board.any((x)=>x.trim().isEmpty) || s['scored']!=false)throw StateError('H2 board: ${r.code}');
      if(i<3){
        final choices=(s['choices'] as List).cast<String>();
        final ids=(s['choiceIds'] as List).cast<String>();
        final display=(s['displayOrder'] as List).cast<String>();
        final feedback=s['feedbackById'] as AstraJson;
        if(s['question'] is! String || choices.length!=2 || choices.toSet().length!=2 ||
            ids.length!=2 || ids.toSet().length!=2 || display.length!=2 || display.toSet().length!=2 ||
            !ids.toSet().containsAll(display) || !ids.contains(s['answerId']) ||
            choices[ids.indexOf(s['answerId'] as String)]!=s['answer'] ||
            feedback.length!=2 || !ids.every((id)=>feedback[id] is String && (feedback[id] as String).isNotEmpty)){
          throw StateError('H2 prediction: ${r.code}');
        }
      }else if(s['question']!=null || (s['choices'] as List).isNotEmpty){
        throw StateError('H2 reading: ${r.code}');
      }
    }
    if(r.variant['figureBefore']!=null || r.variant['figureAfter']!=null ||
       r.variant['figureBeforeAsset']!=null || r.variant['figureAfterAsset']!=null)throw StateError('H2 variant figure HOLD');
    out[r.code]=r;
  }
  if(out.length!=h2AstraText24Codes.length)throw StateError('H2 count');
  return Map.unmodifiable(out);
}
final h2AstraText24Reviews=_readH2Text24();

const h2Graph4Codes={'L3','Q5_2','N1','P4'};
Map<String,H1AstraReview> _readH2Graph4(){
 final out=<String,H1AstraReview>{};
 for(final row in (jsonDecode(h2Graph4Raw) as List).cast<AstraJson>()){
  final r=H1AstraReview(row);
  final exactStages=h1ApprovedStageReviews.entries.where((e)=>e.value.contains(r.code)).map((e)=>e.key).toSet();
  if(!r.isH2Graph4 || !h2Graph4Codes.contains(r.code)||out.containsKey(r.code)||row['liveApproved']!=false||
     h1ApprovedReviews[r.code]?.title!=r.title||h1ApprovedReviews[r.code]?.difficulty!=r.difficulty||
     exactStages.length!=r.stageIds.length||!exactStages.containsAll(r.stageIds)||r.steps.length!=6)throw StateError('Graph4 identity mismatch');
  out[r.code]=r;
 }
 if(out.length!=4)throw StateError('Graph4 count');
 return Map.unmodifiable(out);
}
final h2Graph4Reviews=_readH2Graph4();
const h2Graph4bCodes={'L7','N4','N5','T4'};
Map<String,H1AstraReview> _readH2Graph4b(){
 final out=<String,H1AstraReview>{};
 for(final row in (jsonDecode(h2Graph4bRaw) as List).cast<AstraJson>()){
  final r=H1AstraReview(row);final novice=row['novicePrerequisiteCandidate'] as AstraJson;
  final exactStages=h1ApprovedStageReviews.entries.where((e)=>e.value.contains(r.code)).map((e)=>e.key).toSet();
  if(!r.isH2Graph4b||!h2Graph4bCodes.contains(r.code)||out.containsKey(r.code)||row['liveApproved']!=false||
   h1ApprovedReviews[r.code]?.title!=r.title||h1ApprovedReviews[r.code]?.difficulty!=r.difficulty||
   exactStages.length!=r.stageIds.length||!exactStages.containsAll(r.stageIds)||r.steps.length!=6||
   novice['scored']!=false||novice['affectsProgress']!=false||r.variant['scored']!=false||
   row.containsKey('optionalVariants')||row.containsKey('figureReviewOnly'))throw StateError('Graph4B identity mismatch');
  for(var i=0;i<6;i++){
   final s=r.steps[i];if(s['figureBefore']!=null||s['figureAfter']!=null||s['figureBeforeAsset']!=null||s['figureAfterAsset']!=null||s['scored']!=false)throw StateError('Graph4B asset gate');
   if(i<3){final ids=(s['choiceIds'] as List).cast<String>();final choices=(s['choices'] as List).cast<String>();final order=(s['displayOrder'] as List).cast<String>();final fb=s['feedbackById'] as AstraJson;
    if(ids.toSet().length!=2||choices.toSet().length!=2||order.toSet().length!=2||!ids.toSet().containsAll(order)||!ids.contains(s['answerId'])||choices[ids.indexOf(s['answerId'] as String)]!=s['answer']||!ids.every((x)=>fb[x] is String))throw StateError('Graph4B prediction');
   }else if(s['question']!=null||(s['choices'] as List).isNotEmpty){throw StateError('Graph4B reading');}
  }
  if(r.variant['figureBefore']!=null||r.variant['figureAfter']!=null||r.variant['figureBeforeAsset']!=null||r.variant['figureAfterAsset']!=null)throw StateError('Graph4B variant asset HOLD');
  out[r.code]=r;
 }
 if(out.length!=4)throw StateError('Graph4B count');
 return Map.unmodifiable(out);
}
final h2Graph4bReviews=_readH2Graph4b();
const h2Graph4cCodes={'L6','N4_2','O5','R1'};
Map<String,H1AstraReview> _readH2Graph4c(){
 final out=<String,H1AstraReview>{};
 for(final row in (jsonDecode(h2Graph4cRaw) as List).cast<AstraJson>()){
  final r=H1AstraReview(row);final novice=row['novicePrerequisiteCandidate'] as AstraJson;
  final exactStages=h1ApprovedStageReviews.entries.where((e)=>e.value.contains(r.code)).map((e)=>e.key).toSet();
  if(!r.isH2Graph4c||!h2Graph4cCodes.contains(r.code)||out.containsKey(r.code)||row['liveApproved']!=false||
   h1ApprovedReviews[r.code]?.title!=r.title||h1ApprovedReviews[r.code]?.difficulty!=r.difficulty||
   exactStages.length!=r.stageIds.length||!exactStages.containsAll(r.stageIds)||r.steps.length!=6||
   novice['scored']!=false||novice['affectsProgress']!=false||r.variant['scored']!=false||
   row.containsKey('optionalVariants')||row.containsKey('figureReviewOnly'))throw StateError('Graph4C identity mismatch');
  for(var i=0;i<6;i++){
   final s=r.steps[i];if(s['figureBefore']!=null||s['figureAfter']!=null||s['figureBeforeAsset']!=null||s['figureAfterAsset']!=null||s['scored']!=false)throw StateError('Graph4C asset gate');
   if(i<3){final ids=(s['choiceIds'] as List).cast<String>();final choices=(s['choices'] as List).cast<String>();final order=(s['displayOrder'] as List).cast<String>();final fb=s['feedbackById'] as AstraJson;
    if(ids.toSet().length!=2||choices.toSet().length!=2||order.toSet().length!=2||!ids.toSet().containsAll(order)||!ids.contains(s['answerId'])||choices[ids.indexOf(s['answerId'] as String)]!=s['answer']||!ids.every((x)=>fb[x] is String))throw StateError('Graph4C prediction');
   }else if(s['question']!=null||(s['choices'] as List).isNotEmpty){throw StateError('Graph4C reading');}
  }
  if(r.variant['figureBefore']!=null||r.variant['figureAfter']!=null||r.variant['figureBeforeAsset']!=null||r.variant['figureAfterAsset']!=null)throw StateError('Graph4C variant asset HOLD');
  out[r.code]=r;
 }
 if(out.length!=4)throw StateError('Graph4C count');
 return Map.unmodifiable(out);
}
final h2Graph4cReviews=_readH2Graph4c();
const h2Static4Codes={'L1','L2','L5','L8'};
Map<String,H1AstraReview> _readH2Static4(){
 final out=<String,H1AstraReview>{};
 for(final row in (jsonDecode(h2Static4Raw) as List).cast<AstraJson>()){
  final r=H1AstraReview(row);final novice=row['novicePrerequisiteCandidate'] as AstraJson;
  final exactStages=h1ApprovedStageReviews.entries.where((e)=>e.value.contains(r.code)).map((e)=>e.key).toSet();
  if(!r.isH2Static4||!h2Static4Codes.contains(r.code)||out.containsKey(r.code)||row['liveApproved']!=false||
   h1ApprovedReviews[r.code]?.title!=r.title||h1ApprovedReviews[r.code]?.difficulty!=r.difficulty||
   exactStages.length!=r.stageIds.length||!exactStages.containsAll(r.stageIds)||r.steps.length!=6||
   novice['scored']!=false||novice['affectsProgress']!=false||r.variant['scored']!=false||
   row.containsKey('optionalVariants')||row.containsKey('figureReviewOnly'))throw StateError('Static4 identity mismatch');
  for(var i=0;i<6;i++){
   final s=r.steps[i];if(s['figureBefore']!=null||s['figureAfter']!=null||s['figureBeforeAsset']!=null||s['figureAfterAsset']!=null||s['scored']!=false)throw StateError('Static4 asset gate');
   if(i<3){final ids=(s['choiceIds'] as List).cast<String>();final choices=(s['choices'] as List).cast<String>();final order=(s['displayOrder'] as List).cast<String>();final fb=s['feedbackById'] as AstraJson;
    if(ids.toSet().length!=2||choices.toSet().length!=2||order.toSet().length!=2||!ids.toSet().containsAll(order)||!ids.contains(s['answerId'])||choices[ids.indexOf(s['answerId'] as String)]!=s['answer']||!ids.every((x)=>fb[x] is String))throw StateError('Static4 prediction');
   }else if(s['question']!=null||(s['choices'] as List).isNotEmpty){throw StateError('Static4 reading');}
  }
  if(r.variant['figureBefore']!=null||r.variant['figureAfter']!=null||r.variant['figureBeforeAsset']!=null||r.variant['figureAfterAsset']!=null)throw StateError('Static4 variant asset HOLD');
  out[r.code]=r;
 }
 if(out.length!=4)throw StateError('Static4 count');
 return Map.unmodifiable(out);
}
final h2Static4Reviews=_readH2Static4();