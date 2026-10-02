import 'package:flutter/material.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/features/math_training/presentation/quiz/widgets/chalkboard_frame.dart';
import 'package:morpheusmath/features/science/data/cart_concept_pages.dart';
import 'package:morpheusmath/features/science/domain/cart_kinematics.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_dual_pane_view.dart';

/// 개념 기본서 — 한 장씩 PageView. 짧은 장을 한 Column에 쌓지 않는다.
class CartConceptPane extends StatefulWidget {
  const CartConceptPane({
    super.key,
    required this.forceN,
    required this.massKg,
    required this.frictionN,
    required this.acceleration,
    required this.initialVelocity,
    required this.pageIndex,
    required this.onPageChanged,
  });

  final double forceN;
  final double massKg;
  final double frictionN;
  final double acceleration;
  final double initialVelocity;
  final int pageIndex;
  final ValueChanged<int> onPageChanged;

  @override
  State<CartConceptPane> createState() => _CartConceptPaneState();
}

class _CartConceptPaneState extends State<CartConceptPane> {
  late final PageController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PageController(initialPage: widget.pageIndex);
  }

  @override
  void didUpdateWidget(covariant CartConceptPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pageIndex != widget.pageIndex &&
        _controller.hasClients &&
        _controller.page?.round() != widget.pageIndex) {
      _controller.animateToPage(
        widget.pageIndex,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = CartConceptPages.pages(
      forceN: widget.forceN,
      massKg: widget.massKg,
      frictionN: widget.frictionN,
      acceleration: widget.acceleration,
      initialVelocity: widget.initialVelocity,
    );
    final aText = CartKinematics.formatNumber(widget.acceleration);
    final v0Text = CartKinematics.formatNumber(widget.initialVelocity);
    final compact = deviceLayoutOf(context) == DeviceLayout.phone;
    final safeIndex = widget.pageIndex.clamp(0, pages.length - 1);

    return ChalkboardFrame(
      padding: EdgeInsets.all(scaledSpacing(context, compact ? 8 : 12)),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '지금 a = $aText m/s² · v0 = $v0Text m/s',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.chalkTitle(context).copyWith(
                    color: const Color(0xFFFFF59D),
                    fontSize: scaledFont(context, 14),
                  ),
                ),
              ),
              Text(
                '${safeIndex + 1}/${pages.length}',
                style: AppTypography.chalkLabel(context),
              ),
            ],
          ),
          SizedBox(height: scaledSpacing(context, 6)),
          Expanded(
            child: PageView.builder(
              itemCount: pages.length,
              controller: _controller,
              onPageChanged: widget.onPageChanged,
              itemBuilder: (context, i) => ScienceDualPaneView(page: pages[i]),
            ),
          ),
          SizedBox(height: scaledSpacing(context, 4)),
          Row(
            children: [
              TextButton(
                onPressed: safeIndex > 0
                    ? () => widget.onPageChanged(safeIndex - 1)
                    : null,
                child: const Text('이전'),
              ),
              const Spacer(),
              TextButton(
                onPressed: safeIndex < pages.length - 1
                    ? () => widget.onPageChanged(safeIndex + 1)
                    : null,
                child: const Text('다음'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
