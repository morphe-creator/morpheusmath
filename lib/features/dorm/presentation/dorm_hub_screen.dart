import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/layout/responsive_layout.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/theme/app_typography.dart';
import 'package:morpheusmath/features/dorm/data/dorm_repository.dart';
import 'package:morpheusmath/features/dorm/presentation/dorm_journal_widgets.dart';
import 'package:morpheusmath/features/main/presentation/main_hub_screen.dart';
import 'package:morpheusmath/features/main/presentation/widgets/hub_tap_object.dart';
import 'package:morpheusmath/features/main/presentation/widgets/lobby_star_claim.dart';

/// Front-view dorm hallway hub — two doors, plaques, first-visit name prompt.
class DormHubScreen extends ConsumerStatefulWidget {
  const DormHubScreen({super.key});

  static const hallwayBg = 'assets/image/intro/dorm_hallway_front.webp';
  static const imageSize = Size(1536, 1024);

  @override
  ConsumerState<DormHubScreen> createState() => _DormHubScreenState();
}

class _DormHubScreenState extends ConsumerState<DormHubScreen> {
  var _namePromptShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeAskName());
  }

  Future<void> _maybeAskName() async {
    if (!mounted || _namePromptShown) return;
    if (ref.read(dormRepositoryProvider).hasOwnerName) return;
    _namePromptShown = true;
    await _showNameDialog(firstTime: true);
  }

  Future<void> _showNameDialog({required bool firstTime}) async {
    final saved = ref.read(dormRepositoryProvider).ownerName ?? '';
    await showDialog<void>(
      context: context,
      barrierDismissible: !firstTime,
      builder: (ctx) => DormOwnerNameDialog(
        initial: saved,
        firstTime: firstTime,
        onSubmit: (name) async {
          final ok = await ref.read(dormRepositoryProvider).setOwnerName(name);
          if (!ok) return false;
          ref.invalidate(dormRepositoryProvider);
          if (ctx.mounted) Navigator.pop(ctx);
          return true;
        },
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _enterMine() async {
    if (!ref.read(dormRepositoryProvider).hasOwnerName) {
      await _showNameDialog(firstTime: true);
      if (!mounted) return;
      if (!ref.read(dormRepositoryProvider).hasOwnerName) return;
    }
    if (!mounted) return;
    context.push(AppRoutes.dormMine);
  }

  @override
  Widget build(BuildContext context) {
    final content = contentSizeOf(context);
    final dorm = ref.watch(dormRepositoryProvider);
    final owner = (dorm.ownerName ?? 'My').trim();
    final mineLine1 = owner.endsWith("'s") || owner.endsWith('’s')
        ? owner
        : "$owner's";

    return Scaffold(
      backgroundColor: DormPalette.wood,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const Positioned(
            left: 0,
            top: 0,
            child: LobbyStarClaim(roomId: LobbyStarRooms.dorm),
          ),
          const Positioned.fill(
            child: Image(
              image: AssetImage(DormHubScreen.hallwayBg),
              fit: BoxFit.cover,
              alignment: Alignment.center,
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final painted = coverDestinationRect(
                viewport: constraints.biggest,
                imageSize: DormHubScreen.imageSize,
              );
              return Stack(
                children: [
                  _DormDoorHotspot(
                    painted: painted,
                    // Door leaf only. The wall plaque sits above this.
                    hitN: const Rect.fromLTRB(0.380, 0.248, 0.470, 0.720),
                    plaqueCenterN: const Offset(0.422, 0.209),
                    line1: mineLine1,
                    line2: 'room',
                    onTap: _enterMine,
                  ),
                  _DormDoorHotspot(
                    painted: painted,
                    hitN: const Rect.fromLTRB(0.616, 0.248, 0.708, 0.720),
                    plaqueCenterN: const Offset(0.663, 0.208),
                    line1: '은설 &',
                    line2: '흑설',
                    onTap: () => context.push(AppRoutes.dormStudy),
                  ),
                ],
              );
            },
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: EdgeInsets.only(
                  left: content.width * 0.012,
                  top: content.height * 0.012,
                ),
                child: DormNavChip(
                  label: '로비',
                  icon: Icons.meeting_room_outlined,
                  onTap: () => context.go(AppRoutes.main),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DormDoorHotspot extends StatelessWidget {
  const _DormDoorHotspot({
    required this.painted,
    required this.hitN,
    required this.plaqueCenterN,
    required this.line1,
    required this.line2,
    required this.onTap,
  });

  static const plateAsset = 'assets/image/intro/nameplate_walnut.webp';
  static const plateAspect = 1304 / 565;
  static const plateWidthN = 0.148;
  // Wood face center, below the hanging rings.
  static const woodCenterFrac = 0.545;

  final Rect painted;
  final Rect hitN;
  final Offset plaqueCenterN;
  final String line1;
  final String line2;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hit = _mapRect(painted, hitN);
    final plateW = painted.width * plateWidthN;
    final plateH = plateW / plateAspect;
    final cx = painted.left + painted.width * plaqueCenterN.dx;
    final cy = painted.top + painted.height * plaqueCenterN.dy;
    final plateLeft = cx - plateW / 2;
    final plateTop = cy - plateH * woodCenterFrac;
    final spoken = '$line1 $line2';
    final ink = const Color(0xFFFFF3C4);
    final nameStyle = TextStyle(
      inherit: false,
      color: ink,
      fontWeight: FontWeight.w800,
      fontSize: plateH * 0.16,
      height: 1.05,
      letterSpacing: 0.4,
      fontFamilyFallback: AppTypography.fontFallback,
      decoration: TextDecoration.none,
      shadows: const [
        Shadow(
          color: Color(0xF21A0C04),
          offset: Offset(0, 1),
          blurRadius: 2,
        ),
      ],
    );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fromRect(
          rect: hit,
          child: HubTapObject(
            haptic: HubHapticKind.medium,
            onTap: onTap,
            child: Semantics(
              button: true,
              label: spoken,
              child: const SizedBox.expand(),
            ),
          ),
        ),
        Positioned(
          left: plateLeft,
          top: plateTop,
          width: plateW,
          height: plateH,
          child: HubTapObject(
            haptic: HubHapticKind.medium,
            onTap: onTap,
            child: Semantics(
              button: true,
              label: spoken,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    plateAsset,
                    fit: BoxFit.fill,
                    filterQuality: FilterQuality.medium,
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      plateW * 0.12,
                      plateH * 0.24,
                      plateW * 0.12,
                      plateH * 0.10,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          line1,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: nameStyle,
                        ),
                        Text(
                          line2,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: nameStyle.copyWith(
                            fontSize: plateH * 0.145,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

Rect _mapRect(Rect painted, Rect normalized) {
  return Rect.fromLTRB(
    painted.left + painted.width * normalized.left,
    painted.top + painted.height * normalized.top,
    painted.left + painted.width * normalized.right,
    painted.top + painted.height * normalized.bottom,
  );
}
