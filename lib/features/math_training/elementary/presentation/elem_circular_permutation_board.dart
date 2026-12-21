import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show TickerCanceled;

enum CircularPermutationVisual {
  rotation, anchor, block, alternating, square, center,
}

/// Applies only to the original circular-permutation tree, not to its quiz.
CircularPermutationVisual? circularPermutationVisual(String treeId, String title) {
  if (treeId != '고3-경우-01') return null;
  if (title.contains('같은 배열')) return CircularPermutationVisual.rotation;
  if (title.contains('끊는 자리')) return CircularPermutationVisual.anchor;
  if (title.contains('이웃하면')) return CircularPermutationVisual.block;
  if (title.contains('교대로')) return CircularPermutationVisual.alternating;
  if (title.contains('모양의 탁자')) return CircularPermutationVisual.square;
  if (title.contains('원판과 각뿔')) return CircularPermutationVisual.center;
  return null;
}

/// Clockwise readings are equivalent only after a rotation, not a reversal.
bool sameCircularOrder(List<String> a, List<String> b) =>
    a.length == b.length &&
    (a.isEmpty || List.generate(a.length, (i) => i).any(
      (shift) => List.generate(a.length, (i) => a[i] == b[(i + shift) % b.length]).every((x) => x),
    ));

class CircularPermutationBoard extends StatelessWidget {
  const CircularPermutationBoard({super.key, required this.visual});
  final CircularPermutationVisual visual;

  @override
  Widget build(BuildContext context) {
    if (visual == CircularPermutationVisual.rotation) {
      return const _RotatingCircularBoard();
    }
    final (title, description) = switch (visual) {
      CircularPermutationVisual.rotation => ('돌려도 같은 자리 관계', '시계 방향으로 함께 한 칸 회전하면 A의 다음은 두 그림 모두 B예요.'),
      CircularPermutationVisual.anchor => ('A의 자리만 고정하기', 'A를 기준으로 맞춘 뒤에는 B, C, D의 순서를 바꿔 세어요. 그림은 서로 다른 두 예예요.'),
      CircularPermutationVisual.block => ('이웃하는 두 사람을 한 묶음으로', 'A와 B를 한 덩어리로 놓되 AB와 BA는 묶음 안에서 다른 두 순서예요.'),
      CircularPermutationVisual.alternating => ('먼저 놓고 사이를 채우기', '학생 세 명의 원순열을 먼저 만들고 그 사이 세 자리에 다른 학생을 한 명씩 둬요.'),
      CircularPermutationVisual.square => ('정사각형은 90°씩 맞아요', '각 변에 두 자리씩 있는 정사각형이에요. 90° 회전하면 변과 자리의 모양이 맞지만 45°에서는 맞지 않아요.'),
      CircularPermutationVisual.center => ('가운데와 둘레를 따로 세기', '가운데는 회전해도 그대로인 한 자리예요. 가운데 색을 먼저 정하고 둘레에서 원순열을 세어요.'),
    };
    return Semantics(
      image: true,
      label: '$title. $description',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Center(
          child: FittedBox(
            fit: BoxFit.contain,
            child: SizedBox(
              width: 400, height: 198,
              child: CustomPaint(painter: _CircularPainter(visual)),
            ),
          ),
        ),
      ),
    );
  }
}

class _RotatingCircularBoard extends StatefulWidget {
  const _RotatingCircularBoard();

  @override
  State<_RotatingCircularBoard> createState() => _RotatingCircularBoardState();
}

class _RotatingCircularBoardState extends State<_RotatingCircularBoard>
    with SingleTickerProviderStateMixin {
  late final _animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 350),
    value: 1,
  );
  int _from = 0;
  int _seat = 0;
  bool _rotating = false;
  bool _completedRound = false;

  Future<void> _rotate() async {
    if (_rotating) return;
    final instant = MediaQuery.disableAnimationsOf(context);
    setState(() {
      _from = _seat;
      _seat = (_seat + 1) % 4;
      _completedRound = _seat == 0;
      _rotating = !instant;
    });
    if (instant) return;
    try {
      await _animation.forward(from: 0).orCancel;
    } on TickerCanceled {
      return;
    }
    if (mounted) setState(() => _rotating = false);
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final position = _completedRound
        ? '네 번 회전해 처음 자리로 돌아왔어요'
        : _seat == 0 ? '처음 자리' : '${_seat}칸 회전';
    final counter = _rotating
        ? '회전 중'
        : _completedRound ? '4/4 · 처음 자리' : '$_seat/4';
    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.hasBoundedHeight
            ? constraints.maxHeight
            : 198.0;
        final controlHeight = math.min(48.0, available);
        final diagramHeight = math.min(150.0, available - controlHeight);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              image: true,
              liveRegion: true,
              label: _rotating
                  ? '시계 방향으로 회전 중'
                  : '$position. A부터 시계 방향으로 A, B, C, D. 같은 순서예요.',
              child: SizedBox(
                height: diagramHeight,
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: SizedBox(
                    width: 400,
                    height: 198,
                    child: AnimatedBuilder(
                      animation: _animation,
                      builder: (context, child) => CustomPaint(
                        painter: _CircularPainter(
                          CircularPermutationVisual.rotation,
                          rotationStatus: counter,
                          turn: _rotating
                              ? _from + Curves.easeInOut.transform(_animation.value)
                              : _seat.toDouble(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: controlHeight,
              child: TextButton(
                onPressed: _rotating ? null : _rotate,
                child: const Text('시계 방향으로 한 칸 회전'),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CircularPainter extends CustomPainter {
  const _CircularPainter(this.visual, {this.turn = 0, this.rotationStatus});
  final double turn;
  final String? rotationStatus;
  final CircularPermutationVisual visual;
  static const ink = Color(0xff18323c);
  static const blue = Color(0xff23617e);
  static const orange = Color(0xffad4e2e);
  static const teal = Color(0xff317563);
  static const shell = Color(0xffe9f4ef);
  static const chips = [Color(0xff23617e), Color(0xffad4e2e), Color(0xff5c478b), Color(0xff317563)];

  Paint fill(Color c) => Paint()..color = c;
  Paint stroke(Color c, [double width = 2]) => Paint()..color = c..strokeWidth = width..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;

  void text(Canvas canvas, Offset p, String s, {double size = 16, Color color = ink}) {
    final t = TextPainter(text: TextSpan(text: s, style: TextStyle(fontFamily: 'ElemKoK', color: color, fontSize: size, fontWeight: FontWeight.w800)), textAlign: TextAlign.center, textDirection: TextDirection.ltr)..layout();
    t.paint(canvas, p - Offset(t.width / 2,t.height / 2));
    t.dispose();
  }

  void chip(Canvas c, Offset p, String s,Color color,{double radius=14,bool anchor=false}) {
    if(anchor)c.drawCircle(p,radius+5,stroke(orange,2.5));
    c.drawCircle(p,radius,fill(color));
    text(c,p,s,size:s.length>1?14:17,color:Colors.white);
  }

  Offset at(Offset center,double radius,double idx,int n) {
    final a = -math.pi/2 + idx*2*math.pi/n;
    return center+Offset(math.cos(a)*radius,math.sin(a)*radius);
  }

  void table(Canvas c,Offset center,List<String> seats,{double radius=47,bool anchor=false,double turn=0}) {
    c.drawCircle(center,radius-8,fill(shell));
    c.drawCircle(center,radius-8,stroke(teal));
    for(var i=0;i<seats.length;i++){
      final label=seats[i];
      final color=label=='AB'?orange:label.isNotEmpty&&'ABCD'.contains(label)?chips['ABCD'.indexOf(label)]:teal;
      chip(c,at(center,radius,i+turn,seats.length),label,color,anchor:anchor&&label=='A');
    }
  }

  void arrow(Canvas c,Offset a,Offset b,Color color){
    c.drawLine(a,b,stroke(color,2.8));
    final v=b-a,d=v.distance;
    if(d<1)return;
    final n=v/d,side=Offset(-n.dy,n.dx),base=b-n*9;
    c.drawLine(base+side*4.5,b,stroke(color,2.8));
    c.drawLine(b,base-side*4.5,stroke(color,2.8));
  }

  @override
  void paint(Canvas c,Size size){
    final bg=RRect.fromRectAndRadius(const Rect.fromLTWH(1,1,398,196),const Radius.circular(15));
    c.drawRRect(bg,fill(const Color(0xfffbfcf6)));c.drawRRect(bg,stroke(const Color(0xffcbdcd4),1.25));
    const left=Offset(91,90),right=Offset(309,90),middle=Offset(123,92);
    switch(visual){
      case CircularPermutationVisual.rotation:
        table(c,left,const ['A','B','C','D']);
        table(c,right,const ['A','B','C','D'],turn:turn);
        if (rotationStatus case final status?) {
          text(c, const Offset(200, 58), status, size: 13, color: teal);
        }
        text(c,const Offset(200,75),'한 칸 회전');
        arrow(c,const Offset(163,96),const Offset(237,96),teal);
        text(c,const Offset(91,158),'A → B → C → D');
        text(c,const Offset(309,158),'A → B → C → D');
        text(c,const Offset(200,181),'A부터 시계 방향으로 읽으면 같아요',size:15);
      case CircularPermutationVisual.anchor:
        table(c,left,const ['A','B','C','D'],anchor:true);
        table(c,right,const ['A','C','B','D'],anchor:true);
        text(c,const Offset(200,36),'A 고정',color:orange);
        text(c,const Offset(200,95),'≠',size:26);
        text(c,const Offset(91,158),'B → C → D');
        text(c,const Offset(309,158),'C → B → D');
        text(c,const Offset(200,181),'남은 세 자리의 순서: 3!',size:15);
      case CircularPermutationVisual.block:
        table(c,middle,const ['AB','C','D','E','F'],radius:52);
        arrow(c,const Offset(193,92),const Offset(233,92),teal);
        chip(c,const Offset(270,64),'A',blue);chip(c,const Offset(302,64),'B',orange);
        chip(c,const Offset(270,114),'B',orange);chip(c,const Offset(302,114),'A',blue);
        text(c,const Offset(288,157),'묶음 안은 2가지');
        text(c,const Offset(123,165),'AB를 한 덩어리로');
      case CircularPermutationVisual.alternating:
        table(c,left,const ['A','·','B','·','C','·']);
        table(c,right,const ['A','1','B','2','C','3']);
        arrow(c,const Offset(162,92),const Offset(238,92),teal);
        text(c,const Offset(91,159),'먼저 A·B·C');
        text(c,const Offset(309,159),'사이 세 자리');
      case CircularPermutationVisual.square:
        final square=RRect.fromRectAndRadius(const Rect.fromLTWH(80,50,90,90),const Radius.circular(3));
        c.drawRRect(square,fill(shell));c.drawRRect(square,stroke(teal));
        const seats=[Offset(108,39),Offset(143,39),Offset(181,78),Offset(181,113),Offset(143,151),Offset(108,151),Offset(69,113),Offset(69,78)];
        for(var i=0;i<seats.length;i++)chip(c,seats[i],String.fromCharCode(65+i),i<2?blue:teal,radius:11.5);
        text(c,const Offset(125,94),'정사각형');
        text(c,const Offset(292,69),'0° · 90° · 180° · 270°',size:16);
        text(c,const Offset(292,102),'맞는 회전은 4가지');
        text(c,const Offset(292,136),'8! ÷ 4',size:21,color:orange);
      case CircularPermutationVisual.center:
        table(c,middle,const ['A','B','C','D','E'],radius:52);
        chip(c,middle,'중심',orange,radius:20);
        arrow(c,const Offset(190,92),const Offset(230,92),teal);
        text(c,const Offset(303,63),'가운데 먼저: 6가지');
        text(c,const Offset(303,109),'둘레 다섯 색: 4!');
        text(c,const Offset(303,153),'6 × 4! = 144',size:20,color:orange);
    }
  }

  @override
  bool shouldRepaint(covariant _CircularPainter oldDelegate)=>oldDelegate.visual!=visual || oldDelegate.turn!=turn || oldDelegate.rotationStatus!=rotationStatus;
}
