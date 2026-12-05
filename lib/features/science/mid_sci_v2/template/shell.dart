// ════════════════════════════════════════════════════════════════════
//  공용 틀: 설정(글자 크기 · BGM/효과음 따로 켜기·볼륨 · 필기) + 상단바 + 스크롤 안내 ▼
// ════════════════════════════════════════════════════════════════════
import 'package:flutter/material.dart';
import '../common.dart';

/// 학습 화면 공용 설정 상태. 실제 앱에서는 앱의 오디오 서비스가 bgm*/sfx* 값을 구독한다.
class StudySettings extends ChangeNotifier {
  StudySettings({this.textScale = 1.0, this.bgmOn = true, this.bgmVolume = 0.4, this.sfxOn = true, this.sfxVolume = 0.8, this.penOn = false});
  static const minScale = 0.9, maxScale = 1.4;
  double textScale;
  bool bgmOn, sfxOn, penOn;
  double bgmVolume, sfxVolume;
  final List<List<Offset>> strokes = [];

  void setTextScale(double v) => _set(() => textScale = v.clamp(minScale, maxScale));
  void setBgm({bool? on, double? volume}) => _set(() {
        bgmOn = on ?? bgmOn;
        bgmVolume = (volume ?? bgmVolume).clamp(0, 1);
      });
  void setSfx({bool? on, double? volume}) => _set(() {
        sfxOn = on ?? sfxOn;
        sfxVolume = (volume ?? sfxVolume).clamp(0, 1);
      });
  void setPen(bool on) => _set(() => penOn = on);
  void addStroke(Offset p) => _set(() => strokes.add([p]));
  void extendStroke(Offset p) => _set(() => strokes.last.add(p));
  void clearNotes() => _set(strokes.clear);

  /// 실제 재생 볼륨 (끄면 0)
  double get effectiveBgm => bgmOn ? bgmVolume : 0;
  double get effectiveSfx => sfxOn ? sfxVolume : 0;

  void _set(void Function() f) {
    f();
    notifyListeners();
  }
}

class SettingsScope extends InheritedNotifier<StudySettings> {
  const SettingsScope({super.key, required StudySettings settings, required super.child}) : super(notifier: settings);
  static StudySettings of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<SettingsScope>()!.notifier!;
}

// ───────────────────────── 노드 공용 틀 ─────────────────────────
/// 앱 연결용 단원 흐름 훅. 없으면(미리보기·테스트) 각 화면은 화면 안에서만 움직인다.
class UnitFlow {
  const UnitFlow({required this.onBack, required this.onComplete, this.onOpen, this.onWorksheet, this.onPrereq});

  /// 상단 뒤로 버튼
  final VoidCallback onBack;

  /// 지금 노드를 끝까지 마쳤을 때 (개념학습 마지막 화면 · 개념대화 마지막 정답 · Step 정답 해설 · 심화 마지막)
  final VoidCallback onComplete;

  /// 단원 지도에서 노드 열기 (0 = 개념학습 … 마지막 = 인터랙션·심화)
  final ValueChanged<int>? onOpen;

  /// 단원 지도 띠의 「학습지」(Word · PDF 만들기). null 이면 버튼을 그리지 않는다.
  final VoidCallback? onWorksheet;

  /// 단원 지도 띠의 「연관 개념 확인」 칩(단원에 [MathStyleSpec.prereq] 가 있을 때만). null 이면 그리지 않는다.
  final VoidCallback? onPrereq;
}

class UnitFlowScope extends InheritedWidget {
  const UnitFlowScope({super.key, required this.flow, required super.child});
  final UnitFlow flow;
  static UnitFlow? maybeOf(BuildContext c) => c.dependOnInheritedWidgetOfExactType<UnitFlowScope>()?.flow;
  @override
  bool updateShouldNotify(UnitFlowScope old) => old.flow != flow;
}

class NodeShell extends StatelessWidget {
  const NodeShell({super.key, required this.accent, required this.badge, required this.title, required this.step, required this.total, required this.strip, required this.body, this.showSettings = false});
  final Color accent;
  final String badge, title;
  final int step, total;
  final Widget strip, body;
  final bool showSettings; // 미리보기/테스트용: 설정 시트를 펼친 상태로

  @override
  Widget build(BuildContext context) {
    final st = SettingsScope.of(context);
    return Accent(
      color: accent,
      child: Scaffold(
        backgroundColor: kBg,
        body: Stack(children: [
          Column(children: [
            Container(
              height: u(64),
              padding: EdgeInsets.symmetric(horizontal: u(14)),
              decoration: const BoxDecoration(color: kBg, border: Border(bottom: BorderSide(color: Color(0xFFEBDDD6), width: 1.5))),
              child: Row(children: [
                GestureDetector(
                  key: const ValueKey('backBtn'),
                  onTap: () {
                    final flow = UnitFlowScope.maybeOf(context);
                    if (flow != null) {
                      flow.onBack();
                    } else {
                      Navigator.of(context).maybePop();
                    }
                  },
                  child: _circleBtn(Icons.arrow_back_ios_new_rounded),
                ),
                SizedBox(width: u(12)),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: u(12), vertical: u(5)),
                  decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(u(20))),
                  child: MT(badge, size: 17, color: Colors.white, weight: FontWeight.w800, height: 1.2, maxLines: 1),
                ),
                SizedBox(width: u(10)),
                Expanded(child: MT(title, size: 21, weight: FontWeight.w800, height: 1.2, maxLines: 1)),
                if (!compact)
                  for (var i = 0; i < total && total <= 12; i++)
                    Container(
                      width: i < step ? u(20) : u(8),
                      height: u(8),
                      margin: EdgeInsets.symmetric(horizontal: u(2.5)),
                      decoration: BoxDecoration(color: i < step ? accent : const Color(0xFFE2DADA), borderRadius: BorderRadius.circular(8)),
                    ),
                SizedBox(width: u(10)),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: u(12), vertical: u(5)),
                  decoration: BoxDecoration(color: accent.withValues(alpha: .12), borderRadius: BorderRadius.circular(u(20))),
                  child: MT('$step / $total', size: 17, weight: FontWeight.w800, height: 1.1, maxLines: 1),
                ),
                SizedBox(width: u(8)),
                _iconBtn(Icons.edit_rounded, active: st.penOn, onTap: () => st.setPen(!st.penOn), key: const ValueKey('penBtn')),
                SizedBox(width: u(6)),
                _iconBtn(Icons.text_fields_rounded, onTap: () => _openSettings(context), key: const ValueKey('fontBtn')),
                SizedBox(width: u(6)),
                _iconBtn(st.bgmOn || st.sfxOn ? Icons.volume_up_rounded : Icons.volume_off_rounded, onTap: () => _openSettings(context)),
                SizedBox(width: u(6)),
                GestureDetector(key: const ValueKey('settingsBtn'), onTap: () => _openSettings(context), child: _circleBtn(Icons.settings_rounded, dark: true)),
              ]),
            ),
            Container(height: u(54), padding: EdgeInsets.symmetric(horizontal: u(14), vertical: u(7)), child: strip),
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(u(14), u(2), u(14), u(12)),
                child: NotesLayer(child: body),
              ),
            ),
          ]),
          if (showSettings) Positioned.fill(child: Container(color: const Color(0x66000000), alignment: Alignment.centerRight, child: const SettingsPanel())),
        ]),
      ),
    );
  }

  void _openSettings(BuildContext context) {
    final st = SettingsScope.of(context);
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '설정 닫기',
      pageBuilder: (c, a1, a2) => SettingsScope(settings: st, child: const Align(alignment: Alignment.centerRight, child: SettingsPanel())),
    );
  }

  Widget _circleBtn(IconData i, {bool dark = false}) => Container(
        width: u(44),
        height: u(44),
        decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white, border: Border.all(color: dark ? kInk : const Color(0xFFD9CFCF), width: 2)),
        child: Icon(i, size: u(22), color: kInk),
      );

  Widget _iconBtn(IconData i, {bool active = false, VoidCallback? onTap, Key? key}) => GestureDetector(
        key: key,
        onTap: onTap,
        child: Container(
          width: u(44),
          height: u(44),
          decoration: BoxDecoration(color: active ? accent : Colors.white, borderRadius: BorderRadius.circular(u(14)), border: Border.all(color: active ? accent : const Color(0xFFD9CFCF), width: 2)),
          child: Icon(i, size: u(24), color: active ? Colors.white : kInk),
        ),
      );
}

// ───────────────────────── 설정 시트 ─────────────────────────
class SettingsPanel extends StatelessWidget {
  const SettingsPanel({super.key});
  @override
  Widget build(BuildContext context) {
    final st = SettingsScope.of(context);
    final acc = accentOf(context);
    final h = MediaQuery.sizeOf(context).height;
    Widget row(IconData ic, String label, Widget trailing) => Padding(
          padding: EdgeInsets.symmetric(vertical: u(4)),
          child: Row(children: [
            Icon(ic, size: u(24), color: kInk),
            SizedBox(width: u(10)),
            Expanded(child: MT(label, size: 18, weight: FontWeight.w800, height: 1.2)),
            trailing,
          ]),
        );
    Widget vol(String key, double v, bool on, ValueChanged<double> f) => Row(children: [
          Icon(Icons.volume_mute_rounded, size: u(20), color: kGrey),
          Expanded(child: Slider(key: ValueKey(key), value: v, onChanged: on ? f : null, activeColor: acc)),
          SizedBox(width: u(52), child: MT('${(v * 100).round()}%', size: 16, color: on ? kInk : kGrey, weight: FontWeight.w800, align: TextAlign.end, maxLines: 1)),
        ]);
    return Material(
      color: Colors.transparent,
      child: Container(
        width: u(420).clamp(300, 460),
        height: h,
        decoration: BoxDecoration(color: kBg, borderRadius: BorderRadius.horizontal(left: Radius.circular(u(24))), boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 18)]),
        child: SafeArea(
          child: ScrollPane(
            padding: EdgeInsets.fromLTRB(u(20), u(16), u(20), u(16)),
            children: [
              Row(children: [
                Icon(Icons.settings_rounded, size: u(26), color: acc),
                SizedBox(width: u(8)),
                Expanded(child: MT('학습 설정', size: 22, weight: FontWeight.w800, height: 1.2)),
              ]),
              SizedBox(height: u(10)),
              CardBox(pad: 12, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                row(Icons.text_fields_rounded, '글자 크기', MT('${(st.textScale * 100).round()}%', size: 17, weight: FontWeight.w800, maxLines: 1)),
                Row(children: [
                  MT('가', size: 15, weight: FontWeight.w800),
                  Expanded(child: Slider(key: const ValueKey('textScaleSlider'), value: st.textScale, min: StudySettings.minScale, max: StudySettings.maxScale, divisions: 5, onChanged: st.setTextScale, activeColor: acc)),
                  MT('가', size: 26, weight: FontWeight.w800),
                ]),
              ])),
              SizedBox(height: u(10)),
              CardBox(pad: 12, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                row(Icons.music_note_rounded, '배경 음악 (BGM)', Switch(key: const ValueKey('bgmSwitch'), value: st.bgmOn, onChanged: (v) => st.setBgm(on: v), activeThumbColor: acc)),
                vol('bgmVolume', st.bgmVolume, st.bgmOn, (v) => st.setBgm(volume: v)),
                const Divider(height: 8),
                row(Icons.notifications_active_rounded, '효과음 (정답·버튼)', Switch(key: const ValueKey('sfxSwitch'), value: st.sfxOn, onChanged: (v) => st.setSfx(on: v), activeThumbColor: acc)),
                vol('sfxVolume', st.sfxVolume, st.sfxOn, (v) => st.setSfx(volume: v)),
              ])),
              SizedBox(height: u(10)),
              CardBox(pad: 12, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                row(Icons.edit_rounded, '필기 (화면 위에 쓰기)', Switch(key: const ValueKey('penSwitch'), value: st.penOn, onChanged: st.setPen, activeThumbColor: acc)),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(onPressed: st.clearNotes, icon: Icon(Icons.delete_sweep_rounded, size: u(22)), label: MT('필기 모두 지우기', size: 16, weight: FontWeight.w700, color: kGrey)),
                ),
              ])),
              SizedBox(height: u(10)),
              MT('▼ 표시가 보이면 아래로 밀어서 더 볼 수 있어요.', size: 15, color: kGrey, weight: FontWeight.w700),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── 필기 층 ─────────────────────────
class NotesLayer extends StatelessWidget {
  const NotesLayer({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final st = SettingsScope.of(context);
    return Stack(children: [
      Positioned.fill(child: child),
      Positioned.fill(
        child: IgnorePointer(
          ignoring: !st.penOn,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onPanStart: (d) => st.addStroke(d.localPosition),
            onPanUpdate: (d) => st.extendStroke(d.localPosition),
            child: CustomPaint(painter: _InkPainter(st.strokes, accentOf(context))),
          ),
        ),
      ),
      if (st.penOn)
        Positioned(
          right: u(6),
          top: u(6),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: u(12), vertical: u(6)),
            decoration: BoxDecoration(color: accentOf(context), borderRadius: BorderRadius.circular(u(20))),
            child: MT('필기 중 · 연필을 다시 누르면 끝', size: 15, color: Colors.white, weight: FontWeight.w800, maxLines: 1),
          ),
        ),
    ]);
  }
}

class _InkPainter extends CustomPainter {
  _InkPainter(this.strokes, this.color);
  final List<List<Offset>> strokes;
  final Color color;
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (final st in strokes) {
      if (st.length < 2) continue;
      final path = Path()..moveTo(st.first.dx, st.first.dy);
      for (final o in st.skip(1)) {
        path.lineTo(o.dx, o.dy);
      }
      c.drawPath(path, p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => true;
}

// ───────────────────────── 스크롤 + ▼ 안내 ─────────────────────────
/// 내용이 넘치면 스크롤되고, 아래에 더 있으면 ▼ 안내를 띄운다 (글자 130%에서도 잘림 없음).
class ScrollPane extends StatefulWidget {
  const ScrollPane({super.key, required this.children, this.padding = EdgeInsets.zero, this.gap = 0});
  final List<Widget> children;
  final EdgeInsets padding;
  final double gap;
  @override
  State<ScrollPane> createState() => _ScrollPaneState();
}

class _ScrollPaneState extends State<ScrollPane> {
  final _c = ScrollController();
  bool _more = false;

  void _check() {
    if (!_c.hasClients) return;
    final m = _c.position.maxScrollExtent - _c.position.pixels > 4;
    if (m != _more) setState(() => _more = m);
  }

  @override
  void initState() {
    super.initState();
    _c.addListener(_check);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _check();
    });
    return Stack(children: [
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (_) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _check();
          });
          return false;
        },
        child: SingleChildScrollView(
          key: const ValueKey('rightScroll'),
          controller: _c,
          padding: widget.padding,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (var i = 0; i < widget.children.length; i++) ...[
              if (i > 0 && widget.gap > 0) SizedBox(height: widget.gap),
              widget.children[i],
            ],
          ]),
        ),
      ),
      if (_more)
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: IgnorePointer(
            child: Container(
              key: const ValueKey('scrollHint'),
              height: u(40),
              alignment: Alignment.bottomCenter,
              decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [kBg.withValues(alpha: 0), kBg])),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: u(12), vertical: u(3)),
                decoration: BoxDecoration(color: accentOf(context), borderRadius: BorderRadius.circular(u(20))),
                child: MT('▼ 아래로 더 있어요', size: 14, color: Colors.white, weight: FontWeight.w800, height: 1.2, maxLines: 1),
              ),
            ),
          ),
        ),
    ]);
  }
}
