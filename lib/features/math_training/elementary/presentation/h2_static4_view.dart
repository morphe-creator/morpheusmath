import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../data/h2_static4_geometry.dart';
import 'elem_math_text.dart';

const _ink=Color(0xFF2A241C);
const _colors=[Color(0xFF3F7CC4),Color(0xFFE28A1A),Color(0xFF3E8A5A),Color(0xFFD84343)];
class H2StaticGeometryView extends StatelessWidget {
 const H2StaticGeometryView(this.figure,{super.key});
 final H2StaticFigure figure;
 @override Widget build(BuildContext context)=>LayoutBuilder(builder:(context,c){
  final small=c.maxWidth<220;
  return Semantics(label:figure.caption,child:Column(children:[
   Expanded(child:CustomPaint(key:const ValueKey('h2-static4-painter'),painter:H2StaticGeometryPainter(figure),size:Size.infinite)),
   const SizedBox(height:3),
   ConstrainedBox(constraints:BoxConstraints(maxHeight:c.maxHeight*.34,maxWidth:c.maxWidth),child:FittedBox(fit:BoxFit.scaleDown,child:ConstrainedBox(constraints:BoxConstraints(maxWidth:c.maxWidth),child:elemMathText(figure.caption,textAlign:TextAlign.center,style:TextStyle(color:_ink,fontSize:small?14:18,fontWeight:FontWeight.w700))))),
  ]));
 });
}
class H2StaticGeometryPainter extends CustomPainter {
 H2StaticGeometryPainter(this.f);final H2StaticFigure f;
 // One scale for both axes: geometric circles remain circles; no aspect distortion.
 static double equalScale(H2View v,Size s,double margin)=>math.min(math.max(1,s.width-2*margin)/(v.$2-v.$1),math.max(1,s.height-2*margin)/(v.$4-v.$3));
 static H2Point rayEnd(H2Point a,H2Point b,H2View v){
  final dx=b.$1-a.$1,dy=b.$2-a.$2;assert(dx!=0||dy!=0);
  final tx=dx>0?(v.$2-a.$1)/dx:dx<0?(v.$1-a.$1)/dx:double.infinity;
  final ty=dy>0?(v.$4-a.$2)/dy:dy<0?(v.$3-a.$2)/dy:double.infinity;
  final t=math.min(tx,ty);return (a.$1+t*dx,a.$2+t*dy);
 }
 @override void paint(Canvas canvas,Size size){
  if(size.isEmpty)return;
  final v=f.view,margin=(size.shortestSide*.11).clamp(11.0,20.0).toDouble(),u=equalScale(v,size,margin);
  final ox=(size.width-u*(v.$2-v.$1))/2,oy=(size.height-u*(v.$4-v.$3))/2;
  Offset p(H2Point a)=>Offset(ox+(a.$1-v.$1)*u,oy+(v.$4-a.$2)*u);
  Color col(int n)=>_colors[n%_colors.length];
  final fs=(size.shortestSide/12).clamp(9.0,14.0).toDouble();
  void label(String text,Offset at,{Color color=_ink,double dx=0,double dy=0}){
   if(text.isEmpty)return;
   final tp=TextPainter(text:TextSpan(text:text,style:TextStyle(fontFamily:'ElemKoK',fontSize:fs,fontWeight:FontWeight.w700,color:color)),textDirection:TextDirection.ltr,maxLines:1)..layout();
   final x=(at.dx+dx-tp.width/2).clamp(1.0,math.max(1,size.width-tp.width-1)).toDouble();
   final y=(at.dy+dy-tp.height/2).clamp(1.0,math.max(1,size.height-tp.height-1)).toDouble();
   tp.paint(canvas,Offset(x,y));
  }
  void arrow(Offset a,Offset b,Paint paint){
   canvas.drawLine(a,b,paint);final d=b-a;if(d.distance<1)return;final n=d/d.distance,side=Offset(-n.dy,n.dx),h=math.min(7.0,d.distance*.20);
   canvas.drawPath(Path()..moveTo(b.dx,b.dy)..lineTo((b-n*h+side*h*.45).dx,(b-n*h+side*h*.45).dy)..lineTo((b-n*h-side*h*.45).dx,(b-n*h-side*h*.45).dy)..close(),Paint()..color=paint.color);
  }
  void dashed(Offset a,Offset b,Paint paint,{double dash=5,double gap=3}){
   final d=b-a;if(d.distance<.001)return;final n=d/d.distance;
   for(double t=0;t<d.distance;t+=dash+gap){canvas.drawLine(a+n*t,a+n*math.min(t+dash,d.distance),paint);}
  }
  // Sector fills are closed to the actual arc center, before any outline is drawn.
  for(final a in f.arcs){if(!a.fill)continue;final r=Rect.fromCircle(center:p(a.center),radius:a.radius*u);canvas.drawArc(r,-a.start,-a.sweep,true,Paint()..color=col(a.color).withValues(alpha:.20)..style=PaintingStyle.fill);}
  if(f.axes){final axis=Paint()..color=_ink..strokeWidth=1.5;arrow(p((v.$1,0.0)),p((v.$2,0.0)),axis);arrow(p((0.0,v.$3)),p((0.0,v.$4)),axis);label('x',p((v.$2,0.0)),dx:9,dy:9);label('y',p((0.0,v.$4)),dx:9,dy:-6);}
  for(final s in f.lines){final paint=Paint()..color=col(s.color)..strokeWidth=s.style=='guide'?1.2:2.1..strokeCap=StrokeCap.round;
   final a=p(s.a),b=p(s.style=='ray'?rayEnd(s.a,s.b,v):s.b);
   if(s.style=='ray'){arrow(a,b,paint);}else if(s.style=='dash'||s.style=='guide'){dashed(a,b,paint,dash:s.style=='guide'?3:5,gap:3);}else{canvas.drawLine(a,b,paint);}
  }
  for(final a in f.arcs){final r=Rect.fromCircle(center:p(a.center),radius:a.radius*u);canvas.drawArc(r,-a.start,-a.sweep,false,Paint()..color=col(a.color)..strokeWidth=2..style=PaintingStyle.stroke..strokeCap=StrokeCap.round);}
  if(f.rightAt!=null){final h=p(f.rightAt!),d=math.min(8.0,u*.36),paint=Paint()..color=col(2)..strokeWidth=1.3..style=PaintingStyle.stroke;canvas.drawPath(Path()..moveTo(h.dx,h.dy-d)..lineTo(h.dx+d,h.dy-d)..lineTo(h.dx+d,h.dy),paint);}
  for(final m in f.marks){if(m.dot)canvas.drawCircle(p(m.p),3,Paint()..color=col(m.color));}
  for(final m in f.marks){label(m.label,p(m.p),color:m.color==0?_ink:col(m.color),dx:m.dx,dy:m.dy);}
 }
 @override bool shouldRepaint(covariant H2StaticGeometryPainter oldDelegate)=>oldDelegate.f!=f;
}