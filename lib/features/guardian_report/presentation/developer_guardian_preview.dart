import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/guardian_report/presentation/guardian_report_screen.dart';

/// 개발자 보호자 체험 화면들의 라우트 이름. 체험 종료 시 이 이름들을 모두 닫고 로비로 돌아간다.
const String kDeveloperGuardianPreviewRoute = 'developer-guardian-preview';

const Color _ink = Color(0xFF1D3557);
const Color _paper = Color(0xFFF6F3EC);

/// 개발자(관리자 Google 계정) 여부. 체험 진입점과 체험 화면 모두 이 판정을 쓴다.
bool isDeveloperGuardianPreviewAllowed(WidgetRef ref) =>
    AdminConfig.isAdminFromPrefs(ref.read(sharedPreferencesProvider));

/// 체험 중 화면을 모두 닫고 체험을 시작한 개발자 화면(로비)으로 돌아간다.
void exitDeveloperGuardianPreview(BuildContext context) {
  Navigator.of(context).popUntil(
    (route) =>
        route.settings.name != kDeveloperGuardianPreviewRoute || route.isFirst,
  );
}

/// 체험 화면 위에 붙는 「개발자 보호자 체험 중」 배너.
class DeveloperGuardianPreviewBanner extends StatelessWidget {
  const DeveloperGuardianPreviewBanner({super.key, this.note});

  final String? note;

  @override
  Widget build(BuildContext context) {
    return Material(
      key: const ValueKey('dev-guardian-preview-banner'),
      color: const Color(0xFFFFF1C2),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
          child: Row(
            children: [
              const Icon(Icons.visibility_rounded, size: 18, color: _ink),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  note == null
                      ? '개발자 보호자 체험 중 · 계정 역할과 저장된 기록은 바뀌지 않아요'
                      : '개발자 보호자 체험 중 · $note',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              FilledButton.icon(
                key: const ValueKey('dev-guardian-preview-exit'),
                onPressed: () => exitDeveloperGuardianPreview(context),
                style: FilledButton.styleFrom(
                  backgroundColor: _ink,
                  foregroundColor: Colors.white,
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                icon: const Icon(Icons.logout_rounded, size: 16),
                label: const Text(
                  '체험 끝내고 로비로',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

PreferredSizeWidget _previewAppBar(String title) => AppBar(
      backgroundColor: _paper,
      foregroundColor: _ink,
      iconTheme: const IconThemeData(color: _ink),
      titleTextStyle: const TextStyle(
        color: _ink,
        fontSize: 17,
        fontWeight: FontWeight.w800,
      ),
      title: Text(title),
    );

Route<void> _previewRoute(WidgetBuilder builder) => MaterialPageRoute<void>(
      settings: const RouteSettings(name: kDeveloperGuardianPreviewRoute),
      builder: builder,
    );

/// 로비의 개발자 전용 「보호자 체험」 버튼.
class DeveloperGuardianPreviewEntry extends ConsumerWidget {
  const DeveloperGuardianPreviewEntry({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDeveloper = AdminConfig.isAdminFromPrefs(
      ref.watch(sharedPreferencesProvider),
    );
    if (!isDeveloper) return const SizedBox.shrink();
    return FilledButton.icon(
      key: const ValueKey('dev-guardian-preview-entry'),
      onPressed: () => Navigator.of(context).push(
        _previewRoute((_) => const DeveloperGuardianPreviewHubScreen()),
      ),
      style: FilledButton.styleFrom(
        backgroundColor: _ink,
        foregroundColor: Colors.white,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 13),
      ),
      icon: const Icon(Icons.family_restroom_rounded, size: 19),
      label: const Text('보호자 체험'),
    );
  }
}

/// 개발자 보호자 체험 선택 화면: 리포트 체험 / 온보딩·자녀 기기 등록 안내 체험.
class DeveloperGuardianPreviewHubScreen extends ConsumerWidget {
  const DeveloperGuardianPreviewHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allowed = AdminConfig.isAdminFromPrefs(
      ref.watch(sharedPreferencesProvider),
    );
    return Scaffold(
      backgroundColor: _paper,
      appBar: _previewAppBar('개발자 보호자 체험'),
      body: Column(
        children: [
          const DeveloperGuardianPreviewBanner(),
          Expanded(
            child: !allowed
                ? const Center(
                    key: ValueKey('dev-guardian-preview-denied'),
                    child: Text('개발자 계정에서만 볼 수 있어요.'),
                  )
                : SafeArea(
                    top: false,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 860),
                        child: ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            const Text(
                              '부모(보호자) 계정에서 보이는 화면을 개발자 계정 그대로 체험해요.\n'
                              '역할·학년 설정(7일 변경 제한)과 저장된 자녀·숙제 기록은 바뀌지 않아요.',
                              style: TextStyle(
                                color: _ink,
                                fontSize: 13.5,
                                height: 1.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 14),
                            _PreviewChoiceCard(
                              key: const ValueKey('dev-guardian-preview-report'),
                              icon: Icons.insights_rounded,
                              title: '보호자 리포트 바로 체험',
                              body:
                                  '보호자 학습 분석 리포트를 체험용 샘플 자녀(초4·중1)로 열어요. '
                                  '6과목 육각형 레이더, 진단·습관, 최근학습·숙제 추천까지 볼 수 있고, '
                                  '이미 등록한 자녀가 있으면 위쪽 자녀 버튼으로 함께 전환해 볼 수 있어요.',
                              onTap: () => Navigator.of(context).push(
                                _previewRoute(
                                  (_) => const GuardianReportScreen
                                      .developerPreview(),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            _PreviewChoiceCard(
                              key: const ValueKey(
                                'dev-guardian-preview-onboarding',
                              ),
                              icon: Icons.phonelink_setup_rounded,
                              title: '보호자 온보딩 · 자녀 기기 등록 안내 체험',
                              body:
                                  '앱을 처음 열었을 때 학습자인지 보호자인지 고르는 단계부터, '
                                  '보호자가 자녀 기기에 앱을 설치하고 아이디코드로 자녀를 등록하는 안내까지 차례로 봐요.',
                              onTap: () => Navigator.of(context).push(
                                _previewRoute(
                                  (_) =>
                                      const DeveloperGuardianOnboardingPreview(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _PreviewChoiceCard extends StatelessWidget {
  const _PreviewChoiceCard({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2DDD0)),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: const Color(0xFFE8EEF7),
                child: Icon(icon, color: _ink),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: _ink,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      body,
                      style: const TextStyle(
                        color: Color(0xFF475569),
                        fontSize: 12.5,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: _ink),
            ],
          ),
        ),
      ),
    );
  }
}

/// 보호자 온보딩·자녀 기기 등록 안내 체험(저장 없음).
class DeveloperGuardianOnboardingPreview extends StatefulWidget {
  const DeveloperGuardianOnboardingPreview({super.key});

  @override
  State<DeveloperGuardianOnboardingPreview> createState() =>
      _DeveloperGuardianOnboardingPreviewState();
}

enum _OnboardStep { roleChoice, guardianGuide, learnerNote, reportLanding }

class _DeveloperGuardianOnboardingPreviewState
    extends State<DeveloperGuardianOnboardingPreview> {
  _OnboardStep _step = _OnboardStep.roleChoice;

  static const _guideSteps = <(IconData, String, String)>[
    (
      Icons.download_rounded,
      '1. 자녀 기기에 모페스쿨 설치',
      '자녀가 쓸 휴대폰·태블릿에서 Play 스토어 또는 App Store로 모페스쿨을 설치하고 앱을 열어요.',
    ),
    (
      Icons.school_rounded,
      '2. 자녀 기기에서 학습자로 시작',
      '처음 시작할 때 「학습자」를 고르고, 자녀의 학년에 맞춰 프로필을 만들어요.',
    ),
    (
      Icons.badge_rounded,
      '3. 자녀의 모페스쿨 아이디코드 확인',
      '자녀 기기에서 프로필(내 학습 기록)을 열면 모페스쿨 아이디코드가 보여요. 이 코드를 보호자 기기에 입력해요.',
    ),
    (
      Icons.person_add_alt_1_rounded,
      '4. 보호자 기기에서 자녀 추가',
      '보호자 계정은 앱을 켜면 보호자 학습 분석 리포트로 바로 들어가요. 「자녀 추가」를 누르고 자녀 이름·학년·아이디코드를 입력하면 연동돼요.',
    ),
    (
      Icons.insights_rounded,
      '5. 아이 성장 확인',
      '연동한 자녀의 6과목 진도율·정답률·종합 완성도, 최근 학습, 맞춤 추천 숙제를 보호자 리포트에서 볼 수 있어요.',
    ),
  ];

  void _go(_OnboardStep s) => setState(() => _step = s);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _paper,
      appBar: _previewAppBar('보호자 온보딩 체험'),
      body: Column(
        children: [
          const DeveloperGuardianPreviewBanner(
            note: '온보딩 안내는 체험용이며 역할은 저장되지 않아요',
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 820),
                  child: switch (_step) {
                    _OnboardStep.roleChoice => _buildRoleChoice(),
                    _OnboardStep.guardianGuide => _buildGuide(),
                    _OnboardStep.learnerNote => _buildLearnerNote(),
                    _OnboardStep.reportLanding => _buildLanding(),
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleChoice() {
    return ListView(
      key: const ValueKey('dev-guardian-onboard-role'),
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          '인트로 문을 연 다음 단계',
          style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        const Text(
          '누가 모페스쿨을 사용하나요?',
          style: TextStyle(
            color: _ink,
            fontSize: 20,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, c) {
            final cards = [
              _RoleCard(
                key: const ValueKey('dev-guardian-onboard-learner'),
                icon: Icons.menu_book_rounded,
                title: '학습자',
                body: '학생이 직접 공부해요. 학년에 맞춰 학습소와 진단을 이용해요.',
                onTap: () => _go(_OnboardStep.learnerNote),
              ),
              _RoleCard(
                key: const ValueKey('dev-guardian-onboard-guardian'),
                icon: Icons.family_restroom_rounded,
                title: '보호자',
                body: '부모님이 자녀의 학습 성장과 리포트를 확인해요.',
                onTap: () => _go(_OnboardStep.guardianGuide),
              ),
            ];
            if (c.maxWidth >= 560) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: cards[0]),
                  const SizedBox(width: 12),
                  Expanded(child: cards[1]),
                ],
              );
            }
            return Column(
              children: [cards[0], const SizedBox(height: 12), cards[1]],
            );
          },
        ),
      ],
    );
  }

  Widget _buildLearnerNote() {
    return ListView(
      key: const ValueKey('dev-guardian-onboard-learner-note'),
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          '학습자를 골랐을 때',
          style: TextStyle(
            color: _ink,
            fontSize: 19,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          '학습자는 평소처럼 학년을 정하고 로비에서 학습을 시작해요. '
          '보호자 체험을 계속하려면 처음으로 돌아가 「보호자」를 골라 보세요.',
          style: TextStyle(color: _ink, height: 1.5),
        ),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            key: const ValueKey('dev-guardian-onboard-back'),
            onPressed: () => _go(_OnboardStep.roleChoice),
            style: OutlinedButton.styleFrom(foregroundColor: _ink),
            icon: const Icon(Icons.arrow_back_rounded),
            label: const Text('처음으로'),
          ),
        ),
      ],
    );
  }

  Widget _buildGuide() {
    return ListView(
      key: const ValueKey('dev-guardian-onboard-guide'),
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          '보호자 시작 안내 · 자녀 기기 설치와 등록',
          style: TextStyle(
            color: _ink,
            fontSize: 19,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 12),
        for (final g in _guideSteps)
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2DDD0)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(g.$1, color: _ink),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        g.$2,
                        style: const TextStyle(
                          color: _ink,
                          fontWeight: FontWeight.w800,
                          fontSize: 14.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        g.$3,
                        style: const TextStyle(
                          color: Color(0xFF475569),
                          height: 1.45,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: () => _go(_OnboardStep.roleChoice),
              style: OutlinedButton.styleFrom(foregroundColor: _ink),
              icon: const Icon(Icons.arrow_back_rounded),
              label: const Text('처음으로'),
            ),
            FilledButton.icon(
              key: const ValueKey('dev-guardian-onboard-next'),
              onPressed: () => _go(_OnboardStep.reportLanding),
              style: FilledButton.styleFrom(
                backgroundColor: _ink,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.arrow_forward_rounded),
              label: const Text('보호자 계정으로 시작했을 때 보기'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLanding() {
    return ListView(
      key: const ValueKey('dev-guardian-onboard-landing'),
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          '보호자로 설정한 계정이 앱을 켜면',
          style: TextStyle(
            color: _ink,
            fontSize: 19,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          '새 페이지 없이 기존 보호자 학습 분석 리포트로 바로 들어가요. '
          '리포트 안의 「로비로 이동」으로 로비에 갈 수 있고, 연동한 자녀가 아직 없으면 「자녀 추가」로 빠르게 등록해요.\n'
          '아래 버튼은 체험용 리포트를 열어요. 체험 중에는 자녀 추가가 저장되지 않아요.',
          style: TextStyle(color: _ink, height: 1.5),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: () => _go(_OnboardStep.guardianGuide),
              style: OutlinedButton.styleFrom(foregroundColor: _ink),
              icon: const Icon(Icons.arrow_back_rounded),
              label: const Text('안내 다시 보기'),
            ),
            FilledButton.icon(
              key: const ValueKey('dev-guardian-onboard-open-report'),
              onPressed: () => Navigator.of(context).push(
                _previewRoute(
                  (_) => const GuardianReportScreen.developerPreview(),
                ),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: _ink,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.insights_rounded),
              label: const Text('보호자 리포트 체험 열기'),
            ),
          ],
        ),
      ],
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFD6CFBE), width: 1.4),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 34, color: _ink),
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(
                  color: _ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                body,
                style: const TextStyle(
                  color: Color(0xFF475569),
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
