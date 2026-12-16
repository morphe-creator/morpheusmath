/// 게임 화면 공용 스타일: 반투명 글래스 HUD·색·아이콘.
library;

import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../data/sail_sound.dart';
import '../domain/sail_types.dart';

abstract final class SailColors {
  static const ink = Color(0xFF07121F);
  static const glass = Color(0xB30B1A2E);
  static const glassDeep = Color(0xE60A1626);
  static const holo = Color(0xFF43E0FF);
  static const holoDim = Color(0x6643E0FF);
  static const gold = Color(0xFFFFC857);
  static const good = Color(0xFF5BE38C);
  static const warn = Color(0xFFFFB347);
  static const danger = Color(0xFFFF5D73);
  static const text = Color(0xFFF2F7FF);
  static const textDim = Color(0xFFB7C7DD);
  static const parchment = Color(0xFFE9D8B4);
  static const sea = Color(0xFF0E3A5C);

  static Color severity(int s) => switch (s) {
        0 => holo,
        1 => good,
        2 => warn,
        _ => danger,
      };
}

/// 반투명 글래스 패널(배경을 흐리게 비춰요).
class SailGlass extends StatelessWidget {
  const SailGlass({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(10),
    this.radius = 14,
    this.glow = SailColors.holoDim,
    this.color = SailColors.glass,
    this.blur = 8,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color glow;
  final Color color;
  final double blur;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: glow, width: 1.2),
            boxShadow: [BoxShadow(color: glow.withValues(alpha: 0.25), blurRadius: 12)],
          ),
          // ListTile/SwitchListTile 잉크가 색 바탕 위에 보이도록(Flutter 3.4x 어서션 대응) 투명 Material을 둬요.
          child: Material(type: MaterialType.transparency, child: Padding(padding: padding, child: child)),
        ),
      ),
    );
  }
}

/// 게임 화면 아래 어디서든 효과음 컨트롤러를 쓸 수 있게 해 줘요(없으면 무음).
class SailSoundScope extends InheritedWidget {
  const SailSoundScope({super.key, required this.sound, required super.child});
  final SailSoundController? sound;

  static SailSoundController? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SailSoundScope>()?.sound;

  @override
  bool updateShouldNotify(SailSoundScope old) => old.sound != sound;
}

/// 글래스 버튼.
class SailHoloButton extends StatelessWidget {
  const SailHoloButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color = SailColors.holo,
    this.dense = false,
    this.tapSound = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color color;
  final bool dense;

  /// 누를 때 클릭 효과음(sfx_tap)을 내요. 주요 메뉴·상단 버튼에만 켜요.
  final bool tapSound;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final c = enabled ? color : SailColors.textDim.withValues(alpha: 0.5);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed == null
            ? null
            : () {
                if (tapSound) SailSoundScope.maybeOf(context)?.play(SailSfx.tap);
                onPressed!();
              },
        borderRadius: BorderRadius.circular(10),
        child: Ink(
          padding: EdgeInsets.symmetric(horizontal: dense ? 8 : 12, vertical: dense ? 6 : 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            gradient: LinearGradient(colors: [c.withValues(alpha: 0.28), c.withValues(alpha: 0.12)]),
            border: Border.all(color: c.withValues(alpha: 0.9)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: dense ? 15 : 18, color: c),
                const SizedBox(width: 5),
              ],
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: enabled ? SailColors.text : c, fontWeight: FontWeight.w800, fontSize: dense ? 12 : 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SailChip extends StatelessWidget {
  const SailChip(this.text, {super.key, this.color = SailColors.holo, this.icon});
  final String text;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.7)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 13, color: color), const SizedBox(width: 3)],
          Flexible(child: Text(text, style: TextStyle(color: color, fontSize: 11.5, fontWeight: FontWeight.w700))),
        ],
      ),
    );
  }
}

const TextStyle kSailTitle = TextStyle(color: SailColors.text, fontSize: 17, fontWeight: FontWeight.w900);
const TextStyle kSailBody = TextStyle(color: SailColors.text, fontSize: 13.5, height: 1.35);
const TextStyle kSailDim = TextStyle(color: SailColors.textDim, fontSize: 12, height: 1.3);

IconData sailWeatherIcon(SailWeather w) => switch (w) {
      SailWeather.clear => Icons.wb_sunny_rounded,
      SailWeather.tailwind => Icons.air_rounded,
      SailWeather.headwind => Icons.wind_power_rounded,
      SailWeather.fog => Icons.cloud_rounded,
      SailWeather.storm => Icons.thunderstorm_rounded,
      SailWeather.sandstorm => Icons.blur_on_rounded,
      SailWeather.heavyRain => Icons.water_drop_rounded,
      SailWeather.snowstorm => Icons.ac_unit_rounded,
    };

Color sailWeatherColor(SailWeather w) => switch (w) {
      SailWeather.clear => SailColors.gold,
      SailWeather.tailwind => SailColors.good,
      SailWeather.headwind || SailWeather.fog || SailWeather.heavyRain => SailColors.warn,
      _ => SailColors.danger,
    };

IconData sailSeasonIcon(SailSeason s) => switch (s) {
      SailSeason.spring => Icons.local_florist_rounded,
      SailSeason.summer => Icons.wb_sunny_rounded,
      SailSeason.autumn => Icons.eco_rounded,
      SailSeason.winter => Icons.ac_unit_rounded,
    };

IconData sailEventIcon(SailVoyageEventType t) => switch (t) {
      SailVoyageEventType.depart => Icons.sailing_rounded,
      SailVoyageEventType.tailwind => Icons.air_rounded,
      SailVoyageEventType.headwindDelay => Icons.wind_power_rounded,
      SailVoyageEventType.fogDelay => Icons.cloud_rounded,
      SailVoyageEventType.storm => Icons.thunderstorm_rounded,
      SailVoyageEventType.sandstorm => Icons.blur_on_rounded,
      SailVoyageEventType.snowstorm => Icons.ac_unit_rounded,
      SailVoyageEventType.pirateAttack => Icons.flag_rounded,
      SailVoyageEventType.banditAttack => Icons.warning_amber_rounded,
      SailVoyageEventType.guardsRepelled => Icons.shield_rounded,
      SailVoyageEventType.customsCheck => Icons.receipt_long_rounded,
      SailVoyageEventType.emergencySupplies => Icons.inventory_2_rounded,
      SailVoyageEventType.arrive => Icons.anchor_rounded,
    };

String sailDuration(int ms) {
  if (ms <= 0) return '곧';
  final m = (ms / 60000).ceil();
  if (m < 60) return '$m분';
  final h = m ~/ 60;
  if (h < 24) return '$h시간 ${m % 60}분';
  return '${h ~/ 24}일 ${h % 24}시간';
}

/// 스크롤 목록 아래쪽을 살짝 흐리게 해서 "더 있어요"를 알려 줘요(글자가 잘려 보이지 않게).
Widget sailFadeBottom(Widget child, {double fade = 22}) => ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (r) {
        final s = r.height <= 0 ? 0.9 : (1 - fade / r.height).clamp(0.0, 1.0);
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const [Color(0xFFFFFFFF), Color(0xFFFFFFFF), Color(0x00FFFFFF)],
          stops: [0, s, 1],
        ).createShader(r);
      },
      child: child,
    );
