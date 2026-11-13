import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/features/social/data/social_integrated1_catalog.dart';
import 'package:morpheusmath/features/social/data/social_integrated2_catalog.dart';
import 'package:morpheusmath/features/social/presentation/social_integrated_notes_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const sizes = [Size(320, 568), Size(360, 640)];
  final units = [...socialIntegrated1Units, ...socialIntegrated2Units];

  for (final size in sizes) {
    testWidgets(
      '개념 정리 상단은 ${size.width.toInt()}x${size.height.toInt()}에서 넘치지 않는다',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final overflowed = <String>[];
        for (final unit in units) {
          final router = GoRouter(
            initialLocation: '/notes',
            routes: [
              GoRoute(
                path: '/notes',
                builder: (_, _) => SocialIntegratedNotesScreen(unitId: unit.id),
              ),
            ],
          );
          await tester.pumpWidget(MaterialApp.router(routerConfig: router));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 50));
          final error = tester.takeException();
          if (error != null) overflowed.add('${unit.id}: $error');
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump();
        }
        expect(overflowed, isEmpty, reason: overflowed.join('\n'));
      },
    );
  }
}
