import 'package:flutter/material.dart';
import '../data/middle_review_catalog.dart';
import '../data/m3_trig4_native.dart';
import '../domain/elem_figure.dart';
import 'elem_hollong.dart';
import 'elem_math_text.dart';
import 'elem_figure_view.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_concept_view.dart';

/// Typed review-only route: no store, reward, assessment or generator.
class MiddleReviewScreen extends StatefulWidget {
  const MiddleReviewScreen({super.key, required this.entry});
  final MiddleReviewEntry entry;
  @override State<MiddleReviewScreen> createState()=>_MiddleReviewScreenState();
}
enum _Phase { start, concept, first, predict, predictionMini, attempt, compare, solution, extraTry, extraSolution, variantTry, variantCompare, variantSolution }
class _MiddleReviewScreenState extends State<MiddleReviewScreen>{
  _Phase phase=_Phase.start;
  String? feedback;
  bool miniAvailable=false;
  _Phase miniReturn=_Phase.attempt;
  int solutionCursor=0;
  final firstLine=TextEditingController(), attempt=TextEditingController(),
    compareLine=TextEditingController(), extraLine=TextEditingController(), variantLine=TextEditingController(), variantCompareLine=TextEditingController();
  final leftScroll=ScrollController();
  @override void dispose(){firstLine.dispose();attempt.dispose();compareLine.dispose();extraLine.dispose();variantLine.dispose();variantCompareLine.dispose();leftScroll.dispose();super.dispose();}
  MiddleReviewEntry get e=>widget.entry;
  bool get solved=>phase.index>=_Phase.solution.index;
  bool get allSolution=>phase.index>_Phase.solution.index||solutionCursor>=e.solution.length-1;
  Iterable<MiddleReviewJson> get visibleSolution=>allSolution?e.solution:e.solution.take(solutionCursor+1);
  void go(_Phase next){setState(()=>phase=next);if(next==_Phase.solution){WidgetsBinding.instance.addPostFrameCallback((_){if(mounted&&leftScroll.hasClients)leftScroll.animateTo(leftScroll.position.maxScrollExtent,duration:const Duration(milliseconds:250),curve:Curves.easeOut);});}}
  void finish()=>Navigator.of(context).pop(true);
  void _beginAttempt(){if(e.grade==9)miniAvailable=true;go(_Phase.attempt);}
  void _openPredictionMini(_Phase ret){miniReturn=ret;go(_Phase.predictionMini);}
  Widget _text(String t,{bool strong=false})=>Padding(padding:const EdgeInsets.only(bottom:7),child:elemMathText(t,style:TextStyle(color:EyChrome.ink,fontWeight:strong?FontWeight.w900:FontWeight.w600,fontSize:15,height:1.45)));
  Widget _button(String key,String label,VoidCallback action)=>Padding(padding:const EdgeInsets.only(top:5),child:OutlinedButton(key:ValueKey(key),onPressed:action,child:Text(label)));
  Widget _input(TextEditingController controller,String key,String hint)=>Padding(padding:const EdgeInsets.symmetric(vertical:8),child:TextField(key:ValueKey(key),controller:controller,maxLines:2,decoration:InputDecoration(border:const OutlineInputBorder(),hintText:hint)));
  List<String> _strings(dynamic v)=>(v as List).cast<String>();
  List<Widget> _lines(dynamic v)=>_strings(v).map((x)=>_text(x)).toList();
  Widget _nativeGiven(){
    final f=e.nativePrototype!.figure!;
    final small=MediaQuery.sizeOf(context).width<560;
    return Column(children:[
      SizedBox(height:small?115:190,child:InkWell(key:const ValueKey('middle-native-zoom'),onTap:()=>showDialog<void>(context:context,builder:(ctx)=>Dialog(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:680,maxHeight:420),child:Padding(padding:const EdgeInsets.all(12),child:Column(mainAxisSize:MainAxisSize.min,children:[Row(children:[const Expanded(child:Text('그림 크게 보기')),IconButton(key:const ValueKey('middle-native-close'),onPressed:()=>Navigator.of(ctx).pop(),icon:const Icon(Icons.close))]),Expanded(child:ElemFigureView(f,key:const ValueKey('middle-native-zoom-figure'),showCaption:false,hideComputedLabels:true,nativeLabelFontFamily:'ElemKoK'))]))))),child:ElemFigureView(f,key:const ValueKey('middle-native-given'),showCaption:false,hideComputedLabels:true,nativeLabelFontFamily:'ElemKoK'))),
      const Text('그림을 누르면 크게 볼 수 있어요.',style:TextStyle(fontSize:11))
    ]);
  }
  Widget? _m3Figure({required bool variant,required bool revealed}){
    final f=m3Trig4Figure(e.typeId,variant:variant,revealed:revealed);if(f==null)return null;
    final state=variant?(revealed?'variant-post':'variant-pre'):(revealed?'rep-post':'rep-pre');
    return Column(key:ValueKey('middle-m3-native-$state'),children:[
      SizedBox(height:MediaQuery.sizeOf(context).width<560?133:200,child:InkWell(key:const ValueKey('middle-m3-zoom'),onTap:()=>showDialog<void>(context:context,builder:(ctx)=>Dialog(insetPadding:const EdgeInsets.all(12),child:Padding(padding:const EdgeInsets.all(8),child:Column(mainAxisSize:MainAxisSize.min,children:[
       SizedBox(height:(MediaQuery.sizeOf(ctx).height*.65).clamp(100.0,390.0).toDouble(),width:MediaQuery.sizeOf(ctx).width*.9,child:ElemFigureView(f,hideComputedLabels:!revealed,nativeLabelFontFamily:'ElemKoK')),
       TextButton(key:const ValueKey('middle-m3-close'),onPressed:()=>Navigator.pop(ctx),child:const Text('닫기'))
      ])))),child:ElemFigureView(f,hideComputedLabels:!revealed,nativeLabelFontFamily:'ElemKoK'))),
      const Text('그림을 누르면 크게 볼 수 있어요.',style:TextStyle(fontSize:11))
    ]);
  }
  List<Widget> _left(){
    if(phase==_Phase.concept && e.prerequisite!=null){
      return [_text('작은 개념 예시',strong:true),KeyedSubtree(key:const ValueKey('middle-mini-question'),child:_text(e.prerequisite!['question'] as String))];
    }
    if(phase==_Phase.predictionMini && e.predictionMini!=null){
      return [_text('작은 유형 예시',strong:true),KeyedSubtree(key:const ValueKey('middle-post-mini-question'),child:_text(e.predictionMini!['question'] as String))];
    }
    if(phase==_Phase.extraTry||phase==_Phase.extraSolution){
      return [_text('추가 문제',strong:true),KeyedSubtree(key:const ValueKey('middle-extra-prompt'),child:_text(e.extra!['prompt'] as String))];
    }
    if(phase==_Phase.variantTry||phase==_Phase.variantCompare||phase==_Phase.variantSolution){
      return [_text('변형 문제',strong:true),KeyedSubtree(key:const ValueKey('middle-variant-prompt'),child:_text(e.variant!['prompt'] as String)),if(e.m3NativeReview)if(_m3Figure(variant:true,revealed:phase==_Phase.variantSolution) case final Widget f)f];
    }
    final out=<Widget>[KeyedSubtree(key:const ValueKey('middle-representative-prompt'),child:_text('대표 문제',strong:true)),_text(e.prompt),..._lines(e.pre['originalProblemChoices']),if(e.nativePrototype?.figure!=null)_nativeGiven(),if(e.m3NativeReview)if(_m3Figure(variant:false,revealed:solved&&allSolution) case final Widget f)f];
    if(solved){
      if(e.nativePrototype?.solutionFigure!=null)out.add(SizedBox(height:190,child:ElemFigureView(e.nativePrototype!.solutionFigure!,key:const ValueKey('middle-native-post'),showCaption:false,nativeLabelFontFamily:'ElemKoK')));
      out.add(_text('풀이 판서',strong:true));
      for(final r in visibleSolution.where((r)=>['왼쪽','예제답','판단'].contains(r['key']))){
        if(r['key']=='예제답'){
          if(allSolution)out.add(KeyedSubtree(key:const ValueKey('middle-final-answer'),child:_text('정답: '+(r['value'] as String),strong:true)));
        }else{out.add(_text(r['value'] as String));}
      }
      if(allSolution) out.add(KeyedSubtree(key:const ValueKey('middle-check-final'),child:_text('검산: ${e.check}')));
    }
    return out;
  }
  void _afterSolution(){if(e.extra!=null){go(_Phase.extraTry);}else if(e.variant!=null){go(_Phase.variantTry);}else{finish();}}
  void _afterExtra(){if(e.variant!=null){go(_Phase.variantTry);}else{finish();}}
  List<Widget> _right(){
    final out=<Widget>[Row(children:[const ElemHollongAvatar(size:42),const SizedBox(width:8),Expanded(child:_text('호롱이와 유형정리',strong:true))])];
    switch(phase){
      case _Phase.start:
        out.addAll([_text('이 문제에 필요한 개념을 알고 있나요?'),_button('middle-known','알고 있어요',()=>go(_Phase.first)),if(e.prerequisite!=null)_button('middle-review',e.grade==9?'아직 안 배웠어요 · 선행 개념':'아직 몰라요 · 작은 예 보기',()=>go(_Phase.concept)),_button('middle-skip-concept','건너뛰기',()=>go(_Phase.first))]);break;
      case _Phase.concept:
        if(e.prerequisite!=null){
          out.addAll([_text('이 짧은 예를 먼저 확인해요.'),
            KeyedSubtree(key:const ValueKey('middle-mini-answer'),child:_text(e.prerequisite!['immediateAnswer'] as String,strong:true)),
            KeyedSubtree(key:const ValueKey('middle-mini-why'),child:_text(e.prerequisite!['why'] as String))]);
        }
        out.add(_button('middle-concept-next','대표 문제로 돌아가기',()=>go(_Phase.first)));
        if(e.grade==9){out.add(_button('middle-concept-practice','함께 풀기 (예측 없이)',_beginAttempt));out.add(_button('middle-concept-exit','나가기',()=>Navigator.of(context).pop(false)));}
        break;
      case _Phase.first:
        out.addAll([_text('처음 확인할 조건이나 풀이 방향을 생각해 보세요.'),_input(firstLine,'middle-first-line','첫 판단'),_button('middle-first-record','예측하기',()=>go(_Phase.predict)),_button('middle-first-skip','첫 판단 건너뛰기',()=>go(_Phase.predict)),_button('middle-direct-attempt','예측 없이 바로 풀기',_beginAttempt)]);break;
      case _Phase.predict:
        out.add(_text(e.pre['question'] as String,strong:true));
        for(final o in (e.pre['options'] as List).cast<MiddleReviewJson>()){
          final id=o['id'] as String;
          out.add(_button('middle-option-$id',o['text'] as String,(){
            if(id==e.evaluation['answerId']){feedback=e.evaluation['correctFeedback'] as String;_beginAttempt();}
            else{setState(()=>feedback=(e.evaluation['wrongFeedbackById'] as Map?)?[id] as String? ?? e.evaluation['wrongFeedback'] as String);}
          }));
        }
        if(feedback!=null){out.add(_text(feedback!));if(e.predictionMini!=null)out.add(_button('middle-post-mini-wrong','작은 유형 예시',()=>_openPredictionMini(_Phase.predict)));}
        out.add(_button('middle-prediction-skip','예측 건너뛰기',(){feedback=null;_beginAttempt();}));break;
      case _Phase.predictionMini:
        out.add(KeyedSubtree(key:const ValueKey('middle-post-mini-answer'),child:_text(e.predictionMini!['immediateAnswer'] as String,strong:true)));
        out.add(_button('middle-post-mini-next','대표 문제로 돌아가기',()=>go(miniReturn)));break;
      case _Phase.attempt:
        if(feedback!=null)out.add(_text(feedback!));
        if(e.predictionMini!=null&&miniAvailable)out.add(_button('middle-post-mini','작은 유형 예시',()=>_openPredictionMini(_Phase.attempt)));
        out.addAll([_text('직접 풀어 보고 식이나 결론을 적어 보세요.'),_input(attempt,'middle-attempt','내 풀이'),_button('middle-reveal',e.comparison==null?'풀이 확인':'두 풀이 비교하기',()=>go(e.comparison==null?_Phase.solution:_Phase.compare))]);break;
      case _Phase.compare:
        out.addAll(_lines(e.comparison!['privateUntilIndependent']));
        out.add(_input(compareLine,'middle-compare-attempt','두 풀이의 차이')); if(e.grade!=9)out.add(_button('middle-compare-reveal','판단과 풀이 확인',()=>go(_Phase.solution)));break;
      case _Phase.solution:
        if(allSolution && e.comparison!=null)out.addAll(_lines(e.comparison!['privateUntilCompare']));
        // The left pane receives the actual calculation only after explicit
        // reveal; the right pane explains the method and verifies the result.
        final row=e.solution[solutionCursor];
        if(e.grade==9||e.nativePrototype!=null){final coaching=row['coaching'];if(coaching is String&&coaching.trim().isNotEmpty)out.add(_text(coaching));}
        else{out.add(_text(row['value'] as String));}
        if(!allSolution){
          out.add(_button('middle-solution-next','다음 풀이 단계',()=>setState(()=>solutionCursor++)));
        }else{
          for(final r in e.verificationRows)out.add(_text(r['value'] as String));
          // M3 keeps the final check once per pane, not twice in the same pane.
          if(e.grade!=9||!e.verificationRows.any((r)=>r['value']==e.check))out.add(_text(e.check));
          // Final navigation is pinned below the scrollable explanation.
        }
        break;
      case _Phase.extraTry:
        out.addAll([_text('앞 문제의 판서는 닫았어요. 이 문제를 독립적으로 풀어 보세요.'),_input(extraLine,'middle-extra-attempt','추가 문제 풀이'),_button('middle-extra-reveal','풀이 확인',()=>go(_Phase.extraSolution)),_button('middle-extra-skip','건너뛰기',_afterExtra)]);break;
      case _Phase.extraSolution:
        out.addAll(_lines(e.extra!['privateUntilTry']));out.add(_button('middle-variant-next',e.variant!=null?'변형 문제':'유형정리 완료',_afterExtra));break;
      case _Phase.variantTry:
        out.addAll([_text('앞 문제의 판서는 닫았어요. 새 조건만 보고 풀어 보세요.'),_input(variantLine,'middle-variant-attempt','변형 문제 풀이'),_button('middle-variant-reveal',e.variantComparison==null?'풀이 확인':'두 풀이 비교하기',()=>go(e.variantComparison==null?_Phase.variantSolution:_Phase.variantCompare)),_button('middle-variant-skip','건너뛰기',finish)]);break;
      case _Phase.variantCompare:
        out.add(KeyedSubtree(key:const ValueKey('middle-variant-claims'),child:_text(e.variantComparison!)));
        out.add(_input(variantCompareLine,'middle-variant-compare-attempt','두 풀이의 차이'));break;
      case _Phase.variantSolution:
        out.addAll(_lines(e.variant!['privateUntilTry']));out.add(_button('middle-finish','유형정리 완료',finish));break;
    }
    return out;
  }
  @override Widget build(BuildContext context){
    final theme=EyChrome.theme(Theme.of(context));
    return Theme(data:theme,child:Scaffold(backgroundColor:EyChrome.paper,
      appBar:AppBar(title:Text(e.title),leading:IconButton(key:const ValueKey('middle-back'),onPressed:()=>Navigator.of(context).pop(false),icon:const Icon(Icons.arrow_back))),
      body:LayoutBuilder(builder:(context,box){
        final left=EyPaperCard(child:ListView(key:const ValueKey('middle-left-pane'),controller:leftScroll,padding:const EdgeInsets.all(12),children:_left()));
        final right=EyPaperCard(child:Column(children:[
          Expanded(child:ListView(key:PageStorageKey('middle-$phase'),padding:const EdgeInsets.all(12),children:_right())),
          if(e.grade==9&&phase==_Phase.compare)Padding(padding:const EdgeInsets.fromLTRB(8,0,8,8),child:SizedBox(width:double.infinity,child:_button('middle-compare-reveal','판단과 풀이 확인',()=>go(_Phase.solution)))),
          if(e.grade==9&&phase==_Phase.variantCompare)Padding(padding:const EdgeInsets.fromLTRB(8,0,8,8),child:SizedBox(width:double.infinity,child:_button('middle-variant-compare-reveal','판단과 풀이 확인',()=>go(_Phase.variantSolution)))),
          if(phase==_Phase.solution&&allSolution)Padding(padding:const EdgeInsets.fromLTRB(8,0,8,8),child:SizedBox(width:double.infinity,child:_button('middle-extra-next',e.extra!=null?'추가 문제':e.variant!=null?'변형 문제':'유형정리 완료',_afterSolution))),
        ]));
        return Padding(padding:const EdgeInsets.all(6),child:box.maxWidth>=560?
          Row(children:[Expanded(flex:44,child:left),const SizedBox(width:6),Expanded(flex:56,child:right)]):
          Column(children:[Expanded(flex:e.nativePrototype!=null?54:40,child:left),const SizedBox(height:6),Expanded(flex:e.nativePrototype!=null?46:60,child:right)]));
      })));
  }
}
