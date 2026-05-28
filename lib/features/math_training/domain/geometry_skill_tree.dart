import 'package:morpheusmath/l10n/app_localizations.dart';

/// 도형 스킬트리 가로 분기 (점 · 선 · 면)
enum GeometrySkillBranch {
  point,
  line,
  plane,
}

class GeometrySkillTreeSection {
  const GeometrySkillTreeSection({
    required this.branch,
    required this.levelIds,
  });

  final GeometrySkillBranch branch;
  final List<String> levelIds;
}

extension GeometrySkillBranchL10n on GeometrySkillBranch {
  String label(AppLocalizations l10n) => switch (this) {
        GeometrySkillBranch.point => l10n.geometryBranchPoint,
        GeometrySkillBranch.line => l10n.geometryBranchLine,
        GeometrySkillBranch.plane => l10n.geometryBranchPlane,
      };
}

/// 점 → 선 → 면 순으로 가로 트리 연결
const geometrySkillTreeSections = [
  GeometrySkillTreeSection(
    branch: GeometrySkillBranch.point,
    levelIds: ['M-GEO-04', 'M-GEO-02'],
  ),
  GeometrySkillTreeSection(
    branch: GeometrySkillBranch.line,
    levelIds: ['M-GEO-01', 'M-GEO-03', 'M-GEO-05'],
  ),
  GeometrySkillTreeSection(
    branch: GeometrySkillBranch.plane,
    levelIds: ['M-GEO-06'],
  ),
];
