import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Scene-only replacements for emoji whose device glyph is a detached head
/// or a one-sided rainbow. Choice/mini-game icons are deliberately unchanged.
class ElemSciSceneStickerPainter extends CustomPainter {
  const ElemSciSceneStickerPainter(this.glyph);
  final String glyph;
  static const people = {'🧒','👦','👧','👶','🧑','🧔','🧑‍🌾','😌','😮','🤒','🤔','🤫'};
  static bool handles(String glyph) => people.contains(glyph) || glyph == '🌈' || glyph == '@safe-observation';
  static double aspect(String glyph) => glyph == '🌈' ? 1.75 : glyph == '@safe-observation' ? 1.5 : 0.67;
  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    if (glyph == '🌈') {
      rainbow(canvas,size);
    } else if (glyph == '@safe-observation') {
      _safety(canvas,size);
    } else {
      person(canvas,size,glyph);
    }
  }
  static Paint _p(Color color) => Paint()..color=color;
  static Paint _line(Color color,double width) => Paint()..color=color..style=PaintingStyle.stroke..strokeWidth=width..strokeCap=StrokeCap.round..strokeJoin=StrokeJoin.round;
  static void rainbow(Canvas c,Size s) {
    c.save();
    c.scale(s.width/175,s.height/100);
    const colors=[Color(0xFFEA5A5A),Color(0xFFF49B49),Color(0xFFF2CB52),Color(0xFF65B870),Color(0xFF5A9CE8),Color(0xFF6275C5),Color(0xFFA17BCF)];
    for(var i=0;i<colors.length;i++){
      final r=76.0-i*9;
      c.drawArc(Rect.fromCircle(center:const Offset(87.5,87),radius:r),math.pi,math.pi,false,_line(colors[i],9));
    }
    c.restore();
  }
  static void person(Canvas c,Size s,String glyph) {
    c.save();
    c.scale(s.width/67,s.height/100);
    final baby=glyph=='👶';
    final adult=glyph=='🧑'||glyph=='🧔'||glyph=='🧑‍🌾';
    final girl=glyph=='👧';
    const skin=Color(0xFFFFD7B3), line=Color(0xFF815A47), hair=Color(0xFF52372B);
    final shirt=girl?const Color(0xFFF29AB1):adult?const Color(0xFF78A997):const Color(0xFF72B9E7);
    final pants=adult?const Color(0xFF526A79):const Color(0xFF526A9C);
    // Shadow and fully connected head/neck/torso/legs, feet inside the canvas.
    c.drawOval(const Rect.fromLTWH(13,94,41,5),_p(const Color(0x22705A43)));
    if(girl) c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(12,5,43,32),const Radius.circular(17)),_p(hair));
    if(baby) {
      c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(11,33,45,60),const Radius.circular(23)),_p(const Color(0xFFE4B8E6)));
      c.drawArc(const Rect.fromLTWH(17,42,34,34),.35,2.2,false,_line(const Color(0xFFAD80BF),2));
    } else {
      c.drawLine(const Offset(25,70),const Offset(23,91),_line(pants,11));
      c.drawLine(const Offset(42,70),const Offset(44,91),_line(pants,11));
      c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(14,88,16,9),const Radius.circular(4)),_p(const Color(0xFF454D60)));
      c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(37,88,16,9),const Radius.circular(4)),_p(const Color(0xFF454D60)));
      c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(19,35,29,39),const Radius.circular(10)),_p(shirt));
      c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(19,35,29,39),const Radius.circular(10)),_line(const Color(0x44634B3B),1.3));
      c.drawLine(const Offset(21,41),const Offset(12,52),_line(shirt,10));
      c.drawLine(const Offset(12,52),const Offset(10,65),_line(skin,7));
      c.drawCircle(const Offset(10,65),4.5,_p(skin));
      c.drawLine(const Offset(46,41),const Offset(54,52),_line(shirt,10));
      final gesture=glyph=='🤫'||glyph=='🤔'||glyph=='🤒';
      final hand=gesture?const Offset(39,30):const Offset(57,65);
      c.drawLine(const Offset(54,52),hand,_line(skin,7));
      c.drawCircle(hand,4.5,_p(skin));
    }
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(29,29,9,12),const Radius.circular(4)),_p(skin));
    c.drawCircle(const Offset(17,21),4,_p(skin));c.drawCircle(const Offset(50,21),4,_p(skin));
    c.drawOval(const Rect.fromLTWH(17,5,33,32),_p(skin));
    c.drawArc(const Rect.fromLTWH(17,5,33,31),math.pi,math.pi,true,_p(hair));
    if(baby)c.drawArc(const Rect.fromLTWH(29,3,10,10),math.pi,math.pi,false,_line(hair,2));
    else c.drawPath(Path()..moveTo(18,15)..quadraticBezierTo(28,9,41,14)..lineTo(45,18)..lineTo(48,13)..quadraticBezierTo(33,0,19,10)..close(),_p(hair));
    if(glyph=='😌'){
      for(final x in [26.0,41.0]){c.drawArc(Rect.fromCenter(center:Offset(x,22),width:6,height:4),0,math.pi,false,_line(line,1.5));}
    }else{
      for(final x in [26.0,41.0]){c.drawCircle(Offset(x,22),1.8,_p(line));}
    }
    c.drawCircle(const Offset(22,27),2.5,_p(const Color(0x55E68484)));
    c.drawCircle(const Offset(45,27),2.5,_p(const Color(0x55E68484)));
    if(glyph=='😮') c.drawOval(const Rect.fromLTWH(30,27,7,6),_p(line));
    else c.drawArc(const Rect.fromLTWH(29,25,9,6),0,math.pi,false,_line(line,1.4));
    if(glyph=='🧔') c.drawArc(const Rect.fromLTWH(21,19,25,18),0,math.pi,false,_line(hair,4));
    if(glyph=='🤒') c.drawLine(const Offset(34,29),const Offset(47,32),_line(const Color(0xFF5D9A89),2.5));
    if(glyph=='🧑‍🌾'){
      c.drawOval(const Rect.fromLTWH(8,5,51,8),_p(const Color(0xFFB88E50)));
      c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(19,0,29,10),const Radius.circular(5)),_p(const Color(0xFFE4BA68)));
    }
    c.restore();
  }
  static void _safety(Canvas c,Size s) {
    // Concept-only illustration: three independent safe-observation scenes.
    c.save();c.scale(s.width/300,s.height/200);
    const cream=Color(0xFFFFF9ED), teal=Color(0xFF3D8E7D);
    // The learning text is shown in the adjacent app pane; no font-dependent labels.
    for(var i=0;i<3;i++){
      final x=4.0+i*100;
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x,4,92,192),const Radius.circular(12)),_p(cream));
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x,4,92,192),const Radius.circular(12)),_line(const Color(0xFFBCCFC2),1.5));
      c.drawCircle(Offset(x+46,18),9,_p(teal));
      for(var j=0;j<=i;j++){ c.drawCircle(Offset(x+46+(j-i/2)*6,18),2,_p(Colors.white)); }
      c.save();c.translate(x+5,54);person(c,const Size(53,91),'🧒');c.restore();
      if(i==0){
        c.drawOval(Rect.fromLTWH(x+51,101,34,13),_p(const Color(0xFFCCD8C9)));
        for(final y in [93.0,101.0])for(final dx in [60.0,70.0])c.drawCircle(Offset(x+dx,y),5,_p(const Color(0xFF8A6EAB)));
        c.drawLine(Offset(x+57,82),Offset(x+80,106),_line(const Color(0xFFCE6861),4));
        c.drawLine(Offset(x+80,82),Offset(x+57,106),_line(const Color(0xFFCE6861),4));
      }else if(i==1){
        final center=Offset(x+71,53);
        c.drawCircle(center,11,_p(const Color(0xFFF4BB50)));
        for(var j=0;j<8;j++){final a=j*math.pi/4;c.drawLine(center+Offset(math.cos(a),math.sin(a))*15,center+Offset(math.cos(a),math.sin(a))*19,_line(const Color(0xFFF4BB50),2));}
        // Direction mark away from the sun; child looks down toward ground.
        c.drawPath(Path()..moveTo(x+32,91)..lineTo(x+16,103)..lineTo(x+25,104)..moveTo(x+16,103)..lineTo(x+18,94),_line(teal,2.5));
        c.drawLine(Offset(x+45,65),Offset(x+56,85),_line(const Color(0xFFCE6861),3.5));
        c.drawLine(Offset(x+56,65),Offset(x+45,85),_line(const Color(0xFFCE6861),3.5));
      }else{
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x+64,111,18,27),const Radius.circular(4)),_p(const Color(0xFFADD4C8)));
        c.drawRect(Rect.fromLTWH(x+68,104,10,8),_p(const Color(0xFF79AFA3)));
        for(final d in [0.0,8.0]){c.drawPath(Path()..moveTo(x+74,101-d)..quadraticBezierTo(x+61,85-d,x+43,89-d),_line(teal,2));}
        c.drawLine(Offset(x+43,81),Offset(x+48,77),_line(teal,2));
        c.drawLine(Offset(x+43,81),Offset(x+50,84),_line(teal,2));
        // Open hand between vessel and face.
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x+48,95,11,17),const Radius.circular(4)),_p(const Color(0xFFFFD7B3)));
      }
    }
    c.restore();
  }
  @override
  bool shouldRepaint(covariant ElemSciSceneStickerPainter oldDelegate) => oldDelegate.glyph != glyph;
}
