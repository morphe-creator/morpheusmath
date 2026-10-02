import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/features/science/presentation/widgets/science_dual_pane_view.dart';

/// 연습 보조: 장면 삽화와 그래프를 탭으로 나눠 본다.
class ScienceAidPane extends StatefulWidget {
  const ScienceAidPane({
    super.key,
    this.sceneAsset,
    this.graphAsset,
  });

  final String? sceneAsset;
  final String? graphAsset;

  @override
  State<ScienceAidPane> createState() => _ScienceAidPaneState();
}

class _ScienceAidPaneState extends State<ScienceAidPane> {
  bool _showGraph = false;

  @override
  void didUpdateWidget(covariant ScienceAidPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sceneAsset != widget.sceneAsset ||
        oldWidget.graphAsset != widget.graphAsset) {
      _showGraph = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scene = widget.sceneAsset;
    final graph = widget.graphAsset;
    if (scene == null && graph == null) {
      return const SizedBox.shrink();
    }
    final both = scene != null && graph != null;
    final String asset;
    if (scene != null && graph != null) {
      asset = _showGraph ? graph : scene;
    } else if (scene != null) {
      asset = scene;
    } else {
      asset = graph!;
    }

    final image = ScienceRefImage(asset: asset);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (both)
          Padding(
            padding: EdgeInsets.only(bottom: scaledSpacing(context, 6)),
            child: Row(
              children: [
                _AidTab(
                  label: '삽화',
                  selected: !_showGraph,
                  onTap: () {
                    if (_showGraph) {
                      HapticFeedback.selectionClick();
                      setState(() => _showGraph = false);
                    }
                  },
                ),
                SizedBox(width: scaledSpacing(context, 8)),
                _AidTab(
                  label: '그래프',
                  selected: _showGraph,
                  onTap: () {
                    if (!_showGraph) {
                      HapticFeedback.selectionClick();
                      setState(() => _showGraph = true);
                    }
                  },
                ),
              ],
            ),
          ),
        Expanded(child: image),
      ],
    );
  }
}

class _AidTab extends StatelessWidget {
  const _AidTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFFE8C37A) : const Color(0x334A3A28),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? const Color(0xFF3A2A16) : const Color(0xE6FFF8E7),
              fontWeight: FontWeight.w800,
              fontSize: scaledFont(context, 12),
            ),
          ),
        ),
      ),
    );
  }
}
