// T-224: 고등 선택과학 v2 템플릿을 lib/templates/node_v2/ 로 옮김. 옛 경로는 다시 내보내기만 해서 같은 클래스를 가리킨다.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/high_sci_v2/template/spec.dart' as old_spec;
import 'package:morpheusmath/features/science/high_sci_v2/template/template.dart' as old_tpl;
import 'package:morpheusmath/templates/node_v2/spec.dart' as new_spec;
import 'package:morpheusmath/templates/node_v2/template.dart' as new_tpl;

void main() {
  test('옛 경로와 새 경로가 같은 타입이다(동작이 바뀌지 않음)', () {
    expect(old_spec.UnitSpec, equals(new_spec.UnitSpec));
    expect(old_spec.VariantRule, equals(new_spec.VariantRule));
    expect(old_tpl.SciFlowScope, equals(new_tpl.SciFlowScope));
  });

  test('옛 파일 7개는 다시 내보내기 한 줄만 남는다(코드가 두 벌로 갈라지지 않게)', () {
    const old = [
      'template/template.dart',
      'template/spec.dart',
      'template/scenes.dart',
      'template/shell_tools.dart',
      'template/flow_scope.dart',
      'common.dart',
      'graph.dart',
    ];
    for (final p in old) {
      final code = File('lib/features/science/high_sci_v2/$p')
          .readAsLinesSync()
          .where((l) => l.trim().isNotEmpty && !l.trim().startsWith('//'))
          .toList();
      expect(code.length, 1, reason: p);
      expect(code.single, startsWith("export 'package:morpheusmath/templates/node_v2/"), reason: p);
    }
  });
}
