import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/english/presentation/widgets/wallet_star_app_bar_action.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/core/widgets/starry_background.dart';
import 'package:morpheusmath/features/science/domain/geometric_optics.dart';
import 'package:morpheusmath/features/science/presentation/widgets/lab_chrome.dart';
import 'package:morpheusmath/features/science/presentation/widgets/optics_lab_scene.dart';

/// 거울 또는 렌즈 광학대. 물체 거리와 스크린 거리를 맞춰 상이 어떻게 보이는지 본다.
class OpticsLabScreen extends StatefulWidget {
  const OpticsLabScreen.mirrors({super.key}) : kind = OpticsKind.mirror;

  const OpticsLabScreen.lenses({super.key}) : kind = OpticsKind.lens;

  final OpticsKind kind;

  @override
  State<OpticsLabScreen> createState() => _OpticsLabScreenState();
}

class _OpticsLabScreenState extends State<OpticsLabScreen> {
  var _converging = true;
  var _object = GeometricOptics.objectDefault;
  var _screen = GeometricOptics.screenDefault;

  OpticsImage get _image => GeometricOptics.image(
        converging: _converging,
        objectDistance: _object,
      );

  double get _sharp => GeometricOptics.screenSharpness(
        image: _image,
        screenDistance: _screen,
      );

  String get _premise {
    final name = widget.kind.convergingLabel(_converging);
    return '$name. ${widget.kind.benchHint}';
  }

  String get _readout {
    final nature = GeometricOptics.natureKo(_image);
    if (!_image.real || _image.atInfinity) return nature;
    if (_sharp >= 0.55) {
      return '$nature 스크린 거리가 상 거리와 맞아, 상이 또렷하다.';
    }
    if (_sharp > 0.12) {
      return '$nature 스크린을 상 거리에 더 가깝게 밀면 또렷해진다.';
    }
    final gap = widget.kind == OpticsKind.mirror ? '거울과 스크린' : '렌즈와 스크린';
    return '$nature 지금 스크린 위치에는 흐리다. $gap 사이를 상 거리에 맞춰 보자.';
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
            '실험 · ${widget.kind.titleKo}',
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

  Widget _scene() {
    return OpticsLabScene(
      kind: widget.kind,
      converging: _converging,
      objectDistance: _object,
      screenDistance: _screen,
      image: _image,
      sharpness: _sharp,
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

  Widget _controls() {
    return DecoratedBox(
      decoration: LabChrome.panel(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<bool>(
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
              segments: [
                ButtonSegment(
                  value: true,
                  label: Text(widget.kind.convergingLabel(true)),
                ),
                ButtonSegment(
                  value: false,
                  label: Text(widget.kind.convergingLabel(false)),
                ),
              ],
              selected: {_converging},
              onSelectionChanged: (s) => setState(() => _converging = s.first),
            ),
            const SizedBox(height: 12),
            _meter(
              widget.kind == OpticsKind.mirror ? '거울과 물체' : '렌즈와 물체',
              _object.toStringAsFixed(2),
            ),
            _meter(
              widget.kind == OpticsKind.mirror ? '거울과 스크린' : '렌즈와 스크린',
              _screen.toStringAsFixed(2),
            ),
            _meter(
              '상의 종류',
              _image.atInfinity
                  ? '아주 멀리'
                  : (_image.real ? '실상' : '허상'),
            ),
            _meter(
              '상의 거리',
              _image.atInfinity
                  ? '—'
                  : _image.distance.abs().toStringAsFixed(2),
            ),
            _meter(
              '스크린에 맺힘',
              !_image.real || _image.atInfinity
                  ? '안 맺힘 (허상)'
                  : (_sharp >= 0.55 ? '또렷' : (_sharp > 0.12 ? '흐림' : '위치 안 맞음')),
            ),
            const SizedBox(height: 8),
            Text(
              widget.kind == OpticsKind.mirror ? '거울과 물체 사이' : '렌즈와 물체 사이',
              style: LabChrome.titleStyle(context),
            ),
            SliderTheme(
              data: _sliderTheme(context),
              child: Slider(
                value: _object,
                min: GeometricOptics.objectMin,
                max: GeometricOptics.objectMax,
                onChanged: (v) => setState(() => _object = v),
              ),
            ),
            Text(
              widget.kind == OpticsKind.mirror ? '거울과 스크린 사이' : '렌즈와 스크린 사이',
              style: LabChrome.titleStyle(context),
            ),
            SliderTheme(
              data: _sliderTheme(context),
              child: Slider(
                value: _screen,
                min: GeometricOptics.screenMin,
                max: GeometricOptics.screenMax,
                onChanged: (v) => setState(() => _screen = v),
              ),
            ),
            const SizedBox(height: 8),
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

  SliderThemeData _sliderTheme(BuildContext context) {
    return SliderTheme.of(context).copyWith(
      activeTrackColor: LabChrome.teal,
      inactiveTrackColor: LabChrome.cream.withValues(alpha: 0.22),
      thumbColor: LabChrome.cream,
    );
  }
}
