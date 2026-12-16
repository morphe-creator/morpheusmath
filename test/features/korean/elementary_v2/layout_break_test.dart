import 'package:morpheusmath/features/korean/elementary_v2/elem_ko_all.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('태블릿 판정: 짧은 변 ≥ 600dp', () {
    const phones = [Size(844, 390), Size(800, 480), Size(960, 540), Size(390, 844)];
    const tablets = [Size(1280, 800), Size(1024, 768), Size(1194, 834), Size(1280, 720), Size(768, 1024)];
    for (final s in phones) {
      final b = ElemKoBreak(s);
      expect(b.isTablet, isFalse, reason: '${s.width}x${s.height}');
      expect(b.isPhone, isTrue);
    }
    for (final s in tablets) {
      final b = ElemKoBreak(s);
      expect(b.isTablet, isTrue, reason: '${s.width}x${s.height}');
      expect(b.isPhone, isFalse);
    }
  });

  test('가로 분할: 폰 가로와 태블릿 가로는 옆 배치, 세로는 위아래', () {
    expect(const ElemKoBreak(Size(844, 390)).splitSideBySide, isTrue);
    expect(const ElemKoBreak(Size(800, 480)).splitSideBySide, isTrue);
    expect(const ElemKoBreak(Size(960, 540)).splitSideBySide, isTrue);
    expect(const ElemKoBreak(Size(390, 844)).splitSideBySide, isFalse);
    expect(const ElemKoBreak(Size(1280, 800)).splitSideBySide, isTrue);
    expect(const ElemKoBreak(Size(1024, 768)).splitSideBySide, isTrue);
    expect(const ElemKoBreak(Size(1194, 834)).splitSideBySide, isTrue);
    expect(const ElemKoBreak(Size(768, 1024)).splitSideBySide, isFalse);
  });

  test('폰 가로는 글자를 줄이고, 여유 있는 태블릿은 키운다', () {
    const phoneL = ElemKoBreak(Size(844, 390));
    const phoneP = ElemKoBreak(Size(390, 844));
    const tabletTight = ElemKoBreak(Size(1280, 800));
    const tabletRoomy = ElemKoBreak(Size(1280, 900));
    expect(phoneL.isPhoneLandscape, isTrue);
    expect(phoneL.type(20), closeTo(15.6, 0.01));
    expect(phoneP.type(20), 20);
    expect(tabletTight.isTightTablet, isTrue);
    expect(tabletTight.type(20), closeTo(21.6, 0.01));
    expect(tabletRoomy.isTightTablet, isFalse);
    expect(tabletRoomy.type(20), closeTo(23, 0.01));
    expect(tabletTight.choiceH, greaterThan(phoneL.choiceH));
    expect(tabletTight.ttsMin, greaterThan(phoneL.ttsMin));
    expect(tabletRoomy.artFlexFor(11), greaterThan(phoneL.artFlexFor(11)));
  });
}
