import 'package:morpheusmath/features/social/presentation/elective_classroom.dart';
import 'package:morpheusmath/features/social/middle/presentation/mid_social_course_screen.dart';
import 'package:morpheusmath/features/science/physics1_preview/physics22_classroom.dart';
import 'package:flutter/material.dart';
import 'package:morpheusmath/features/science/chemistry22/chemistry22_classroom.dart';
import 'package:morpheusmath/features/science/biology_v7/biology_v7_classroom.dart';
import 'package:morpheusmath/features/science/earth22_general/earth22_classroom.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/science/high_integrated/presentation/science_txt_classroom.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/app/mid_sci_v2_home_screen.dart';
import 'package:morpheusmath/features/science/mid_sci_v2/quiz_bank.dart'
    show sciUnitsOfGrade;
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_hollong.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_widgets.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_classroom.dart';

enum SubjectLabKind {
  science('과학', Icons.science_outlined),
  social('사회', Icons.public_outlined);

  const SubjectLabKind(this.label, this.icon);
  final String label;
  final IconData icon;
}

typedef _Group = ({String tag, Color color, List<String> courses});
const _middleTag = '중등';
const _middleColor = Color(0xFF1F4E5F);
const _commonTag = '고등 공통';
const _commonColor = Color(0xFF2B3A67);
const _generalTag = '고등 일반 선택';
const _generalColor = Color(0xFF1E4D8C);
const _careerTag = '고등 진로 선택';
const _careerColor = Color(0xFF5A2E6E);
const _crossTag = '고등 융합 선택';
const _crossColor = Color(0xFF783A32);
const _previousTag = '이전 교육과정';
const _previousColor = Color(0xFF496052);

const _scienceGroups = <_Group>[
  (tag: _middleTag, color: _middleColor, courses: ['중1 과학', '중2 과학', '중3 과학']),
  (tag: _commonTag, color: _commonColor, courses: ['통합과학1', '통합과학2']),
  (
    tag: _generalTag,
    color: _generalColor,
    courses: ['물리학', '화학', '생명과학', '지구과학'],
  ),
  (
    tag: _careerTag,
    color: _careerColor,
    courses: [
      '역학과 에너지',
      '전자기와 양자',
      '물질과 에너지',
      '화학 반응의 세계',
      '세포와 물질대사',
      '생물의 유전',
      '지구시스템과학',
      '행성우주과학',
    ],
  ),
  (
    tag: _crossTag,
    color: _crossColor,
    courses: ['과학의 역사와 문화', '기후변화와 환경생태', '융합과학 탐구'],
  ),
];

const _socialGroups = <_Group>[
  (tag: _middleTag, color: _middleColor, courses: ['중1 사회', '중2 사회', '중3 사회']),
  (tag: _commonTag, color: _commonColor, courses: ['통합사회1', '통합사회2']),
  (
    tag: _generalTag,
    color: _generalColor,
    courses: ['세계시민과 지리', '세계사', '사회와 문화', '현대사회와 윤리'],
  ),
  (
    tag: _careerTag,
    color: _careerColor,
    courses: [
      '한국지리 탐구',
      '도시의 미래 탐구',
      '동아시아 역사 기행',
      '정치',
      '법과 사회',
      '경제',
      '윤리와 사상',
      '인문학과 윤리',
      '국제 관계의 이해',
    ],
  ),
  (
    tag: _crossTag,
    color: _crossColor,
    courses: [
      '여행지리',
      '역사로 탐구하는 현대 세계',
      '사회문제 탐구',
      '금융과 경제생활',
      '윤리문제 탐구',
      '기후변화와 지속가능한 세계',
    ],
  ),
];

/// 신규 교과 목록에서 연결된 수업을 열고 이전 학습소는 그대로 둔다.
class SubjectLabEntryScreen extends StatefulWidget {
  const SubjectLabEntryScreen({super.key, required this.kind});
  final SubjectLabKind kind;

  @override
  State<SubjectLabEntryScreen> createState() => _SubjectLabEntryScreenState();
}

class _SubjectLabEntryScreenState extends State<SubjectLabEntryScreen> {
  final _courses = ScrollController();

  @override
  void dispose() {
    _courses.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final kind = widget.kind;
    final groups = kind == SubjectLabKind.science
        ? _scienceGroups
        : _socialGroups;
    return ElemPageScaffold(
      title: '중고등 ${kind.label}학습소',
      showLeftScale: false,
      showRightScale: false,
      body: LayoutBuilder(
        builder: (context, box) {
          final wide = box.maxWidth >= 640;
          final largeText = MediaQuery.textScalerOf(context).scale(1) > 1.20;
          final compact = box.maxWidth < 950 || box.maxHeight < 420;
          final double gap = compact ? 8 : 12;
          final guide = _SubjectGuide(kind: kind, compact: compact);
          final grid = Scrollbar(
            thumbVisibility: true,
            controller: _courses,
            child: CustomScrollView(
              key: ValueKey('subject-lab-scroll-${kind.name}'),
              controller: _courses,
              primary: false,
              slivers: [
                if (!wide)
                  SliverPadding(
                    padding: EdgeInsets.only(bottom: gap),
                    sliver: SliverToBoxAdapter(child: guide),
                  ),
                for (final group in groups) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.only(top: gap, bottom: gap),
                      child: Text(
                        group.tag,
                        style: TextStyle(
                          color: group.color,
                          fontSize: compact ? 14 : 17,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.only(right: gap, bottom: gap),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: wide
                            ? 3
                            : box.maxWidth >= 340
                            ? 2
                            : 1,
                        crossAxisSpacing: gap,
                        mainAxisSpacing: gap,
                        mainAxisExtent:
                            (compact ? 130.0 : 162.0) + (largeText ? 28.0 : 0),
                      ),
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final title = group.courses[index];
                        final socialTerm = kind == SubjectLabKind.social
                            ? switch (title) {
                                '통합사회1' => 1,
                                '통합사회2' => 2,
                                _ => null,
                              }
                            : null;
                        final midScienceGrade = kind == SubjectLabKind.science
                            ? switch (title) {
                                '중1 과학' => 1,
                                '중2 과학' => 2,
                                '중3 과학' => 3,
                                _ => null,
                              }
                            : null;
                        final midSocialGrade = kind == SubjectLabKind.social
                            ? switch (title) {
                                '중1 사회' => 1,
                                '중2 사회' => 2,
                                '중3 사회' => 3,
                                _ => null,
                              }
                            : null;
                        final courseRoute = kind == SubjectLabKind.social
                            ? midSocialGrade != null
                                  ? MidSocialCourseScreen(
                                      initialCourse: midSocialGrade == 1
                                          ? 1
                                          : 2,
                                      entryGrade: midSocialGrade,
                                    )
                                  : isSocialElectiveAvailable(title)
                                  ? SocialElectiveClassroom(course: title)
                                  : null
                            : switch (title) {
                                _ when midScienceGrade != null =>
                                  MidSciV2HomeScreen(
                                    initialGrade: midScienceGrade,
                                    fixedGrade: true,
                                  ),
                                '통합과학1' => const ScienceTxtClassroom(
                                  grade: 1,
                                  fixedGrade: true,
                                ),
                                '통합과학2' => const ScienceTxtClassroom(
                                  grade: 2,
                                  fixedGrade: true,
                                ),
                                '화학' => const Chemistry22Classroom(),
                                '생명과학' => const BiologyV7Classroom(),
                                '지구과학' => const Earth22Classroom(),
                                '지구시스템과학' => const Physics22Classroom.earthSystemScience(),
                                '행성우주과학' => const Physics22Classroom.planetSpace(),
                                '물리학' => const Physics22Classroom(),
                                  '전자기와 양자' => const Physics22Classroom(electromagnetismPreview: true),
                                  '물질과 에너지' => const Physics22Classroom.matterEnergy(),
                                  '화학 반응의 세계' => const Physics22Classroom(reactionWorldPreview: true),
                                  '세포와 물질대사' => const Physics22Classroom.cellMetabolism(),
                                  '생물의 유전' => const Physics22Classroom.biologicalInheritance(),
                                '역학과 에너지' => const EyClassroom(),
                                '과학의 역사와 문화' =>
                                  const Physics22Classroom.scienceHistoryCulture(),
                                '기후변화와 환경생태' =>
                                  const Physics22Classroom.climateEcology(),
                                '융합과학 탐구' =>
                                  const Physics22Classroom.fusionScienceInquiry(),
                                _ => null,
                              };
                        return _ComingSoonCard(
                          key: ValueKey(
                            'subject-lab-${kind.name}-${group.courses[index]}',
                          ),
                          title: group.courses[index],
                          icon: kind.icon,
                          accent: group.color,
                          tint: group.tag == _middleTag
                              ? null
                              : const Color(0xFFF1EFF8),
                          compact: compact,
                          readyLabel: switch (title) {
                            _ when midScienceGrade != null =>
                              '${sciUnitsOfGrade(midScienceGrade).length}단원 학습',
                            '통합과학1' => '25단원 학습',
                            '통합과학2' => '19단원 학습',
                            _ when midSocialGrade != null => '사회①·② 선택',
                            '통합사회1' => '12단원 학습',
                            '통합사회2' => '17단원 학습',
                            '화학' => '15차시 학습',
                            '생명과학' => '30차시 학습',
                            '지구과학' => '16차시 학습',
                            '지구시스템과학' => '15차시 학습',
                            '행성우주과학' => '15차시 학습',
                            '과학의 역사와 문화' => '17차시 학습',
                            '기후변화와 환경생태' => '15차시 학습',
                            '융합과학 탐구' => '15차시 학습',
                            socialWorldCitizensGeographyCourse => '13차시 학습',
                            '물리학' => '단원 선택',
                            '전자기와 양자' => '2022 개정 진로 선택',
                              '물질과 에너지' => '14차시 학습',
                            '윤리와 사상' => '2022 개정 진로 선택',
                            '인문학과 윤리' => '12단원 학습',
                            socialInternationalRelationsCourse => '12단원 학습',
                            socialTravelGeographyCourse => '12단원 학습',
                            socialModernWorldHistoryCourse => '14단원 학습',
                            socialProblemInquiryCourse => '12단원 학습',
                            socialFinanceEconomyCourse => '12단원 학습',
                            socialEthicsInquiryCourse => '13단원 학습',
                            socialClimateSustainabilityCourse => '12단원 학습',
                            socialModernSocietyEthicsCourse => '17단원 학습',
                            socialLawPreviewCourse => '1~13차시 미리보기',
                            '정치' => '16차시 학습',
                            '화학 반응의 세계' => '14차시 학습',
                            '세포와 물질대사' => '18차시 학습',
                            '생물의 유전' => '17차시 학습',
                            '한국지리 탐구' => '15차시 학습',
                            '도시의 미래 탐구' => '12차시 학습',
                            '역학과 에너지' => '21차시 학습',
                            _ =>
                              socialElectiveCourses.containsKey(title) &&
                                      kind == SubjectLabKind.social
                                  ? '${socialElectiveCourses[title]!.$2}단원 학습'
                                  : '1차시 학습',
                          },
                          onOpen: socialTerm != null
                              ? () => context.push(
                                  Uri(
                                    path: AppRoutes.socialIntegratedNew,
                                    queryParameters: {'term': '$socialTerm'},
                                  ).toString(),
                                )
                              : courseRoute != null
                              ? () => Navigator.of(context).push<void>(
                                  MaterialPageRoute<void>(
                                    builder: (_) => courseRoute,
                                  ),
                                )
                              : null,
                        );
                      }, childCount: group.courses.length),
                    ),
                  ),
                ],
              ],
            ),
          );
          return Padding(
            padding: const EdgeInsets.all(4),
            child: wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 5,
                        child: SingleChildScrollView(
                          primary: false,
                          child: guide,
                        ),
                      ),
                      SizedBox(width: gap),
                      Expanded(flex: 7, child: grid),
                    ],
                  )
                : grid,
          );
        },
      ),
    );
  }
}

class _SubjectGuide extends StatelessWidget {
  const _SubjectGuide({required this.kind, required this.compact});
  final SubjectLabKind kind;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ElemHollongAvatar(size: compact ? 52 : 72),
        const SizedBox(width: 8),
        Expanded(
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: EyChrome.teacherBubble,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
                bottomLeft: Radius.circular(4),
                bottomRight: Radius.circular(16),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '호롱',
                    style: TextStyle(
                      color: EyChrome.teacherName,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    kind == SubjectLabKind.science
                        ? '배우고 싶은 ${kind.label} 과목을 골라 보세요. 아래로 내려 더 많은 과목을 볼 수 있어요.'
                        : '새 ${kind.label} 수업을 준비 중이에요. 아래로 내려 더 많은 과목을 볼 수 있어요.',
                    style: TextStyle(
                      color: EyChrome.teacherInk,
                      fontSize: compact ? 14 : 16,
                      height: 1.35,
                      fontWeight: FontWeight.w700,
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

class _ComingSoonCard extends StatelessWidget {
  const _ComingSoonCard({
    super.key,
    required this.title,
    required this.icon,
    required this.accent,
    required this.compact,
    this.tint,
    this.onOpen,
    this.readyLabel = '1차시 학습',
  });
  final String title;
  final IconData icon;
  final Color accent;
  final Color? tint;
  final VoidCallback? onOpen;
  final String readyLabel;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final ready = onOpen != null;
    final status = ready ? readyLabel : '준비 중';
    final card = Semantics(
      container: true,
      label: '$title, $status',
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tint ?? EyChrome.paperCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: EyChrome.line),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 7, 8, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  height: 5,
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(
                        width: compact ? 110 : 142,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: compact ? 31 : 43,
                              height: compact ? 31 : 43,
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: .10),
                                border: Border.all(color: accent, width: 1.5),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                icon,
                                size: compact ? 17 : 23,
                                color: accent,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              title,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: EyChrome.ink,
                                fontSize: compact ? 16 : 19,
                                fontWeight: FontWeight.w900,
                                height: 1.15,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Text(
                  status,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: EyChrome.inkSoft,
                    fontSize: compact ? 12 : 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return ready
        ? InkWell(
            onTap: onOpen,
            borderRadius: BorderRadius.circular(16),
            child: card,
          )
        : card;
  }
}
