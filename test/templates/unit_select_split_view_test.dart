import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/templates/unit_select/unit_select_split_view.dart';

enum _Course { middle, high }

Widget _app({
  required double width,
  required List<Widget> actions,
  ValueChanged<Object>? onSegment,
  Object segment = _Course.middle,
  List<bool> done = const [true, true, false, false, false, false],
  Future<void> Function()? onOpen,
}) {
  UnitSelectStage stage(String id, bool completed) => UnitSelectStage(
    id: id,
    title: '단계 $id',
    description: '설명',
    icon: Icons.circle_outlined,
    completed: completed,
    statusLabel: completed ? '학습 완료' : '풀이 가능',
    tone: completed ? UnitSelectChipTone.done : UnitSelectChipTone.todo,
    onOpen: (_) async => onOpen?.call(),
  );
  return MaterialApp(
    home: Scaffold(
      body: SizedBox(
        width: width,
        child: UnitSelectSplitView(
          accentColor: const Color(0xFF315F57),
          segments: const [
            UnitSelectSegment(id: _Course.middle, label: '중학교'),
            UnitSelectSegment(id: _Course.high, label: '고등학교'),
          ],
          selectedSegment: segment,
          onSegmentChanged: onSegment,
          actions: actions,
          listTitle: '중학교 기술·가정',
          units: [
            for (var n = 1; n <= 3; n++)
              UnitSelectUnit(
                id: 'U$n',
                number: n,
                title: '단원 $n',
                eyebrow: '$n차시',
                summary: '요약 $n',
                stages: [for (final (i, d) in done.indexed) stage('$n-$i', d)],
              ),
          ],
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('넓은 화면은 단원 목록과 선택 단원 상세를 나란히 보여 준다', (t) async {
    t.view.physicalSize = const Size(1280, 720);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    Object? changed;
    await t.pumpWidget(
      _app(
        width: 1280,
        actions: [const Text('오답노트')],
        onSegment: (id) => changed = id,
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('단원 1'), findsNWidgets(2));
    expect(find.text('요약 1'), findsOneWidget);
    expect(find.text('진행 2 / 6단계'), findsOneWidget);
    expect(find.text('오답노트'), findsOneWidget);
    expect(find.byKey(const ValueKey('unitSelectBackToList')), findsNothing);
    final list = t.getTopLeft(find.byKey(const ValueKey('U1')));
    final detail = t.getTopLeft(find.text('요약 1'));
    expect(detail.dx, greaterThan(list.dx));

    await t.tap(find.byKey(const ValueKey('U3')));
    await t.pumpAndSettle();
    expect(find.text('요약 3'), findsOneWidget);

    // 예전 ChoiceChip 키(ValueKey(enum))와 같은 키로 찾을 수 있다.
    await t.tap(find.byKey(const ValueKey(_Course.high)));
    expect(changed, _Course.high);
    expect(t.takeException(), isNull);
  });

  testWidgets('좁은 화면은 목록에서 상세로 넘어가고 단원 목록으로 돌아온다', (t) async {
    t.view.physicalSize = const Size(400, 820);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    var opened = 0;
    await t.pumpWidget(
      _app(width: 400, actions: const [], onOpen: () async => opened++),
    );
    await t.pumpAndSettle();
    expect(find.text('단원 1'), findsOneWidget);
    expect(find.text('요약 1'), findsNothing);
    expect(find.text('오답노트'), findsNothing);

    await t.tap(find.byKey(const ValueKey('U2')));
    await t.pumpAndSettle();
    expect(find.text('요약 2'), findsOneWidget);
    expect(find.byKey(const ValueKey('U1')), findsNothing);

    await t.tap(find.byKey(const ValueKey('unitSelectStage_2-0')));
    await t.pumpAndSettle();
    expect(opened, 1);

    await t.tap(find.byKey(const ValueKey('unitSelectBackToList')));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('U1')), findsOneWidget);
    expect(find.text('요약 2'), findsNothing);
    expect(t.takeException(), isNull);
  });
}
