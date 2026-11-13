import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/science/data/physics_curriculum_practice.dart';
import 'package:morpheusmath/features/science/data/physics_forest.dart';
import 'package:morpheusmath/features/science/domain/science_statement.dart';
import 'package:morpheusmath/features/science/presentation/science_statement_screen.dart';
import 'package:morpheusmath/features/science/presentation/science_topic_screen.dart';

void main() {
  test('중1도 단계 탭을 쓰고 기존 심화 레벨과 은행을 유지한다', () {
    expect(scienceLevelUsesStageTabs('P-TH-01-T'), isTrue);
    expect(scienceLevelUsesStageTabs('IS2-CD-01-T'), isTrue);
    expect(PhysicsForest.byId('P-ME-C1-06-A'), isNotNull);
    expect(PhysicsForest.byId('P-ME-C1-07-A'), isNotNull);
    expect(
      PhysicsCurriculumPractice.forLevelId('P-ME-C1-06-A'),
      hasLength(greaterThanOrEqualTo(3)),
    );
    expect(
      PhysicsCurriculumPractice.forLevelId('P-ME-C1-07-A'),
      hasLength(greaterThanOrEqualTo(3)),
    );
  });

  test('O/X 출처 기준은 FG, PT, ST의 실제 id 목록과 항목을 구분한다', () {
    const statements = [
      ScienceStatement(
        id: 'ST-001',
        topicId: 'TOPIC',
        figureId: 'FG-01',
        problemTypeId: 'PT-01',
        text: '첫 문장',
        isTrue: true,
        correction: '',
        reason: '이유',
        difficulty: '쉬움',
      ),
      ScienceStatement(
        id: 'ST-002',
        topicId: 'TOPIC',
        figureId: 'FG-02',
        problemTypeId: 'PT-01',
        text: '둘째 문장',
        isTrue: false,
        correction: '바른 문장',
        reason: '이유',
        difficulty: '보통',
      ),
    ];

    expect(
      scienceStatementSourceIds(
        statements,
        ScienceStatementSource.figure,
      ),
      ['FG-01', 'FG-02'],
    );
    expect(
      scienceStatementSourceIds(
        statements,
        ScienceStatementSource.problemType,
      ),
      ['PT-01'],
    );
    expect(
      scienceStatementSourceIds(
        statements,
        ScienceStatementSource.statement,
      ),
      ['ST-001', 'ST-002'],
    );
    expect(
      statements
          .where(
            (statement) => scienceStatementMatchesSource(
              statement,
              ScienceStatementSource.figure,
              'FG-02',
            ),
          )
          .map((statement) => statement.id),
      ['ST-002'],
    );
    expect(
      statements
          .where(
            (statement) => scienceStatementMatchesSource(
              statement,
              ScienceStatementSource.statement,
              'ST-001',
            ),
          )
          .map((statement) => statement.id),
      ['ST-001'],
    );
  });
}
