import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'castaway_salt_stage.dart';
import 'castaway_script.dart';
import 'elia_beach_sprite.dart';

class CastawaySpeechFrame extends StatelessWidget {
  const CastawaySpeechFrame({
    super.key,
    required this.line,
    required this.sceneId,
    this.onInlineNext,
  });

  final CastawayLine line;
  final String sceneId;
  final VoidCallback? onInlineNext;
  static const beach = 'assets/images/social_sim/castaway/beach-terrain.webp';
  static const elia = '${EliaBeachSprite.path}profile_8.webp';
  static const horong = 'assets/images/social_sim/sail/ui/horong.webp';
  static const eliaPortrait =
      'assets/images/social_sim/castaway/elia-v9-portrait.webp';
  static const horongPortrait =
      'assets/images/social_sim/castaway/horong-v9-portrait.webp';
  static const dusk =
      'assets/images/social_sim/castaway/shore-v9-dialogue.webp';
  static const _firstShore = {'beach', 'bag', 'drank', 'shared', 'names'};
  static const lineKey = ValueKey('castaway-line');

  @override
  Widget build(BuildContext context) {
    final characterLine = line.speaker != '묘사';
    final bubble = line.usesBubble;
    final isElia = line.speaker == '엘리아';
    final compact = CastawaySaltStage.canCollectAt(sceneId);
    final prop = sceneId == 'salt_finish' || sceneId.startsWith('fish');
    final style = Theme.of(context).textTheme.bodyLarge!.copyWith(
      color: bubble ? const Color(0xff24373d) : const Color(0xfff5f9fa),
      height: 1.44,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (sceneId != 'storm')
          ClipRRect(
            borderRadius: bubble
                ? BorderRadius.circular(14)
                : const BorderRadius.vertical(top: Radius.circular(14)),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.asset(
                    _firstShore.contains(sceneId) ? dusk : beach,
                    fit: BoxFit.cover,
                    alignment: const Alignment(0, -.35),
                    excludeFromSemantics: true,
                  ),
                ),
                if (!bubble)
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            const Color(0xff183a49).withAlpha(11),
                            const Color(0xff172d3c).withAlpha(65),
                          ],
                        ),
                      ),
                    ),
                  ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (bubble)
                      LayoutBuilder(
                        key: const ValueKey('castaway-speech-bubble'),
                        builder: (context, constraints) {
                          final w = constraints.maxWidth;
                          final available = math.min(w * .76, 340.0);
                          final measure = TextPainter(
                            text: TextSpan(text: line.text, style: style),
                            textDirection: Directionality.of(context),
                            textScaler: MediaQuery.textScalerOf(context),
                          )..layout(maxWidth: math.max(1, available - 22));
                          final width = (measure.width.ceilToDouble() + 22)
                              .clamp(math.min(68.0, available), available)
                              .toDouble();
                          measure.dispose();
                          final center = w * (isElia ? .25 : .75);
                          final left = (center - width / 2)
                              .clamp(8.0, w - width - 8.0)
                              .toDouble();
                          final tail = (center - left - 5)
                              .clamp(11.0, width - 21.0)
                              .toDouble();
                          return Padding(
                            padding: EdgeInsets.only(
                              left: left,
                              right: w - left - width,
                              top: 10,
                            ),
                            child: Semantics(
                              label: line.speaker,
                              container: true,
                              child: Stack(
                                children: [
                                  Positioned(
                                    bottom: 2,
                                    left: tail,
                                    child: Transform.rotate(
                                      angle: math.pi / 4,
                                      child: const SizedBox(
                                        width: 11,
                                        height: 11,
                                        child: ColoredBox(
                                          color: Color(0xfffdf8e9),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: Container(
                                      width: width,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 11,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xfffdf8e9),
                                        borderRadius: BorderRadius.circular(13),
                                      ),
                                      child: Text(
                                        line.text,
                                        key: lineKey,
                                        style: style,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    SizedBox(
                      key: ValueKey(
                        bubble
                            ? 'castaway-bubble-actors'
                            : 'castaway-portrait-stage',
                      ),
                      height: bubble ? 104 : (compact ? 118 : 178),
                      child: Stack(
                        alignment: Alignment.bottomCenter,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: _Actor(
                                  name: '엘리아',
                                  path: bubble ? elia : eliaPortrait,
                                  cutIn: !bubble,
                                  compact: compact,
                                  speaking: isElia,
                                  dim: !bubble && characterLine && !isElia,
                                ),
                              ),
                              Expanded(
                                child: _Actor(
                                  name: '호롱이',
                                  path: bubble ? horong : horongPortrait,
                                  cutIn: !bubble,
                                  compact: compact,
                                  speaking: characterLine && !isElia,
                                  dim: !bubble && characterLine && isElia,
                                ),
                              ),
                            ],
                          ),
                          if (prop)
                            Positioned(
                              bottom: 8,
                              child: CastawayStoryProp(
                                salt: sceneId == 'salt_finish',
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        if (!bubble) ...[
          Container(
            key: const ValueKey('castaway-dialogue-panel'),
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
            decoration: BoxDecoration(
              color: const Color(0xff112d40),
              border: Border.all(color: const Color(0xffeedfb3)),
              borderRadius: sceneId == 'storm'
                  ? BorderRadius.circular(14)
                  : const BorderRadius.vertical(bottom: Radius.circular(14)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (characterLine) ...[
                  Text(
                    line.speaker,
                    style: Theme.of(context).textTheme.titleSmall!.copyWith(
                      color: const Color(0xffffe09a),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                Text(line.text, key: lineKey, style: style),
                if (onInlineNext != null) ...[
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton(
                      key: const ValueKey('castaway-inline-next'),
                      onPressed: onInlineNext,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xfff0dcac),
                        foregroundColor: const Color(0xff203649),
                        minimumSize: const Size(68, 44),
                      ),
                      child: const Text('다음'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Actor extends StatelessWidget {
  const _Actor({
    required this.name,
    required this.path,
    required this.cutIn,
    required this.compact,
    required this.speaking,
    required this.dim,
  });
  final String name;
  final String path;
  final bool cutIn;
  final bool compact;
  final bool speaking;
  final bool dim;

  @override
  Widget build(BuildContext context) {
    final isElia = name == '엘리아';
    final horongHeight = cutIn ? (compact ? 81.0 : 130.0) : 64.0;
    final art = isElia && cutIn
        ? LayoutBuilder(
            builder: (context, constraints) {
              // The 480×702 original is full-figure. Frame the upper 64% without
              // cutting the crown or the waist ribbon at narrower widths.
              const aspect = 480 / 702;
              const crop = .64;
              final available = (compact ? 112.0 : 170.0)
                  .clamp(0.0, constraints.maxHeight)
                  .toDouble();
              final fullHeight = math.min(
                available / crop,
                constraints.maxWidth / aspect,
              );
              final width = fullHeight * aspect;
              return SizedBox(
                width: width,
                height: fullHeight * crop,
                child: ClipRect(
                  child: OverflowBox(
                    alignment: Alignment.topCenter,
                    minHeight: fullHeight,
                    maxHeight: fullHeight,
                    minWidth: width,
                    maxWidth: width,
                    child: Image.asset(
                      path,
                      fit: BoxFit.contain,
                      alignment: Alignment.topCenter,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              );
            },
          )
        : Image.asset(
            path,
            height: isElia ? 94 : horongHeight,
            width: isElia ? null : horongHeight,
            fit: BoxFit.contain,
            excludeFromSemantics: true,
          );
    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: isElia ? 0 : (cutIn && !compact ? 18 : 9),
        ),
        child: Semantics(
          key: speaking ? const ValueKey('castaway-speaking-actor') : null,
          image: true,
          label: speaking ? '$name 말하는 중' : name,
          child: ColorFiltered(
            colorFilter: ColorFilter.mode(
              dim ? const Color(0x68111d2c) : Colors.transparent,
              BlendMode.srcATop,
            ),
            child: art,
          ),
        ),
      ),
    );
  }
}
