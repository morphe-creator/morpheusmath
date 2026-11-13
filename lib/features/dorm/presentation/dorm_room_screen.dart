import 'package:flutter/material.dart';
import 'package:morpheusmath/features/dorm/presentation/dorm_mine_screen.dart';

/// Legacy `/lobby/dorm/room` path. Same personal room — no character sprites.
class DormRoomScreen extends StatelessWidget {
  const DormRoomScreen({super.key});

  @override
  Widget build(BuildContext context) => const DormMineScreen();
}
