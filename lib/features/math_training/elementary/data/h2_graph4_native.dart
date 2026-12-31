import 'dart:convert';
import 'dart:math' as math;
import '../domain/elem_figure.dart';
import 'h2_graph4_native_data.g.dart';

final _specs={for(final r in (jsonDecode(h2Graph4GeometryRaw) as List).cast<Map<String,dynamic>>())r['code'] as String:r};
double _n(dynamic v)=>(v as num).toDouble();
double _fn(String f,double x)=>switch(f){
 '3*sin(2*x+pi/5)-1'=>3*math.sin(2*x+math.pi/5)-1,
 '-2*sin(x/2)+3'=>-2*math.sin(x/2)+3,
 '2*sin(x)'=>2*math.sin(x),
 '2*cos(x)'=>2*math.cos(x),
 '3*x-7'=>3*x-7,
 'x*x-6*x+13'=>x*x-6*x+13,
 '4*x-5'=>4*x-5,
 '-x*x+6*x-5'=>-x*x+6*x-5,
 'x-5'=>x-5,
 'x+2'=>x+2,
 'x*x'=>x*x,
 _=>throw StateError('Unapproved graph function'),
};
ElemPlaneFigure h2Graph4Figure(String code,{required bool variant,required bool revealed}){
 final row=_specs[code]!;
 final spec=row[variant?(revealed?'variantPost':'variantPre'):(revealed?'post':'pre')] as Map<String,dynamic>;
 if(!revealed){
  // No post fields are constructed or retained by the preanswer widget.
  if(spec.keys.any((k)=>!{'kind','range','grid','curves','points','verticals','labels','caption'}.contains(k))||
     (spec['curves'] as List).isNotEmpty||(spec['points'] as List).isNotEmpty||spec['grid']!=false)throw StateError('Unsafe prefigure');
  return ElemPlaneFigure(labelFontFamily: 'ElemKoK',range:spec['range'] as int,grid:false,
   verticals:[for(final x in spec['verticals'] as List)_n(x)],
   labels:[for(final l in spec['labels'] as List)(l[0] as String,_n(l[1]),_n(l[2]))],
   caption:spec['caption'] as String);
 }
 final v=spec['view'] as List;
 final segs=<ElemPlaneSeg>[],tris=<ElemPlaneTri>[];
 for(final plan in (spec['samplePlan'] as List? ?? const [])){
  final n=plan['n'] as int,lo=_n(plan['lo']),hi=_n(plan['hi']);
  for(var i=0;i<n;i++){final a=lo+(hi-lo)*i/n,b=lo+(hi-lo)*(i+1)/n;
   segs.add(ElemPlaneSeg(a,_fn(plan['fn'] as String,a),b,_fn(plan['fn'] as String,b),color:plan['color'] as int));}
 }
 final shade=spec['shadePlan'];
 if(shade!=null){
  final n=shade['n'] as int,lo=_n(shade['lo']),hi=_n(shade['hi']);
  for(var i=0;i<n;i++){final a=lo+(hi-lo)*i/n,b=lo+(hi-lo)*(i+1)/n;
   final ua=_fn(shade['upper'] as String,a),ub=_fn(shade['upper'] as String,b),la=_fn(shade['lower'] as String,a),lb=_fn(shade['lower'] as String,b);
   if(ua<la-1e-9||ub<lb-1e-9)throw StateError('Wrong area ordering');
   tris.add(ElemPlaneTri(a,la,a,ua,b,ub,color:shade['color'] as int));
   tris.add(ElemPlaneTri(a,la,b,ub,b,lb,color:shade['color'] as int));
  }
 }
 if(segs.length!=(spec['segmentCount']??0)||tris.length!=(spec['triangleCount']??0))throw StateError('Graph count mismatch');
 return ElemPlaneFigure(labelFontFamily: 'ElemKoK',view:(_n(v[0]),_n(v[1]),_n(v[2]),_n(v[3])),
  segs:segs,tris:tris,
  parabolas:[for(final p in (spec['parabolas'] as List? ??const []))ElemParabola(_n(p['a']),_n(p['p']),_n(p['q']))],
  lines:[for(final l in (spec['lines'] as List? ??const []))(_n(l[0]),_n(l[1]))],
  dots:[for(final d in (spec['dots'] as List? ??const []))ElemPlaneDot(d['name'] as String,_n(d['x']),_n(d['y']),color:d['color'] as int,hollow:d['hollow'] as bool)],
  notes:[for(final n in (spec['notes'] as List? ??const []))(n[0] as String,_n(n[1]),_n(n[2]),n[3] as int)],
  caption:spec['caption'] as String);
}