import 'dart:math' as math;

typedef H2Point=(double,double);
typedef H2View=(double,double,double,double);
class H2Line {
 const H2Line(this.a,this.b,{this.style='solid',this.label='',this.color=0});
 final H2Point a,b;final String style,label;final int color;
}
class H2Arc {
 const H2Arc(this.center,this.radius,this.start,this.sweep,{this.label='',this.fill=false,this.color=0});
 final H2Point center;final double radius,start,sweep;final String label;final bool fill;final int color;
}
class H2Mark {
 const H2Mark(this.p,this.label,{this.dx=0,this.dy=0,this.dot=true,this.color=0});
 final H2Point p;final String label;final double dx,dy;final bool dot;final int color;
}
class H2StaticFigure {
 const H2StaticFigure({required this.code,required this.phase,required this.view,required this.caption,this.lines=const [],this.arcs=const [],this.marks=const [],this.axes=false,this.rightAt});
 final String code,phase,caption;final H2View view;final List<H2Line> lines;final List<H2Arc> arcs;final List<H2Mark> marks;final bool axes;final H2Point? rightAt;
 bool get revealed=>phase.endsWith('post');
}
H2StaticFigure? h2Static4Figure(String code,{required bool variant,required bool revealed}){
 final phase=variant?(revealed?'variant-post':'variant-pre'):(revealed?'rep-post':'rep-pre');
 const o=(0.0,0.0);const pi=math.pi;
 switch(code){
 case 'L1':
  if(variant&&!revealed)return null;
  final r=variant?6.0:4.0,t=variant?pi/2:7*pi/8;
  final a=(r,0.0),b=(variant?0.0:r*math.cos(t),r*math.sin(t));
  return H2StaticFigure(code:code,phase:phase,view:variant?(-.7,6.8,-.6,6.8):(-4.8,4.8,-.7,4.8),
   caption:variant?'호 길이 3π · 중심각 π/2\n넓이 9π':revealed?'호 길이 7π/2 · 넓이 7π':'반지름 4 · 중심각 7π/8 rad',
   lines:[H2Line(o,a),H2Line(o,b)],arcs:[H2Arc(o,r,0,t,fill:revealed,color:1),H2Arc(o,.8,0,t,color:2)],
   marks:[H2Mark(o,'O',dy:15),H2Mark(a,'A',dx:13,dy:8),H2Mark(b,'B',dx:variant?-12:-13,dy:-10),
    H2Mark((r/2,0.0),variant?'반지름 6':'반지름 4',dy:16,dot:false),
    H2Mark((variant?1.6:.65,variant?1.5:1.15),variant?'π/2':'7π/8',dot:false,color:2),
    H2Mark((r*math.cos(t/2),r*math.sin(t/2)),'호 AB',dx:variant?13:0,dy:-14,dot:false,color:1)]);
 case 'L2':
  if(variant&&!revealed)return H2StaticFigure(code:code,phase:phase,view:(-5,5,-5,5),caption:'제2사분면 · 방향과 길이는 아직 표시하지 않아요.',axes:true);
  final p=variant?(-40.0,9.0):(-12.0,35.0),h=(p.$1,0.0);
  return H2StaticFigure(code:code,phase:phase,view:variant?(-47,9,-7,16):(-19,12,-6,43),axes:true,
   caption:!revealed?'동경 위의 주어진 점 P(−12,35)':variant?'반지름 41을 선택한 예\n가로 −40, 세로 9':'OP=37 · 가로 좌표는 음수\n세로 좌표는 양수',
   lines:[H2Line(o,p,style:'ray'),if(revealed)H2Line(p,h,style:'dash',color:2)],
   marks:[H2Mark(o,'O',dx:10,dy:12),H2Mark(p,variant?'P(−40,9)':'P(−12,35)',dx:variant?0:-37,dy:variant?-13:-2),
    H2Mark((p.$1*.46,p.$2*.46),'동경 OP',dx:variant?0:67,dy:variant?-12:0,dot:false),
    if(revealed)H2Mark(h,variant?'H(−40,0)':'H(−12,0)',dx:variant?0:-6,dy:15),
    if(revealed)H2Mark((p.$1,p.$2*.5),'수선',dx:variant?-15:-15,dy:0,dot:false,color:2)]);
 case 'L5':
  const circle=H2Arc(o,1,0,2*pi);
  if(!revealed)return H2StaticFigure(code:code,phase:phase,view:(-1.45,1.45,-1.45,1.45),caption:'0≤x<2π · 한 바퀴의 끝은 제외',arcs:[circle]);
  final s=math.sqrt(3)/2;
  return H2StaticFigure(code:code,phase:phase,view:(-1.48,1.48,-1.42,1.45),arcs:[circle],
   caption:variant?'0과 2π는 같은 방향\n구간에는 0만 포함':'높이 1/2에서 두 점\n높이 3은 불가능',
   lines:variant?[const H2Line(o,(1.0,0.0),style:'dash'),const H2Line(o,(-1.0,0.0),style:'dash'),const H2Line(o,(0.0,-1.0),style:'dash'),const H2Line((-1.0,0.0),(1.0,0.0),style:'guide',color:2),const H2Line((-1.0,-1.0),(1.0,-1.0),style:'guide',color:2)]:[H2Line(o,(s,.5),style:'dash'),H2Line(o,(-s,.5),style:'dash'),const H2Line((-1.0,.5),(1.0,.5),style:'guide',color:2)],
   marks:variant?[const H2Mark((1.0,0.0),'0',dx:12,dy:-12,color:3),const H2Mark((-1.0,0.0),'π',dx:-12,dy:-12,color:3),const H2Mark((0.0,-1.0),'3π/2',dy:15,color:3),const H2Mark((.45,0.0),'v=0',dy:-13,dot:false,color:2),const H2Mark((.9,-1.0),'v=−1',dx:5,dy:13,dot:false,color:2)]:[H2Mark((s,.5),'π/6',dx:9,dy:-14,color:3),H2Mark((-s,.5),'5π/6',dx:-10,dy:-14,color:3),const H2Mark((0.0,.5),'v=1/2',dy:-13,dot:false,color:2)]);
 case 'L8':
  final a=o,b=variant?(8.0,0.0):(12.0,0.0),c=variant?(-3.5,3.5*math.sqrt(3)):(10.0,10*math.sqrt(3)),h=(c.$1,0.0);
  final mid=((b.$1+c.$1)/2,(b.$2+c.$2)/2),side=(c.$1/2,c.$2/2);
  return H2StaticFigure(code:code,phase:phase,view:variant?(-5.1,9.1,-1.5,7.5):(-1.5,13.5,-2,19.0),
   caption:variant?(revealed?'a=13 · H는 AB 연장선 위\n수선 CH=7√3/2':'CA=7 · AB=8 · ∠A=120°'):(revealed?'a=4√19 · H는 선분 AB 위\n수선 CH=10√3':'CA=20 · AB=12 · ∠A=60°'),
   lines:[H2Line(a,b),H2Line(a,c),H2Line(b,c),if(revealed)H2Line(c,h,style:'dash',color:2),if(revealed&&variant)H2Line(h,a,style:'dash',color:2)],
   arcs:[H2Arc(a,1,0,variant?2*pi/3:pi/3,color:2)],rightAt:revealed?h:null,
   marks:[const H2Mark(o,'A',dx:-10,dy:14),H2Mark(b,'B',dx:11,dy:13),H2Mark(c,'C',dy:-15),
    H2Mark((b.$1/2,0.0),variant?'c=8':'c=12',dy:revealed?28:15,dot:false),H2Mark(side,variant?'b=7':'b=20',dx:variant?24:-24,dy:variant?-7:0,dot:false),
    H2Mark(mid,revealed?(variant?'a=13':'a=4√19'):'a',dx:variant?7:(revealed?43:19),dy:variant?-12:0,dot:false),
    H2Mark((variant ? .55 : 1.5,variant?1.35:.75),variant?'120°':'60°',dx:variant?7:9,dy:-3,dot:false,color:2),
    if(revealed)H2Mark(h,'H',dx:variant?-9:-8,dy:15)]);
 default:throw StateError('Unapproved static four code');
 }
}