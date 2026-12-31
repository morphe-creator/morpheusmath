library;
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../data/h1_astra_batch_review.dart';
import '../data/h2_graph4_native.dart';
import '../data/h2_graph4b_native.dart';
import '../data/h2_graph4c_native.dart';
import '../data/h2_static4_geometry.dart';
import 'h2_static4_view.dart';
import 'elem_figure_view.dart';
import 'elem_widgets.dart';
import 'elem_ink.dart';
import 'elem_hollong.dart';
import 'elem_math_text.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_concept_view.dart';

class H1AstraReviewScreen extends StatefulWidget {
  const H1AstraReviewScreen({super.key, required this.review});
  final H1AstraReview review;
  @override State<H1AstraReviewScreen> createState() => _H1AstraReviewScreenState();
}
class _H1AstraReviewScreenState extends State<H1AstraReviewScreen> {
  // -2 prerequisite, -1 prerequisite explanation, 0..5 steps, 6 variant.
  int _page = -2;
  final _complete = <int>{};
  final _frames = <int,int>{};
  int? _picked;
  bool _variantRevealed = false;
  final _leftScroll = ScrollController();
  @override void dispose() { _leftScroll.dispose(); super.dispose(); }
  void _latestBoard() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if(mounted && _leftScroll.hasClients) _leftScroll.jumpTo(_leftScroll.position.maxScrollExtent);
    });
  }
  List<AstraJson> get _steps => widget.review.steps;
  AstraJson get _step => _steps[_page];
  bool get _done => _complete.contains(_page);
  List<dynamic> _tables(AstraJson s) => (s['tableAfter'] as List?) ?? const [];
  int _frame(int i) => _frames[i] ?? 0;
  void _go(int i) => setState(() {
    _page = i;
    _picked = i >= 0 && i < _steps.length && _complete.contains(i)
      ? (_steps[i]['choices'] as List).indexOf(_steps[i]['answer']) : null;
    if (_picked == -1) _picked = null;
  });
  void _pick(int i) {
    if (_done) return;
    setState(() {
      _picked = i;
      if ((_step['choices'] as List)[i] == _step['answer']) {
        if (_tables(_step).length <= 1) {
          _complete.add(_page);
          if (_tables(_step).isNotEmpty) _frames[_page] = 1;
        }
      }
    });
    if(_done) _latestBoard();
  }
  void _readStep() { setState(() {
    final n = _tables(_step).length;
    if (n > 0) _frames[_page] = math.min(_frame(_page)+1,n);
    if (n == 0 || _frame(_page) == n) _complete.add(_page);
  }); _latestBoard(); }
  Widget _text(String value,{double size=14,Color? color,FontWeight weight=FontWeight.w600}) =>
    elemMathText(value,style:TextStyle(color:color??EyChrome.ink,fontSize:size,height:1.4,fontWeight:weight,fontFamily:Theme.of(context).textTheme.bodyMedium?.fontFamily,fontFamilyFallback:Theme.of(context).textTheme.bodyMedium?.fontFamilyFallback));
  Widget _heading(String text)=>_text(text,size:15,color:EyChrome.seal,weight:FontWeight.w900);
  Widget _figureCanvas(String name, {String? key}) {
    final newFigure=h1AstraNewFigure(name);
    final w=newFigure?680.0:640.0, h=newFigure?410.0:370.0;
    return AspectRatio(aspectRatio:w/h,child:CustomPaint(
      key: ValueKey(key??'astra-figure-$name'),
      painter:_AstraFigurePainter(h1AstraFigureFor(name),
        Theme.of(context).textTheme.bodyMedium?.fontFamily,w,h)));
  }
  Widget _diagram(String name) {
    final content=_figureCanvas(name);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical:5),
      child:!h1AstraNewFigure(name)?content:Column(
        crossAxisAlignment:CrossAxisAlignment.stretch,
        children:[
          Align(alignment:Alignment.centerRight,child:TextButton(
            key:ValueKey('astra-zoom-$name'),
            onPressed:()=>_zoom(name),
            child:_text('그림 확대',size:12,color:EyChrome.seal,weight:FontWeight.w900))),
          content,
        ],
      ),
    );
  }
  void _zoom(String name) {
    // Only the already visible figure path is passed to this local route.
    Navigator.of(context).push<void>(MaterialPageRoute(builder:(_)=>
      _AstraZoomInkPage(
        name:name,
        figureBuilder:()=>_figureCanvas(name,key:'astra-zoom-canvas-$name'),
      )));
  }
  Widget _table(AstraJson t, String key) {
    final rows = ['coefficients','products','result'];
    final headings = ['계수','곱','합'];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical:6),
      child: Table(
        key:ValueKey(key),
        border:TableBorder.all(color:EyChrome.inkSoft.withValues(alpha:.3)),
        children:[
          TableRow(children:[
            for (final cell in ['조립수', t['divisorRoot']?.toString()??'', '', '', ''])
              Padding(padding:const EdgeInsets.all(3),child:Center(child:_text(cell,size:11))),
          ]),
          for (var i=0;i<rows.length;i++) TableRow(children:[
            for (final cell in [headings[i],...(t[rows[i]] as List).map((v)=>v?.toString()??'')])
              Padding(padding:const EdgeInsets.all(3),child:Center(child:_text(cell,size:11))),
          ]),
        ],
      ),
    );
  }
  List<Widget> _leftContents() {
    final widgets = <Widget>[];
    if (_page >= 0) {
      final max = math.min(_page,_steps.length-1);
      final diagrams = <String>{};
      AstraJson? table;
      String tableKey='astra-table-initial';
      for(var i=0;i<=max;i++) {
        final s=_steps[i];
        if (s['figureBeforeAsset'] case String f) diagrams.add(f);
        if (s['tableBefore'] case AstraJson t) table=t;
        if (_frame(i)>0) {
          table=(_tables(s)[_frame(i)-1] as AstraJson);
          tableKey='astra-table-$i-${_frame(i)}';
        }
        if (_complete.contains(i) && s['figureAfterAsset'] is String) {
          if (s['figureBeforeAsset'] is String) diagrams.remove(s['figureBeforeAsset']);
          // A later solved illustration replaces its earlier scaffold.
          if (diagrams.isNotEmpty) diagrams.clear();
          diagrams.add(s['figureAfterAsset'] as String);
        }
      }
      for (final f in diagrams) {widgets.add(_diagram(f));}
      if (table!=null) widgets.add(_table(table,tableKey));
      final visible=[for(var i=0;i<=max;i++) if(_complete.contains(i)) i];
      if (visible.isNotEmpty) {
        widgets.addAll([const Divider(),_heading('차근차근 정리한 풀이')]);
        for(final i in visible) {
          final lines=(_steps[i]['boardAfter'] as List).cast<String>();
          for(var j=0;j<lines.length;j++) {
            widgets.add(Padding(
              key:ValueKey('astra-board-$i-$j'),
              padding:const EdgeInsets.only(top:5),
              child:_text(lines[j],weight:FontWeight.w800)));
          }
        }
      }
    }
    return widgets;
  }
  Widget _button(String key,String label,VoidCallback? call,{bool outlined=false}) =>
    outlined?OutlinedButton(key:ValueKey(key),onPressed:call,style:elemOutlined(),child:_text(label,color:call==null?EyChrome.inkSoft:EyChrome.ink)):
      FilledButton(key:ValueKey(key),onPressed:call,style:elemFilled(),child:_text(label,color:call==null?EyChrome.inkSoft:Colors.white));
  Widget _right() {
    final prereq=widget.review.prerequisite;
    if (_page==-2) {
      final routes=(prereq['routes'] as List).cast<AstraJson>();
      return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        _heading('먼저 확인해 볼까요?'),const SizedBox(height:5),
        Expanded(child:ListView(children:[
          _text(prereq['prompt'] as String,size:15),
          const SizedBox(height:8),
          for(var i=0;i<routes.length;i++) Padding(
            padding:const EdgeInsets.only(bottom:6),
            child:_button('astra-prereq-$i',routes[i]['label'] as String,
              (){
                switch(h1AstraPrereqAction(routes[i])){
                  case H1AstraPrereqAction.begin:_go(0);
                  case H1AstraPrereqAction.review:_go(-1);
                  case H1AstraPrereqAction.exit:Navigator.pop(context,false);
                }
              },outlined:true)),
        ])),
      ]);
    }
    if (_page==-1) {
      final reviewRoute=(prereq['routes'] as List).cast<AstraJson>().singleWhere((r)=>h1AstraPrereqAction(r)==H1AstraPrereqAction.review);
      final explanation=reviewRoute['review'] as String;
      return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        _heading('필요한 개념만 짧게'),
        Expanded(child:SingleChildScrollView(child:_text(explanation,size:15))),
        _button('astra-prereq-continue','예측 시작',()=>_go(0)),
      ]);
    }
    if (_page==_steps.length) {
      final v=widget.review.variant;
      return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        _heading('비슷한 문제 · 풀이 비교'),
        Expanded(child:ListView(children:[
          _text(v['problem'] as String,size:15,weight:FontWeight.w800),
          const SizedBox(height:8),
          if(!_variantRevealed) _button('astra-variant-reveal','풀이 비교 보기',
              ()=>setState(()=>_variantRevealed=true),outlined:true),
          if(_variantRevealed)...[
            _text(v['reason'] as String),
            for(final line in (v['solution'] as List).cast<String>()) Padding(
              padding:const EdgeInsets.only(top:6),child:_text(line)),
            if(v['figureAfterAsset'] case String name) _diagram(name),
          ],
        ])),
        Row(children:[
          _button('astra-prev','이전 단계',()=>_go(_steps.length-1),outlined:true),
          const Spacer(),
          _button('astra-finish','문제풀이 시작',_variantRevealed?()=>Navigator.pop(context,true):null),
        ]),
      ]);
    }
    final s=_step;
    final choices=(s['choices'] as List).cast<String>();
    final feedback=(s['feedback'] as List).cast<String>();
    final picked=_picked;
    final isCorrect=picked!=null&&choices[picked]==s['answer'];
    final frames=_tables(s).length;
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      _heading('Step ${_page+1} · ${s['label']}'),
      const SizedBox(height:5),
      Expanded(child:SingleChildScrollView(key:ValueKey('astra-step-$_page'),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        if (widget.review.code=='C3' && _page==1) ...[
          _text('조립제법에서 1을 내리고 2를 곱해 다음 칸에 더해.',size:15),
          if (_frame(_page)>=2) _text('−4+2=−2',size:15),
          if (_frame(_page)>=3) _text('1−4=−3',size:15),
          if (_frame(_page)>=4) _text('6−6=0으로 이어져. 마지막 칸은 나머지야.',size:15),
        ] else _text(s['explain'] as String,size:15),
        if(s['question'] case String question)...[
          const SizedBox(height:8),
          _text(question,weight:FontWeight.w900,size:15),
          const SizedBox(height:4),
          for(var i=0;i<choices.length;i++) Padding(
            padding:const EdgeInsets.only(bottom:5),
            child:OutlinedButton(
              key:ValueKey('astra-option-$i'),
              onPressed:_done?null:()=>_pick(i),
              style:elemOutlined().copyWith(
                foregroundColor:const WidgetStatePropertyAll(EyChrome.ink),
                backgroundColor:WidgetStatePropertyAll(picked==i
                  ?(isCorrect?const Color(0xFFEAF7EE):const Color(0xFFFFF2E6))
                  :Colors.white),
              ),
              child:Align(alignment:Alignment.centerLeft,child:_text(
                '${String.fromCharCode(65+i)}. ${choices[i]}')),
            )),
          if(picked!=null) Container(
            key:const ValueKey('astra-feedback'),
            padding:const EdgeInsets.all(8),
            decoration:BoxDecoration(
              color:isCorrect?const Color(0xFFEAF7EE):const Color(0xFFFFF2E6),
              borderRadius:BorderRadius.circular(8)),
            child:_text(feedback[picked])),
        ],
        if(!_done && (choices.isEmpty || isCorrect)) Padding(
          padding:const EdgeInsets.only(top:8),
          child:_button('astra-read',
            frames>0?'조립제법 ${_frame(_page)+1}/$frames 보기':'왼쪽에 정리하기',
            _readStep,outlined:true)),
      ]))),
      const SizedBox(height:4),
      Row(children:[
        _button('astra-prev','이전 단계',()=>_go(_page-1),outlined:true),
        const Spacer(),
        _button('astra-next',_page==_steps.length-1?'변형 비교':'다음 단계',_done?()=>_go(_page+1):null),
      ]),
    ]);
  }
  @override Widget build(BuildContext context) {
    if (widget.review.isH2Text || widget.review.isH2Graph4 || widget.review.isH2Graph4b || widget.review.isH2Graph4c || widget.review.isH2Static4) return _H2TextReview(review:widget.review);
    final review=widget.review;
    return Theme(data:EyChrome.theme(Theme.of(context)),child:Scaffold(
      backgroundColor:EyChrome.paper,body:SafeArea(child:Padding(
        padding:const EdgeInsets.fromLTRB(12,6,12,8),
        child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          Row(children:[
            IconButton(key:const ValueKey('astra-back'),tooltip:'목록으로',
              onPressed:()=>Navigator.pop(context,false),
              icon:_text('←',size:23,weight:FontWeight.w900)),
            Expanded(child:_text('${review.title} · ${review.difficulty}',size:17,weight:FontWeight.w900)),
            _text(_page<0?'개념 준비':_page==_steps.length?'변형 비교':'${_page+1} / ${_steps.length}',color:EyChrome.seal),
          ]),
          Expanded(child:Row(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
            Expanded(flex:44,child:EyPaperCard(
              key:const ValueKey('astra-board'),padding:const EdgeInsets.all(10),
              child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
                _heading('대표 문제'),const SizedBox(height:5),
                _text(review.problem,size:15,weight:FontWeight.w800),
                Expanded(child:SingleChildScrollView(
                  controller:_leftScroll,
                  child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:_leftContents()))),
              ]))),
            const SizedBox(width:8),
            Expanded(flex:56,child:EyPaperCard(
              padding:const EdgeInsets.all(10),
              child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
                Row(children:[const ElemHollongAvatar(size:32),const SizedBox(width:6),_heading('호롱이와 함께')]),
                const SizedBox(height:3),
                Expanded(child:_right()),
              ]))),
          ])),
        ]),
      )),
    ));
  }
}

class _AstraFigurePainter extends CustomPainter {
  _AstraFigurePainter(this.primitives,this.fontFamily,this.width,this.height);
  final List<AstraJson> primitives;
  final String? fontFamily;
  final double width,height;
  double _n(AstraJson p,String k,[double fallback=0])=>double.tryParse(p[k]?.toString()??'')??fallback;
  Color? _c(dynamic v) {
    final s=v?.toString();
    if(s==null||s=='none')return null;
    if(s=='white')return Colors.white;
    if(s=='black')return Colors.black;
    if(s.startsWith('#')&&s.length==7)return Color(int.parse('FF'+s.substring(1),radix:16));
    throw StateError('Unsupported SVG color $s');
  }
  Paint _paint(Color c,{double? width}) => Paint()
    ..color=c..isAntiAlias=true
    ..style=width==null?PaintingStyle.fill:PaintingStyle.stroke
    ..strokeWidth=width??1;
  void _shape(Canvas c,Path path,AstraJson p) {
    final fill=_c(p['fill']),stroke=_c(p['stroke']);
    if(fill!=null)c.drawPath(path,_paint(fill));
    if(stroke!=null)c.drawPath(path,_paint(stroke,width:_n(p,'stroke-width',1)));
  }
  @override void paint(Canvas canvas,Size size) {
    canvas.save();canvas.scale(size.width/width,size.height/height);
    int clipDepth=0;
    for(final p in primitives) {
      switch(p['tag']) {
        case 'clipStart':
          canvas.save();clipDepth++;
          canvas.clipRect(Rect.fromLTWH(_n(p,'x'),_n(p,'y'),_n(p,'width'),_n(p,'height')));
        case 'clipEnd':
          if(clipDepth<1)throw StateError('Invalid local figure clip');
          canvas.restore();clipDepth--;
        case 'rect':
          _shape(canvas,Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(_n(p,'x'),_n(p,'y'),_n(p,'width'),_n(p,'height')),Radius.circular(_n(p,'rx')))),p);
        case 'circle':
          _shape(canvas,Path()..addOval(Rect.fromCircle(center:Offset(_n(p,'cx'),_n(p,'cy')),radius:_n(p,'r'))),p);
        case 'polyline':
          final pairs=(p['points'] as String).trim().split(RegExp(r'\s+')).map((v)=>v.split(',').map(double.parse).toList()).toList();
          final path=Path()..moveTo(pairs.first[0],pairs.first[1]);
          for(final pair in pairs.skip(1)){path.lineTo(pair[0],pair[1]);}
          _shape(canvas,path,p);
        case 'line':
          final a=Offset(_n(p,'x1'),_n(p,'y1')),b=Offset(_n(p,'x2'),_n(p,'y2'));
          final paint=_paint(_c(p['stroke'])!,width:_n(p,'stroke-width',1));
          final dash=p['stroke-dasharray']?.toString();
          if(dash==null||dash=='none'){canvas.drawLine(a,b,paint);}
          else {
            final ds=dash.split(RegExp(r'[ ,]+')).map(double.parse).toList();
            final distance=(b-a).distance;
            if(distance>0&&ds.isNotEmpty&&ds.every((x)=>x>0)) {
              double pos=0;int k=0;
              while(pos<distance){final end=math.min(distance,pos+ds[k%ds.length]);
                if(k.isEven)canvas.drawLine(a+(b-a)*(pos/distance),a+(b-a)*(end/distance),paint);
                pos=end;k++;
              }
            }
          }
        case 'text':
          final font=_n(p,'font-size',17);
          final text=p['text'] as String;
          void drawText(TextStyle style) {
            final tp=TextPainter(text:TextSpan(text:text,style:style),textDirection:TextDirection.ltr)..layout();
            final baseline=tp.computeDistanceToActualBaseline(TextBaseline.alphabetic);
            tp.paint(canvas,Offset(_n(p,'x')-tp.width/2,_n(p,'y')-baseline));
            tp.dispose();
          }
          final base=TextStyle(fontSize:font,fontFamily:fontFamily,fontWeight:p['font-weight']=='bold'?FontWeight.bold:FontWeight.normal);
          final stroke=_c(p['stroke']);
          if(stroke!=null)drawText(base.copyWith(foreground:_paint(stroke,width:_n(p,'stroke-width',1))));
          drawText(base.copyWith(color:_c(p['fill'])??Colors.black));
        default:throw StateError('Unexpected figure primitive');
      }
    }
    if(clipDepth!=0)throw StateError('Unclosed local figure clip');
    canvas.restore();
  }
  @override bool shouldRepaint(covariant _AstraFigurePainter oldDelegate)=>oldDelegate.primitives!=primitives||oldDelegate.fontFamily!=fontFamily||oldDelegate.width!=width||oldDelegate.height!=height;
}
/// Enlarged figure only; graph and transparent ink share one transformed child.
/// Coordinates are stored in the reviewed SVG's canonical 680×410 units.
class _AstraZoomInkPage extends StatefulWidget {
  const _AstraZoomInkPage({required this.name,required this.figureBuilder});
  final String name;
  final Widget Function() figureBuilder;
  @override State<_AstraZoomInkPage> createState()=>_AstraZoomInkPageState();
}
class _AstraZoomInkPageState extends State<_AstraZoomInkPage> {
  static const _source=Size(680,410);
  final _ink=ElemInkController();
  final _transform=TransformationController();
  final _pointers=<int>{};
  List<Offset> _pending=[];
  int? _active;
  bool _drawing=false;

  @override void dispose(){
    _ink.dispose();
    _transform.dispose();
    super.dispose();
  }
  Offset _canonical(Offset p,Size local)=>Offset(
    (p.dx/local.width).clamp(0.0,1.0).toDouble()*_source.width,
    (p.dy/local.height).clamp(0.0,1.0).toDouble()*_source.height,
  );
  void _changeMode(bool drawing){
    if(_drawing==drawing)return;
    setState((){
      _drawing=drawing;
      _pointers.clear();
      _active=null;
      _pending=[];
    });
  }
  void _down(PointerDownEvent e,Size size){
    if(!_drawing||size.isEmpty||e.buttons==0)return;
    _pointers.add(e.pointer);
    if(_pointers.length!=1){
      // A two-finger touch while writing never leaves an accidental ink mark.
      setState((){_active=null;_pending=[];});
      return;
    }
    setState((){
      _active=e.pointer;
      _pending=[_canonical(e.localPosition,size)];
    });
  }
  void _move(PointerMoveEvent e,Size size){
    if(!_drawing||_active!=e.pointer||_pointers.length!=1||size.isEmpty)return;
    final p=_canonical(e.localPosition,size);
    if(_pending.isNotEmpty&&(p-_pending.last).distance<0.25)return;
    setState(()=>_pending=[..._pending,p]);
  }
  void _up(PointerUpEvent e,Size size){
    _pointers.remove(e.pointer);
    if(_active!=e.pointer)return;
    final points=List<Offset>.of(_pending);
    if(points.isNotEmpty&&!size.isEmpty){
      final last=_canonical(e.localPosition,size);
      if((last-points.last).distance>=0.25)points.add(last);
    }
    setState((){_active=null;_pending=[];});
    if(points.isEmpty)return;
    _ink.beginStroke(points.first);
    for(final p in points.skip(1)){_ink.appendPoint(p);}
    _ink.endStroke();
  }
  void _cancel(PointerCancelEvent e){
    _pointers.remove(e.pointer);
    if(_active==e.pointer)setState((){_active=null;_pending=[];});
  }
  Widget _label(BuildContext context,String text,{Color? color,double size=14}) =>
    elemMathText(text,style:TextStyle(
      color:color??EyChrome.ink,fontSize:size,fontWeight:FontWeight.w800,
      fontFamily:Theme.of(context).textTheme.bodyMedium?.fontFamily,
      fontFamilyFallback:Theme.of(context).textTheme.bodyMedium?.fontFamilyFallback,
    ));
  Widget _mode(BuildContext context,bool drawing){
    final active=_drawing==drawing;
    return Semantics(selected:active,child:TextButton(
      key:ValueKey(drawing?'astra-zoom-mode-ink':'astra-zoom-mode-view'),
      style:elemInkToolStyle(active:active),
      onPressed:()=>_changeMode(drawing),
      child:_label(context,drawing?'필기':'이동·확대',
        color:active?EyChrome.scheme.onPrimary:EyChrome.ink),
    ));
  }
  @override Widget build(BuildContext context){
    return Theme(data:EyChrome.theme(Theme.of(context)),child:Scaffold(
      backgroundColor:EyChrome.paper,
      body:SafeArea(child:Column(children:[
        Padding(padding:const EdgeInsets.symmetric(horizontal:8),
          child:LayoutBuilder(builder:(ctx,constraints){
            final compact=constraints.maxWidth<740||
              MediaQuery.textScalerOf(ctx).scale(14)>17;
            final controls=ElemInkToolbar(controller:_ink,enabled:_drawing,
              leading:[_mode(ctx,false),_mode(ctx,true)]);
            final title=Row(children:[
              IconButton(key:const ValueKey('astra-zoom-back'),tooltip:'이전 그림으로',
                onPressed:()=>Navigator.pop(ctx),icon:_label(ctx,'←',size:23)),
              Expanded(child:_label(ctx,_drawing?'그림 필기':'그림 확대',color:EyChrome.seal,size:15)),
            ]);
            if(compact)return Column(children:[title,controls]);
            return Row(children:[SizedBox(width:160,child:title),Expanded(child:controls)]);
          })),
        Padding(padding:const EdgeInsets.symmetric(horizontal:12,vertical:3),
          child:Align(alignment:Alignment.centerLeft,
            child:_label(context,_drawing?'한 손가락으로 필기 · 이동·확대로 전환하면 다시 확대할 수 있어요'
              :'두 손가락으로 확대 · 필기를 누르면 그림 위에 쓸 수 있어요',size:12,color:EyChrome.inkSoft))),
        Expanded(child:LayoutBuilder(builder:(ctx,constraints){
          final w=math.min(constraints.maxWidth,constraints.maxHeight*_source.width/_source.height);
          final size=Size(w,w*_source.height/_source.width);
          return Center(child:InteractiveViewer(
            key:ValueKey('astra-zoom-view-${widget.name}'),
            transformationController:_transform,
            minScale:1,maxScale:4,
            panEnabled:!_drawing,scaleEnabled:!_drawing,
            child:SizedBox(width:size.width,height:size.height,child:Stack(
              fit:StackFit.expand,
              children:[
                widget.figureBuilder(),
                IgnorePointer(ignoring:!_drawing,child:Listener(
                  key:const ValueKey('astra-zoom-ink-surface'),
                  behavior:HitTestBehavior.opaque,
                  onPointerDown:(e)=>_down(e,size),
                  onPointerMove:(e)=>_move(e,size),
                  onPointerUp:(e)=>_up(e,size),
                  onPointerCancel:_cancel,
                  child:ListenableBuilder(listenable:_ink,builder:(ctx,_){
                    final strokes=[..._ink.strokes,
                      if(_pending.isNotEmpty)ElemInkStroke(points:_pending,
                        eraser:_ink.eraser,pen:_ink.pen)];
                    return CustomPaint(
                      key:const ValueKey('astra-zoom-ink-paint'),
                      painter:_AstraNormalizedInkPainter(strokes,_source),
                      child:const SizedBox.expand());
                  }),
                )),
              ],
            )),
          ));
        })),
      ])),
    ));
  }
}

class _AstraNormalizedInkPainter extends CustomPainter {
  const _AstraNormalizedInkPainter(this.strokes,this.source);
  final List<ElemInkStroke> strokes;
  final Size source;
  @override void paint(Canvas canvas,Size size){
    if(size.isEmpty)return;
    canvas.save();
    canvas.scale(size.width/source.width,size.height/source.height);
    ElemInkPainter(strokes:strokes,paper:false).paint(canvas,source);
    canvas.restore();
  }
  @override bool shouldRepaint(covariant _AstraNormalizedInkPainter oldDelegate)=>true;
}
enum _H2Phase { start, novice, independent, step, mini, variant }
class _H2TextReview extends StatefulWidget {
  const _H2TextReview({required this.review});
  final H1AstraReview review;
  @override State<_H2TextReview> createState()=>_H2TextReviewState();
}
class _H2TextReviewState extends State<_H2TextReview>{
  _H2Phase phase=_H2Phase.start;
  int cursor=0;
  final done=<int>{};
  String? picked;
  bool miniRevealed=false, variantRevealed=false;
  final attempt=TextEditingController(), miniInput=TextEditingController(), variantInput=TextEditingController();
  final boardScroll=ScrollController();
  void latestBoard(){WidgetsBinding.instance.addPostFrameCallback((_) {if(mounted && boardScroll.hasClients)boardScroll.jumpTo(boardScroll.position.maxScrollExtent);});}
  @override void dispose(){attempt.dispose();miniInput.dispose();variantInput.dispose();boardScroll.dispose();super.dispose();}
  H1AstraReview get r=>widget.review;
  AstraJson get s=>r.steps[cursor];
  AstraJson get novice=>r.raw['novicePrerequisiteCandidate'] as AstraJson;
  AstraJson get mini=>r.prerequisite['mini'] as AstraJson;
  Widget txt(String value,{double size=15,FontWeight weight=FontWeight.w600})=>elemMathText(value,style:TextStyle(color:EyChrome.ink,fontSize:size,height:1.4,fontWeight:weight));
  Widget btn(String key,String label,VoidCallback? f)=>OutlinedButton(key:ValueKey('h2-$key'),onPressed:f,child:txt(label));
  Widget field(String key,TextEditingController c,String hint)=>TextField(key:ValueKey('h2-$key'),controller:c,decoration:InputDecoration(hintText:hint),onChanged:(_)=>setState((){}));
  void start(_H2Phase next)=>setState((){
    phase=next;cursor=0;done.clear();picked=null;miniRevealed=false;variantRevealed=false;attempt.clear();miniInput.clear();variantInput.clear();
  });
  void previous()=>setState((){
    if(cursor==0){phase=_H2Phase.independent;done.clear();}
    else {cursor--;done.removeWhere((i)=>i>=cursor);}
    picked=null;miniRevealed=false;variantRevealed=false;miniInput.clear();variantInput.clear();
  });
  void next()=>setState((){
    if(!done.contains(cursor))return;
    if(cursor==5){phase=_H2Phase.variant;variantRevealed=false;variantInput.clear();}
    else {cursor++;picked=null;}
  });
  Widget graph({required bool variant,required bool revealed}){
    if(r.isH2Static4){
      final fig=h2Static4Figure(r.code,variant:variant,revealed:revealed);
      if(fig==null)return const SizedBox.shrink();
      final state=variant?(revealed?'variant-post':'variant-pre'):(revealed?'rep-post':'rep-pre');
      return Column(key:ValueKey('h2-graph-$state'),crossAxisAlignment:CrossAxisAlignment.stretch,children:[
       SizedBox(height:200,child:H2StaticGeometryView(fig)),
       btn('graph-zoom','그림 크게 보기',()=>showDialog<void>(context:context,builder:(context)=>Dialog(
        insetPadding:const EdgeInsets.all(12),child:Padding(padding:const EdgeInsets.all(8),child:Column(mainAxisSize:MainAxisSize.min,children:[
         SizedBox(height:math.min(390.0,MediaQuery.sizeOf(context).height*0.65),width:MediaQuery.sizeOf(context).width*0.9,child:H2StaticGeometryView(fig)),
         TextButton(key:const ValueKey('h2-graph-close'),onPressed:()=>Navigator.pop(context),child:const Text('닫기')),
        ]))))),
      ]);
    }
    final fig=r.isH2Graph4c?h2Graph4cFigure(r.code,variant:variant,revealed:revealed):r.isH2Graph4b?h2Graph4bFigure(r.code,variant:variant,revealed:revealed):h2Graph4Figure(r.code,variant:variant,revealed:revealed);
    final state=variant?(revealed?'variant-post':'variant-pre'):(revealed?'rep-post':'rep-pre');
    return Column(key:ValueKey('h2-graph-$state'),crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      SizedBox(height:200,child:ElemFigureView(fig,hideComputedLabels:!revealed)),
      btn('graph-zoom','그래프 크게 보기',()=>showDialog<void>(context:context,builder:(context)=>Dialog(
        insetPadding:const EdgeInsets.all(12),child:Padding(padding:const EdgeInsets.all(8),child:Column(mainAxisSize:MainAxisSize.min,children:[
          SizedBox(height:math.min(390.0,MediaQuery.sizeOf(context).height*0.65),width:MediaQuery.sizeOf(context).width*0.9,child:ElemFigureView(fig,hideComputedLabels:!revealed)),
          TextButton(key:const ValueKey('h2-graph-close'),onPressed:()=>Navigator.pop(context),child:const Text('닫기')),
        ]))))),
    ]);
  }
  List<Widget> left(){
    if(phase==_H2Phase.novice)return [txt('선행 개념',weight:FontWeight.w900),txt(novice['title'] as String),txt('원래 문제는 준비가 되면 다시 보여 줄게.')];
    if(phase==_H2Phase.mini)return [txt('독립적인 작은 예',weight:FontWeight.w900),txt('대표 문제와 판서는 잠시 감췄어.')];
    if(phase==_H2Phase.variant)return [txt('독립 변형',weight:FontWeight.w900),txt(r.variant['problem'] as String),if(r.isH2Graph4 || r.isH2Graph4b || r.isH2Graph4c || r.isH2Static4)graph(variant:true,revealed:variantRevealed)];
    if(phase==_H2Phase.start)return [txt('개념 준비',weight:FontWeight.w900),txt('원래 문제는 학습 경로를 고른 뒤에 열려.')];
    return [txt('대표 문제',weight:FontWeight.w900),txt(r.problem),
      if((r.isH2Graph4 || r.isH2Graph4b || r.isH2Graph4c || r.isH2Static4) && !(phase==_H2Phase.step && cursor==5 && done.length==6))graph(variant:false,revealed:false),
      if(phase==_H2Phase.step)...[
       for(var i=0;i<=cursor;i++)if(done.contains(i))...[
        const Divider(),for(final (j,b) in (r.steps[i]['boardAfter'] as List).cast<String>().indexed)KeyedSubtree(key:ValueKey('h2-board-$i-$j'),child:txt(b,weight:FontWeight.w800))
       ],
       if((r.isH2Graph4 || r.isH2Graph4b || r.isH2Graph4c || r.isH2Static4) && cursor==5 && done.length==6)graph(variant:false,revealed:true)
      ]
    ];
  }
  List<Widget> right(){
    switch(phase){
      case _H2Phase.start:return [
        txt('이 문제에 필요한 내용을 배웠니?',weight:FontWeight.w900),
        btn('learned','배웠어 · 먼저 풀어 보기',()=>start(_H2Phase.independent)),
        btn('novice','아직 안 배웠어 · 선행 개념',()=>start(_H2Phase.novice)),
        btn('exit','목록으로 돌아가기',()=>Navigator.pop(context,false)),
      ];
      case _H2Phase.novice:return [
        txt(novice['title'] as String,weight:FontWeight.w900),
        txt(novice['prompt'] as String),
        KeyedSubtree(key:const ValueKey('h2-novice-answer'),child:txt(novice['immediateAnswer'] as String,weight:FontWeight.w800)),
        txt('이 기초 예가 익숙하지 않다면 다시 읽어도 괜찮아. 원래 문제를 강제로 풀 필요는 없어.'),
        btn('novice-review','개념 다시 보기',()=>start(_H2Phase.novice)),
        btn('novice-together','함께 풀기',()=>start(_H2Phase.independent)),
        btn('novice-return','원래 문제로 돌아가기',()=>start(_H2Phase.independent)),
        btn('novice-exit','나가기',()=>Navigator.pop(context,false)),
      ];
      case _H2Phase.independent:return [
        txt('먼저 네 방식으로 생각해 봐.',weight:FontWeight.w900),
        field('rep-attempt',attempt,'자유롭게 풀이 또는 답을 기록해 봐'),
        btn('rep-attempt-done','작성했어 · 호롱이와 비교',attempt.text.trim().isEmpty?null:()=>start(_H2Phase.step)),
        btn('rep-help','함께 풀이 보기',()=>start(_H2Phase.step)),
        btn('rep-return','개념 선택으로 돌아가기',()=>start(_H2Phase.start)),
      ];
      case _H2Phase.step:
        final ids=(s['choiceIds'] as List?)?.cast<String>()??const <String>[];
        final order=(s['displayOrder'] as List?)?.cast<String>()??const <String>[];
        final choices=(s['choices'] as List).cast<String>();
        final completed=done.contains(cursor);
        return [
          txt('Step ${cursor+1} · ${s['label']}',weight:FontWeight.w900),txt(s['explain'] as String),
          if(s['question'] is String)...[
            txt(s['question'] as String,weight:FontWeight.w900),
            for(final id in order)btn('choice-$id',choices[ids.indexOf(id)],completed?null:()=>setState((){
              picked=id;if(id==s['answerId']){done.add(cursor);latestBoard();}
            })),
            if(picked!=null)KeyedSubtree(key:const ValueKey('h2-feedback'),child:txt((s['feedbackById'] as AstraJson)[picked] as String)),
          ]else if(!completed)btn('reading','읽고 왼쪽에 정리',()=>setState((){done.add(cursor);latestBoard();})),
          if(done.contains(0))btn('mini-open','작은 예로 복습하기',()=>setState(()=>phase=_H2Phase.mini)),
          btn('prev','이전 단계',previous),
          btn('next',cursor==5?'독립 변형으로':'다음 단계',completed?next:null),
        ];
      case _H2Phase.mini:return [
        txt(mini['prompt'] as String,weight:FontWeight.w900),
        if(!miniRevealed)...[
          field('mini-attempt',miniInput,'직접 생각한 답'),
          btn('mini-check','내 답과 비교',miniInput.text.trim().isEmpty?null:()=>setState(()=>miniRevealed=true)),
          btn('mini-reveal','해설을 요청해요',()=>setState(()=>miniRevealed=true)),
        ]else...[
          KeyedSubtree(key:const ValueKey('h2-mini-answer'),child:txt(mini['answer'] as String,weight:FontWeight.w900)),
          for(final line in (mini['solution'] as List).cast<String>())txt(line),
        ],
        btn('mini-resume','원래 단계로 돌아가기',()=>setState(()=>phase=_H2Phase.step)),
      ];
      case _H2Phase.variant:return [
        txt('대표 풀이를 숨겼어. 다른 문제를 직접 풀어 봐.',weight:FontWeight.w900),
        if(!variantRevealed)...[
          field('variant-attempt',variantInput,'정답 또는 풀이'),
          btn('variant-check','내 답과 비교',variantInput.text.trim().isEmpty?null:()=>setState(()=>variantRevealed=true)),
          btn('variant-reveal','해설을 요청해요',()=>setState(()=>variantRevealed=true)),
        ]else...[
          KeyedSubtree(key:const ValueKey('h2-variant-answer'),child:txt(r.variant['answer'] as String,weight:FontWeight.w900)),
          for(final line in (r.variant['solution'] as List).cast<String>())txt(line),
          txt(r.variant['compareAfter'] as String),
        ],
        btn('variant-back','이전 단계',()=>setState((){phase=_H2Phase.step;cursor=5;done.remove(5);picked=null;variantRevealed=false;variantInput.clear();})),
        btn('finish','문제풀이 시작',variantRevealed?()=>Navigator.pop(context,true):null),
      ];
    }
  }
  @override Widget build(BuildContext context)=>Theme(data:EyChrome.theme(Theme.of(context)),child:Scaffold(
    backgroundColor:EyChrome.paper,
    body:SafeArea(child:Padding(padding:const EdgeInsets.all(8),child:Column(children:[
      Row(children:[IconButton(key:const ValueKey('h2-back'),tooltip:'목록으로',onPressed:()=>Navigator.pop(context,false),icon:const Icon(Icons.arrow_back)),
        Expanded(child:txt(r.displayTitle,weight:FontWeight.w900))]),
      Expanded(child:Row(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        Expanded(flex:44,child:EyPaperCard(padding:const EdgeInsets.all(8),child:SingleChildScrollView(key:const ValueKey('h2-left'),controller:boardScroll,child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:left())))),
        const SizedBox(width:6),
        Expanded(flex:56,child:EyPaperCard(padding:const EdgeInsets.all(8),child:ListView(key:const ValueKey('h2-right'),children:[
          Row(children:[const ElemHollongAvatar(size:30),const SizedBox(width:4),Expanded(child:txt('호롱이와 함께',weight:FontWeight.w900))]),
          ...right(),
        ]))),
      ])),
    ]))),
  ));
}
