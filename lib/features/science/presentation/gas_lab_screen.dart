import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/science/domain/gas_laws.dart';
import 'package:morpheusmath/features/science/presentation/widgets/gas_lab_scene.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';

enum _GasMode { charles, boyle, avogadro }

/// 보일·샤를 모의실험. 왼쪽 실린더, 오른쪽 손잡이.
class GasLabScreen extends StatefulWidget {
  const GasLabScreen({super.key});

  @override
  State<GasLabScreen> createState() => _GasLabScreenState();
}

class _GasLabScreenState extends State<GasLabScreen>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _rng = math.Random(7);
  var _mode = _GasMode.charles;
  var _t = GasLaws.tRoom;
  var _v = GasLaws.vRoom;
  var _n = GasLaws.nRoom;
  var _pinLocked = true;
  var _expanding = false;
  var _bursting = false;
  var _burst = 0.0;
  var _failDialogOpen = false;
  final _particles = <GasParticle>[];
  var _hits = 0;
  var _hitWindow = 0.0;
  var _hitsPerSec = GasLaws.collisionsPerSec(
    t: GasLaws.tRoom,
    v: GasLaws.vRoom,
    n: GasLaws.nRoom,
  );
  var _hitsPer5Sec = GasLaws.collisionsPer5Sec(
    t: GasLaws.tRoom,
    v: GasLaws.vRoom,
    n: GasLaws.nRoom,
  );
  Duration _lastTick = Duration.zero;

  double get _p => GasLaws.pressure(t: _t, v: _v, n: _n);

  @override
  void initState() {
    super.initState();
    _spawn();
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _spawn() {
    final count = GasLaws.particleCount(_n);
    _particles
      ..clear()
      ..addAll([
        for (var i = 0; i < count; i++)
          GasParticle(
            _rng.nextDouble(),
            _rng.nextDouble(),
            (_rng.nextDouble() * 2 - 1),
            (_rng.nextDouble() * 2 - 1),
          ),
      ]);
  }

  void _onTick(Duration elapsed) {
    if (_lastTick == Duration.zero) {
      _lastTick = elapsed;
      return;
    }
    var dt = (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;
    if (dt <= 0 || dt > 0.08) dt = 0.016;

    final speed = GasLaws.particleSpeed(_t);
    var hits = 0;
    for (final p in _particles) {
      p.x += p.vx * speed * dt;
      p.y += p.vy * speed * dt;
      if (p.x < 0) {
        p.x = 0;
        p.vx = p.vx.abs();
        hits++;
      } else if (p.x > 1) {
        p.x = 1;
        p.vx = -p.vx.abs();
        hits++;
      }
      if (p.y < 0) {
        if (!_bursting) {
          p.y = 0;
          p.vy = p.vy.abs();
          hits++;
        }
      } else if (p.y > 1) {
        p.y = 1;
        p.vy = -p.vy.abs();
        hits++;
      }
      if (_bursting) {
        p.vy -= 2.8 * dt;
        p.vx += (p.vx >= 0 ? 1 : -1) * 0.55 * dt;
      }
    }

    if (_bursting) {
      _burst = (_burst + dt * 1.35).clamp(0.0, 1.0);
      if (_burst >= 1 && !_failDialogOpen) {
        _failDialogOpen = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _showFailDialog();
        });
      }
    } else if (_expanding && !_pinLocked && _mode != _GasMode.boyle) {
      if (GasLaws.lidWouldFlyOff(_t, n: _n)) {
        _bursting = true;
        _expanding = false;
        _v = GasLaws.vMax;
      } else {
        final target = GasLaws.volumeAtAtm(_t, n: _n);
        final next = _v + (target - _v) * (1 - math.exp(-dt * 2.4));
        if ((next - target).abs() < 0.008) {
          _v = target;
          _expanding = false;
        } else {
          _v = next;
        }
      }
    }

    _hits += hits;
    _hitWindow += dt;
    if (_hitWindow >= 1.0) {
      _hitsPerSec = (_hits / _hitWindow).round().clamp(0, 240);
      _hitsPer5Sec = (_hitsPerSec * 5).clamp(0, 1200);
      _hits = 0;
      _hitWindow = 0;
    }

    setState(() {});
  }

  void _setMode(_GasMode mode) {
    if (mode == _mode || _bursting) return;
    setState(() {
      _mode = mode;
      _pinLocked = mode != _GasMode.boyle;
      _expanding = false;
    });
  }

  void _followAtmosphere() {
    if (_pinLocked) return;
    if (GasLaws.lidWouldFlyOff(_t, n: _n)) {
      _startBurst();
    } else {
      _expanding = true;
    }
  }

  void _setTemp(double t) {
    if (_bursting) return;
    setState(() => _t = t);
    if (_mode == _GasMode.charles) _followAtmosphere();
  }

  void _setMoles(double n) {
    if (_bursting) return;
    setState(() => _n = n);
    _spawn();
    if (_mode == _GasMode.avogadro) _followAtmosphere();
  }

  void _togglePin() {
    if (_mode == _GasMode.boyle || _bursting) return;
    if (_pinLocked && GasLaws.lidWouldFlyOff(_t, n: _n)) {
      _startBurst();
      return;
    }
    setState(() {
      _pinLocked = !_pinLocked;
      _expanding = !_pinLocked;
    });
  }

  void _startBurst() {
    setState(() {
      _pinLocked = false;
      _expanding = false;
      _bursting = true;
      _burst = 0;
      _v = GasLaws.vMax;
    });
  }

  void _resetLab() {
    setState(() {
      _mode = _GasMode.charles;
      _t = GasLaws.tRoom;
      _v = GasLaws.vRoom;
      _n = GasLaws.nRoom;
      _pinLocked = true;
      _expanding = false;
      _bursting = false;
      _burst = 0;
      _failDialogOpen = false;
      _hits = 0;
      _hitWindow = 0;
    });
    _spawn();
  }

  Future<void> _showFailDialog() async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1A1512),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFF5D4037), width: 1.4),
          ),
          title: const Text(
            '펑!',
            style: TextStyle(
              color: Color(0xFFFFCC80),
              fontWeight: FontWeight.w900,
            ),
          ),
          content: const Text(
            '피스톤이 열린 윗면으로 튀어나가 실험에 실패했어요.',
            style: TextStyle(
              color: Color(0xFFE0E0E0),
              height: 1.45,
              fontWeight: FontWeight.w600,
            ),
          ),
          actions: [
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: LabChrome.tealFill,
                foregroundColor: LabChrome.creamSoft,
              ),
              onPressed: () {
                Navigator.of(ctx).pop();
                _resetLab();
              },
              child: const Text('다시 하기'),
            ),
          ],
        );
      },
    );
  }

  String get _premise {
    if (_bursting) {
      return '펑! 칸이 용기보다 커지려 해서 피스톤이 열린 윗면으로 튀어나갔다.';
    }
    if (_mode == _GasMode.boyle) {
      return '윗면은 대기에 열려 있다. 온도와 넣는 양은 고정이고, 손으로 피스톤을 쥐거나 늘린다.';
    }
    if (_mode == _GasMode.avogadro) {
      if (_pinLocked) {
        return '윗면은 대기에 열려 있다. 핀이 칸을 붙잡은 채 기체를 더 넣거나 뺀다.';
      }
      return '핀을 뺐다. 윗면의 대기가 피스톤을 누르고, 기체를 더 넣으면 칸이 넓어져 대기와 같아진다.';
    }
    if (_pinLocked) {
      return '윗면은 대기에 열려 있다. 핀이 칸을 붙잡으니, 온도를 올리면 벽에 더 자주·세게 친다.';
    }
    return '핀을 뺐다. 윗면의 대기가 피스톤을 누르고, 안이 더 세면 칸이 넓어져 대기와 같아진다.';
  }

  String get _readout {
    if (_bursting) return '피스톤이 열린 윗면으로 튀어나가는 중… 검은 연기가 피어오른다.';
    final p = _p;
    if (_t <= 0.02) {
      return '절대 0도. 입자가 멈췄다. 넣거나 쥐어도 밀어 주는 손이 없다.';
    }
    if (_mode == _GasMode.boyle) {
      if (p > 1.08) return '칸이 좁아 충돌이 잦다. 압력이 대기보다 세다.';
      if (p < 0.92) return '칸이 넓어 충돌이 드물다. 압력이 대기보다 약하다.';
      return '충돌이 대기와 비슷한 세기.';
    }
    if (_mode == _GasMode.avogadro) {
      if (_pinLocked) {
        if (GasLaws.lidWouldFlyOff(_t, n: _n)) {
          return '칸이 용기보다 커지려 한다. 지금 핀을 빼면 피스톤이 열린 윗면으로 튀어나간다.';
        }
        if (_n > 1.12) return '칸은 그대로인데 입자가 늘었다. 벽을 더 자주 친다. 압력이 커졌다.';
        if (_n < 0.88) return '칸은 그대로인데 입자가 줄었다. 벽을 덜 친다. 압력이 작아졌다.';
        return '교실에서 시작한 양. 핀을 붙잡은 채 기체를 더 넣어 보자.';
      }
      if (_expanding) return '칸이 넓어지는 중. 기체를 더 넣었더니 자리가 필요해졌다.';
      if (GasLaws.nearAtm(p) && _n > 1.12) {
        return '압력은 대기와 같고, 칸만 넓어졌다. 넣는 양↑ 부피↑.';
      }
      if (GasLaws.nearAtm(p) && _n < 0.88) {
        return '압력은 대기와 같고, 칸이 줄었다. 넣는 양↓ 부피↓.';
      }
      return '압력이 대기와 같다. 기체를 더 넣거나 빼면 칸이 따라간다.';
    }
    if (_pinLocked) {
      if (GasLaws.lidWouldFlyOff(_t, n: _n)) {
        return '칸이 용기보다 커지려 한다. 지금 핀을 빼면 피스톤이 열린 윗면으로 튀어나간다.';
      }
      if (p > 1.08) {
        return '칸은 그대로인데 입자가 빨라져 벽을 더 자주 친다. 압력이 커졌다.';
      }
      if (p < 0.92) {
        return '칸은 그대로인데 입자가 느려져 벽을 덜 친다. 압력이 작아졌다.';
      }
      return '교실 온도와 비슷한 칸. 핀을 빼고 데워 보자.';
    }
    if (_expanding) return '칸이 넓어지는 중. 벽에 치는 횟수가 줄어 대기와 맞춰진다.';
    if (GasLaws.nearAtm(p) && _t > 1.08) {
      return '압력은 대기와 같고, 칸만 넓어졌다. 온도↑ 부피↑. 샤를.';
    }
    if (GasLaws.nearAtm(p) && _t < 0.92) {
      return '압력은 대기와 같고, 칸이 줄었다. 온도↓ 부피↓. 샤를.';
    }
    return '압력이 대기와 같다. 온도를 바꾸면 칸이 따라간다.';
  }

  @override
  Widget build(BuildContext context) {
    final tablet = deviceLayoutOf(context) == DeviceLayout.tablet;
    final wide = tablet || MediaQuery.sizeOf(context).width >= 560;
    return StarryBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            '실험 · 보일·샤를·몰수',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.appBarTitle(context),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.scienceLab);
              }
            },
          ),
          actions: const [
            WalletStarAppBarAction(focus: StarKind.blue),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(scaledSpacing(context, tablet ? 10 : 6)),
            child: Column(
              children: [
                _strip(_premise),
                SizedBox(height: scaledSpacing(context, 6)),
                Expanded(
                  child: wide
                      ? Row(
                          children: [
                            Expanded(flex: 6, child: _scene()),
                            SizedBox(width: scaledSpacing(context, 8)),
                            Expanded(flex: 4, child: _controls()),
                          ],
                        )
                      : Column(
                          children: [
                            Expanded(flex: 5, child: _scene()),
                            SizedBox(height: scaledSpacing(context, 6)),
                            Expanded(flex: 4, child: _controls()),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _strip(String text) {
    return DecoratedBox(
      decoration: LabChrome.panel(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Text(text, style: LabChrome.labelStyle(context)),
      ),
    );
  }

  Widget _scene() {
    return GasLabScene(
      volume: _v,
      temperature: _t,
      pinLocked: _mode != _GasMode.boyle && _pinLocked,
      particles: _particles,
      burst: _burst,
    );
  }

  Widget _controls() {
    return DecoratedBox(
      decoration: LabChrome.panel(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<_GasMode>(
              showSelectedIcon: false,
              style: ButtonStyle(
                foregroundColor: WidgetStateProperty.resolveWith((s) {
                  return s.contains(WidgetState.selected)
                      ? LabChrome.creamSoft
                      : LabChrome.cream;
                }),
                backgroundColor: WidgetStateProperty.resolveWith((s) {
                  return s.contains(WidgetState.selected)
                      ? LabChrome.tealFill
                      : LabChrome.navy.withValues(alpha: 0.55);
                }),
              ),
              segments: const [
                ButtonSegment(value: _GasMode.charles, label: Text('샤를')),
                ButtonSegment(value: _GasMode.boyle, label: Text('보일')),
                ButtonSegment(value: _GasMode.avogadro, label: Text('몰수')),
              ],
              selected: {_mode},
              onSelectionChanged: _bursting ? null : (s) => _setMode(s.first),
            ),
            const SizedBox(height: 12),
            _meter('벽에 치는 횟수', '$_hitsPerSec / 초'),
            _meter('평균 충돌 (5초)', '$_hitsPer5Sec / 5초'),
            _meter('안쪽 압력 (대기=1)', _p.toStringAsFixed(2)),
            _meter('실린더 내부 부피', GasLaws.formatVolumeL(_v)),
            _meter('온도', _tempLabel(_t)),
            _meter('넣는 기체', _moleLabel(_n)),
            const SizedBox(height: 8),
            if (_mode == _GasMode.charles) ...[
              Text('실린더 온도', style: LabChrome.titleStyle(context)),
              SliderTheme(
                data: _sliderTheme(context),
                child: Slider(
                  value: _t,
                  min: GasLaws.tMin,
                  max: GasLaws.tMax,
                  onChanged: _bursting ? null : _setTemp,
                ),
              ),
              Text(_tempFeel(_t), style: LabChrome.labelStyle(context)),
              const SizedBox(height: 8),
              LabFilledButton(
                label: _pinLocked ? '고정핀 빼기' : '고정핀 끼우기',
                onPressed: _bursting ? null : _togglePin,
              ),
            ] else if (_mode == _GasMode.avogadro) ...[
              Text('넣는 기체의 양', style: LabChrome.titleStyle(context)),
              SliderTheme(
                data: _sliderTheme(context),
                child: Slider(
                  value: _n,
                  min: GasLaws.nMin,
                  max: GasLaws.nMax,
                  onChanged: _bursting ? null : _setMoles,
                ),
              ),
              Text(_moleFeel(_n), style: LabChrome.labelStyle(context)),
              const SizedBox(height: 8),
              LabFilledButton(
                label: _pinLocked ? '고정핀 빼기' : '고정핀 끼우기',
                onPressed: _bursting ? null : _togglePin,
              ),
            ] else ...[
              Text('온도와 넣는 양은 고정해 두었다', style: LabChrome.titleStyle(context)),
              Text(
                '${_tempFeel(_t)} · ${_moleFeel(_n)}',
                style: LabChrome.labelStyle(context),
              ),
              const SizedBox(height: 6),
              Text('실린더 내부 부피', style: LabChrome.labelStyle(context)),
              SliderTheme(
                data: _sliderTheme(context),
                child: Slider(
                  value: _v,
                  min: GasLaws.vMin,
                  max: GasLaws.vMax,
                  onChanged: _bursting
                      ? null
                      : (v) => setState(() => _v = v),
                ),
              ),
              Text(
                '${GasLaws.formatVolumeL(_v)}  ·  ${_volumeFeel(_v)}',
                style: LabChrome.labelStyle(context),
              ),
            ],
            const SizedBox(height: 12),
            Text(_readout, style: LabChrome.hintStyle(context)),
          ],
        ),
      ),
    );
  }

  Widget _meter(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: LabChrome.labelStyle(context))),
          Text(value, style: LabChrome.titleStyle(context)),
        ],
      ),
    );
  }

  String _volumeFeel(double v) {
    if (v > 1.12) return '내부 부피를 늘렸다';
    if (v < 0.88) return '내부 부피를 줄였다';
    return '처음 내부 부피';
  }

  String _tempLabel(double t) {
    final c = GasLaws.celsius(t).round();
    final k = GasLaws.kelvin(t).round();
    return '$c ℃  ·  $k K';
  }

  String _tempFeel(double t) {
    if (t <= 0.02) return '절대 0도';
    if (t < 0.35) return '절대 0도에 가깝다';
    if (t < 0.9) return '차갑다';
    if (t > 1.15) return '뜨겁다';
    return '교실 온도';
  }

  String _moleLabel(double n) {
    if (n > 1.15) return '더 넣음';
    if (n < 0.85) return '덜어 냄';
    return '처음과 비슷';
  }

  String _moleFeel(double n) {
    if (n > 1.35) return '기체를 많이 넣었다';
    if (n > 1.08) return '기체를 조금 더 넣었다';
    if (n < 0.65) return '기체를 많이 빼냈다';
    if (n < 0.92) return '기체를 조금 빼냈다';
    return '처음 넣은 양';
  }

  SliderThemeData _sliderTheme(BuildContext context) {
    return SliderTheme.of(context).copyWith(
      activeTrackColor: LabChrome.teal,
      inactiveTrackColor: LabChrome.cream.withValues(alpha: 0.22),
      thumbColor: LabChrome.cream,
    );
  }
}
