/// 인과 장치 공용 색 · 글자 · 움직임 규칙.
library;

import 'package:flutter/material.dart';

import 'causal_specs.dart';

class CausalColors {
  CausalColors._();

  static const ink = Color(0xFF2B2522);
  static const inkSoft = Color(0xFF6B625C);
  static const line = Color(0xFFE3DAD2);
  static const paper = Color(0xFFFFFCF7);
  static const cause = Color(0xFFD0573A);
  static const process = Color(0xFFC98A12);
  static const result = Color(0xFF2E8A57);
  static const wrongBg = Color(0xFFFBE7E3);

  static Color role(CausalRole r) => switch (r) {
        CausalRole.cause => cause,
        CausalRole.process => process,
        CausalRole.result => result,
      };

  static Color tint(Color c, [double a = .12]) => Color.alphaBlend(c.withValues(alpha: a), Colors.white);
}

/// 움직임 줄이기: 직접 넘긴 값이 있으면 그것, 없으면 기기 설정(애니메이션 끄기)을 따른다.
bool causalReduceMotion(BuildContext context, [bool? override]) =>
    override ?? MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// 장치 공통 움직임 시간.
const kCausalReveal = Duration(milliseconds: 650);
const kCausalSlide = Duration(milliseconds: 380);
const kCausalMotion = Duration(milliseconds: 1800);

TextStyle causalText(double size, {FontWeight weight = FontWeight.w600, Color color = CausalColors.ink, double height = 1.35}) =>
    TextStyle(fontSize: size, fontWeight: weight, color: color, height: height);
