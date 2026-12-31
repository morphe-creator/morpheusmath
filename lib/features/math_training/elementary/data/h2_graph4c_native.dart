import 'dart:convert';
import 'dart:math' as math;
import '../domain/elem_figure.dart';
import 'h2_graph4c_native_data.g.dart';

final _specs={for(final r in (jsonDecode(h2Graph4cGeometryRaw) as List).cast<Map<String,dynamic>>())r['code'] as String:r};
double _n(dynamic v)=>(v as num).toDouble();
double _fn(String f,double x)=>switch(f){
 'l6r'=>2.5*math.cos(x/2-math.pi/5)+1.5,
 'l6v'=>-3*math.cos(2*x-math.pi/9)+1,
 'n42rA'=>x*x+2*x,'n42rB'=>2*x+1,'n42rC'=>x*x-3*x+7,
 'n42vA'=>x+1,'n42vB'=>x*x+x,'n42vC'=>5*x-4,
 'o5r'=>x*x*x-9*x*x+24*x-3,'o5v'=>x*x*x-6*x*x+9*x-1,
 'r1r'=>3*x*x-18*x+15,'r1v'=>2*x*x-8*x+6,'zero'=>0,
 _=>throw StateError('Unapproved Graph4C function'),
};
ElemPlaneFigure h2Graph4cFigure(String code,{required bool variant,required bool revealed}){
 final row=_specs[code]!;
 final spec=row[variant?(revealed?'variantPost':'variantPre'):(revealed?'post':'pre')] as Map<String,dynamic>;
 if(!revealed){
  if(spec.keys.any((k)=>!{'kind','range','grid','labelFontFamily','curves','points','verticals','labels','caption'}.contains(k))||
    spec['labelFontFamily']!='ElemKoK'||(spec['curves'] as List).isNotEmpty||(spec['points'] as List).isNotEmpty||spec['grid']!=false)throw StateError('Unsafe Graph4C prefigure');
  final allowed=code=='N4_2'?[1.0,2.0]:const <double>[];
  final verticals=[for(final x in spec['verticals'] as List)_n(x)];
  if(verticals.length!=allowed.length||!verticals.asMap().entries.every((e)=>e.value==allowed[e.key]))throw StateError('Unexpected graph pre vertical');
  final labels=[for(final l in spec['labels'] as List)(l[0] as String,_n(l[1]),_n(l[2]))];
  final expected=code=='N4_2'?['x=1','x=2']:code=='O5'?(variant?['5']:['7']):const <String>[];
  if(labels.length!=expected.length||!labels.asMap().entries.every((e)=>e.value.$1==expected[e.key]))throw StateError('Unexpected graph pre labels');
  return ElemPlaneFigure(labelFontFamily:'ElemKoK',range:spec['range'] as int,grid:false,verticals:verticals,labels:labels,caption:spec['caption'] as String);
 }
 final v=spec['view'] as List;
 final segs=<ElemPlaneSeg>[],tris=<ElemPlaneTri>[];
 final plans=(spec['samplePlan'] as List).cast<Map<String,dynamic>>();
 final extra=(spec['extraSegs'] as List).cast<Map<String,dynamic>>();
 final shades=(spec['shadePlans'] as List).cast<Map<String,dynamic>>();
 if(extra.isNotEmpty||shades.isNotEmpty&&code!='R1')throw StateError('Unexpected Graph4C geometry');
 for(final p in plans){
  final n=p['n'] as int,lo=_n(p['lo']),hi=_n(p['hi']);
  if(n<=0||hi<=lo||extra.any((s)=>_n(s['x1'])>=lo&&_n(s['x1'])<=hi))throw StateError('Invalid graph branch');
  for(var i=0;i<n;i++){final a=lo+(hi-lo)*i/n,b=lo+(hi-lo)*(i+1)/n,ya=_fn(p['fn'] as String,a),yb=_fn(p['fn'] as String,b);
   if(!ya.isFinite||!yb.isFinite)throw StateError('Nonfinite Graph4C segment');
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
   if(ua<la-1e-9||ub<lb-1e-9)throw StateError('Wrong Graph4C area ordering');
   tris.add(ElemPlaneTri(a,la,a,ua,b,ub,color:shade['color'] as int));tris.add(ElemPlaneTri(a,la,b,ub,b,lb,color:shade['color'] as int));}
 }
 if(segs.length!=spec['segmentCount']||tris.length!=spec['triangleCount'])throw StateError('Graph4C count mismatch');
 return ElemPlaneFigure(labelFontFamily:'ElemKoK',functionPlotAxisScale:spec['functionPlotAxisScale']==true,functionPlotAxisRatioCap:code=='O5'?18.0:6.0,functionPlotSparseGrid:code=='O5',view:(_n(v[0]),_n(v[1]),_n(v[2]),_n(v[3])),segs:segs,tris:tris,
  dots:[for(final d in spec['dots'] as List)ElemPlaneDot(d['name'] as String,_n(d['x']),_n(d['y']),color:d['color'] as int,hollow:d['hollow'] as bool)],
  caption:spec['caption'] as String);
}