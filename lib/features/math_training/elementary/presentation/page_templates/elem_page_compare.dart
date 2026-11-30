/// compare (비교): 두 식·두 결과를 나란히 보여 주는 그림 페이지.
///
/// 인포그래픽과 같은 뼈대(왼쪽 그림 카드 + 오른쪽 호롱 해설, 그림은 눌러서 크게 보기)이고
/// 그림 영역이 더 넓다. 그림 아이디는 왼쪽·오른쪽이 함께 들어 있는 비교 그림을 쓴다
/// (예: mix01_compare).
///
/// 원고:
///   ## Step 4 괄호가 있으면 값이 달라져요
///   형식: 비교
///   호롱: 이 두 식을 비교해 볼까?
///   그림: mix01_compare
///   호롱: 왼쪽은 33, 오른쪽은 23이야.
library;

import 'package:flutter/widgets.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_infographic.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/page_templates/elem_page_template.dart';

Widget buildElemPageCompare(ElemPageContext c) =>
    buildElemPageInfographic(c, figureFlex: 14, chatFlex: 9, labelPrefix: '비교 · ');