import 'package:morpheusmath/features/math_training/domain/geometry_diagram.dart';

/// Firestore용 도형 정보. 문자열·숫자·불리언·문자열 배열만 쓴다(중첩 배열 없음).
class DuelGeometryCodec {
  DuelGeometryCodec._();

  static Map<String, dynamic> encode(GeometryDiagramExtras e) => {
    'kind': e.kind.name,
    'labels': e.labels,
    'markedSides': e.markedSides,
    'markedAngles': e.markedAngles,
    if (e.centerAngle != null) 'centerAngle': e.centerAngle,
    if (e.inscribedAngle != null) 'inscribedAngle': e.inscribedAngle,
    if (e.highlightOption != null) 'highlightOption': e.highlightOption,
    'showHeightLine': e.showHeightLine,
    'role': e.role.name,
  };

  static GeometryDiagramExtras? decode(Map<String, dynamic>? raw) {
    if (raw == null || raw.isEmpty) return null;
    final kindName = raw['kind']?.toString() ?? '';
    GeometryDiagramKind? kind;
    for (final k in GeometryDiagramKind.values) {
      if (k.name == kindName) {
        kind = k;
        break;
      }
    }
    if (kind == null) return null;
    List<String> strings(dynamic v) {
      if (v is! List) return const [];
      return [for (final e in v) e.toString()];
    }

    GeometryDiagramRole role = GeometryDiagramRole.essential;
    for (final r in GeometryDiagramRole.values) {
      if (r.name == raw['role']?.toString()) {
        role = r;
        break;
      }
    }
    return GeometryDiagramExtras(
      kind: kind,
      labels: strings(raw['labels']),
      markedSides: strings(raw['markedSides']),
      markedAngles: strings(raw['markedAngles']),
      centerAngle: (raw['centerAngle'] as num?)?.toInt(),
      inscribedAngle: (raw['inscribedAngle'] as num?)?.toInt(),
      highlightOption: (raw['highlightOption'] as num?)?.toInt(),
      showHeightLine: raw['showHeightLine'] == true,
      role: role,
    );
  }
}
