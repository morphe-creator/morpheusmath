import 'dart:convert';
import 'dart:math' as math;
import '../domain/elem_figure.dart';
import 'h2_graph4b_native_data.g.dart';

final _specs={for(final r in (jsonDecode(h2Graph4bGeometryRaw) as List).cast<Map<String,dynamic>>())r['code'] as String:r};
double _n(dynamic v)=>(v as num).toDouble();
double _fn(String f,double x)=>switch(f){
 'tanR'=>1.5*math.tan(x/2-math.pi/7)-2,
 'tanV'=>-2*math.tan(3*x+math.pi/8)+1,
 'n4rA'=>x+8,'n4rB'=>3*x,'n4rC'=>x*x-4*x,
 'n4vA'=>x+2,'n4vB'=>2*x,'n4vC'=>x*x-3*x,
 'n5r'=>x*x-6*x+11,'n5v'=>x*x-4*x+6,
 't4r'=>(x+2)*(x-1)*(x-4),'t4v'=>(x+1)*(x-1)*(x-3),
 'zero'=>0,
 _=>throw StateError('Unapproved Graph4B function'),
};
ElemPlaneFigure h2Graph4bFigure(String code,{required bool variant,required bool revealed}){
 final row=_specs[code]!;
 final spec=row[variant?(revealed?'variantPost':'variantPre'):(revealed?'post':'pre')] as Map<String,dynamic>;
 if(!revealed){
  if(spec.keys.any((k)=>!{'kind','range','grid','labelFontFamily','curves','points','verticals','labels','caption'}.contains(k))||
    spec['labelFontFamily']!='ElemKoK'||(spec['curves'] as List).isNotEmpty||(spec['points'] as List).isNotEmpty||spec['grid']!=false)throw StateError('Unsafe Graph4B prefigure');
  final allowed=code=='N4'?(variant?[2.0,5.0]:[4.0,7.0]):const <double>[];
  final verticals=[for(final x in spec['verticals'] as List)_n(x)];
  if(verticals.length!=allowed.length||!verticals.asMap().entries.every((e)=>e.value==allowed[e.key]))throw StateError('Unexpected graph pre vertical');
  final labels=[for(final l in spec['labels'] as List)(l[0] as String,_n(l[1]),_n(l[2]))];
  final expected=code=='N4'?(variant?['x=2','x=5']:['x=4','x=7']):code=='N5'?(variant?['3','6']:['−1','6']):const <String>[];
  if(labels.length!=expected.length||!labels.asMap().entries.every((e)=>e.value.$1==expected[e.key]))throw StateError('Unexpected graph pre labels');
  return ElemPlaneFigure(labelFontFamily:'ElemKoK',range:spec['range'] as int,grid:false,verticals:verticals,labels:labels,caption:spec['caption'] as String);
 }
 final v=spec['view'] as List;
 final segs=<ElemPlaneSeg>[],tris=<ElemPlaneTri>[];
 final plans=(spec['samplePlan'] as List).cast<Map<String,dynamic>>();
 final extra=(spec['extraSegs'] as List).cast<Map<String,dynamic>>();
 final shades=(spec['shadePlans'] as List).cast<Map<String,dynamic>>();
 if(extra.isNotEmpty&&code!='L7'||shades.isNotEmpty&&code!='T4')throw StateError('Unexpected Graph4B geometry');
 for(final p in plans){
  final n=p['n'] as int,lo=_n(p['lo']),hi=_n(p['hi']);
  if(n<=0||hi<=lo||extra.any((s)=>_n(s['x1'])>=lo&&_n(s['x1'])<=hi))throw StateError('Invalid graph branch');
  for(var i=0;i<n;i++){final a=lo+(hi-lo)*i/n,b=lo+(hi-lo)*(i+1)/n,ya=_fn(p['fn'] as String,a),yb=_fn(p['fn'] as String,b);
   if(!ya.isFinite||!yb.isFinite)throw StateError('Nonfinite Graph4B segment');
   segs.add(ElemPlaneSeg(a,ya,b,yb,color:p['color'] as int));}
 }
 for(final x in extra){
  if(x['style']!='dash'||x['x1']!=x['x2']||x['label']!='')throw StateError('Invalid asymptote');
  segs.add(ElemPlaneSeg(_n(x['x1']),_n(x['y1']),_n(x['x2']),_n(x['y2']),style:ElemSegStyle.dash,color:x['color'] as int));
 }
 for(final shade in shades){
  final n=shade['n'] as int,lo=_n(shade['lo']),hi=_n(shade['hi']);
  for(var i=0;i<n;i++){final a=lo+(hi-lo)*i/n,b=lo+(hi-lo)*(i+1)/n;
   final ua=_fn(shade['upper'] as String,a),ub=_fn(shade['upper'] as String,b),la=_fn(shade['lower'] as String,a),lb=_fn(shade['lower'] as String,b);
   if(ua<la-1e-9||ub<lb-1e-9)throw StateError('Wrong Graph4B area ordering');
   tris.add(ElemPlaneTri(a,la,a,ua,b,ub,color:shade['color'] as int));tris.add(ElemPlaneTri(a,la,b,ub,b,lb,color:shade['color'] as int));}
 }
 if(segs.length!=spec['segmentCount']||tris.length!=spec['triangleCount'])throw StateError('Graph4B count mismatch');
 return ElemPlaneFigure(labelFontFamily:'ElemKoK',functionPlotAxisScale:spec['functionPlotAxisScale']==true,view:(_n(v[0]),_n(v[1]),_n(v[2]),_n(v[3])),segs:segs,tris:tris,
  dots:[for(final d in spec['dots'] as List)ElemPlaneDot(d['name'] as String,_n(d['x']),_n(d['y']),color:d['color'] as int,hollow:d['hollow'] as bool)],
  caption:spec['caption'] as String);
}