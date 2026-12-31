import 'advanced/h1_counting_advanced.dart';
import 'advanced/h1_set_hard_addon.dart';
import 'advanced/h1_prop_hard_addon.dart';
import 'advanced/h1_fn_hard_addon.dart';
import 'advanced/h3_comb_advanced.dart';
import 'advanced/h3_comb_hard_addon.dart';
import 'advanced/h1_line_hard_addon.dart';
import 'advanced/h1_circle_movement_hard_addon.dart';
import 'advanced/h2_explog_hard_addon.dart';
import 'advanced/h1_equation_advanced.dart';
import 'advanced/h2_seq_hard_addon.dart';
import 'advanced/h2_limit_hard_addon.dart';
import 'advanced/h2_trig_hard_addon.dart';
import 'advanced/h1_polynomial_advanced.dart';
import '../domain/elem_advanced.dart';
import '../domain/elem_advanced_study.dart';
import '../domain/elem_concept_ox.dart';
import '../domain/elem_course.dart';
import 'ox/adv_type_ox_h1.dart';

/// Explicitly audited types. A title alone is not proof of generation order.
abstract final class ElemAdvancedStudyCatalog {
  static List<ElemAdvancedTypePlan>? plans(
    String unitId,
    ElemAdvancedStep step,
  ) =>
      attachHighSchoolAdvTypeOx(unitId, step, _plans(unitId, step));

  static List<ElemAdvancedTypePlan>? _plans(
    String unitId,
    ElemAdvancedStep step,
  ) {
    final level = step.level.number;
    final pages = step.guideScreens;
    switch (unitId) {
      case 'h1-counting':
        return h1CountingStudyPlans(step);
      case 'h1-set':
        if (level < 2 || level > 4) return null;
        if (pages.length != 3) return null;
        final added = switch (level) {
          2 => <ElemAdvancedTypePlan>[
              ElemAdvancedTypePlan([3], h1SetHardGuide02, coaching: h1SetCoach02),
              ElemAdvancedTypePlan([4], h1SetHardGuide03, coaching: h1SetCoach03),
              ElemAdvancedTypePlan([5], h1SetHardGuide06, coaching: h1SetCoach06),
          ],
          3 => <ElemAdvancedTypePlan>[
              ElemAdvancedTypePlan([3], h1SetHardGuide01, coaching: h1SetCoach01),
              ElemAdvancedTypePlan([4], h1SetHardGuide04, coaching: h1SetCoach04),
              ElemAdvancedTypePlan([5], h1SetHardGuide05, coaching: h1SetCoach05),
          ],
          4 => <ElemAdvancedTypePlan>[
              ElemAdvancedTypePlan([3], h1SetHardGuide07, coaching: h1SetCoach07),
          ],
          _ => const <ElemAdvancedTypePlan>[],
        };
        if (step.typeTitles.length != 3 + added.length) return null;
        return [
          for (var i = 0; i < 3; i++)
            ElemAdvancedTypePlan([i], [
              ElemScreen(
                title: pages[i].title,
                lines: pages[i].lines,
                figure: pages[i].figure,
                figures: pages[i].figures,
                figureOpen: pages[i].figureOpen,
                check: pages[i].check,
              ),
            ]),
          ...added,
        ];
      case 'h1-prop':
        if (level != 3) return null;
        if (pages.length != 3) return null;
        final added = switch (level) {
          3 => <ElemAdvancedTypePlan>[
              ElemAdvancedTypePlan([3], h1PropHardGuide09, coaching: h1PropCoach09),
              ElemAdvancedTypePlan([4], h1PropHardGuide10, coaching: h1PropCoach10),
              ElemAdvancedTypePlan([5], h1PropHardGuide11, coaching: h1PropCoach11),
              ElemAdvancedTypePlan([6], h1PropHardGuide15, coaching: h1PropCoach15),
          ],
          _ => const <ElemAdvancedTypePlan>[],
        };
        if (step.typeTitles.length != 3 + added.length) return null;
        return [
          for (var i = 0; i < 3; i++)
            ElemAdvancedTypePlan([i], [
              ElemScreen(
                title: pages[i].title,
                lines: pages[i].lines,
                figure: pages[i].figure,
                figures: pages[i].figures,
                figureOpen: pages[i].figureOpen,
                check: pages[i].check,
              ),
            ]),
          ...added,
        ];
      case 'h1-fn':
        if (level < 2 || level > 4) return null;
        if (pages.length != 3) return null;
        final added = switch (level) {
          2 => <ElemAdvancedTypePlan>[
              ElemAdvancedTypePlan([3], h1FnHardGuide04, coaching: h1FnCoach04),
              ElemAdvancedTypePlan([4], h1FnHardGuide08, coaching: h1FnCoach08),
              ElemAdvancedTypePlan([5], h1FnHardGuide12, coaching: h1FnCoach12),
              ElemAdvancedTypePlan([6], h1FnHardGuide13, coaching: h1FnCoach13),
          ],
          3 => <ElemAdvancedTypePlan>[
              ElemAdvancedTypePlan([3], h1FnHardGuide05, coaching: h1FnCoach05),
              ElemAdvancedTypePlan([4], h1FnHardGuide06, coaching: h1FnCoach06),
              ElemAdvancedTypePlan([5], h1FnHardGuide10, coaching: h1FnCoach10),
              ElemAdvancedTypePlan([6], h1FnHardGuide14, coaching: h1FnCoach14),
          ],
          4 => <ElemAdvancedTypePlan>[
              ElemAdvancedTypePlan([3], h1FnHardGuide02, coaching: h1FnCoach02),
              ElemAdvancedTypePlan([4], h1FnHardGuide03, coaching: h1FnCoach03),
          ],
          _ => const <ElemAdvancedTypePlan>[],
        };
        if (step.typeTitles.length != 3 + added.length) return null;
        return [
          for (var i = 0; i < 3; i++)
            ElemAdvancedTypePlan([i], [
              ElemScreen(
                title: pages[i].title,
                lines: pages[i].lines,
                figure: pages[i].figure,
                figures: pages[i].figures,
                figureOpen: pages[i].figureOpen,
                check: pages[i].check,
              ),
            ]),
          ...added,
        ];
      case 'h1-line':
        if(pages.length != 3) return null;
        return [
          for(var i=0;i<3;i++) ElemAdvancedTypePlan([i],[pages[i]]),
          ...switch(level){
            2=>const [ElemAdvancedTypePlan([3],[],coaching:h1LineCoach03),ElemAdvancedTypePlan([4],[],coaching:h1LineCoach05),ElemAdvancedTypePlan([5],[],coaching:h1LineCoach08)],
            3=>const [ElemAdvancedTypePlan([3],[],coaching:h1LineCoach07)],
            4=>const [ElemAdvancedTypePlan([3],[],coaching:h1LineCoach01),ElemAdvancedTypePlan([4],[],coaching:h1LineCoach04),ElemAdvancedTypePlan([5],[],coaching:h1LineCoach06)],
            _=>const <ElemAdvancedTypePlan>[],
          },
        ];
      case 'h1-circle':
        if(pages.length != 3) return null;
        return [
          for(var i=0;i<3;i++) ElemAdvancedTypePlan([i],[pages[i]]),
          ...switch(level){
            2=>const [ElemAdvancedTypePlan([3],[],coaching:h1CircleCoach09),ElemAdvancedTypePlan([4],[],coaching:h1CircleCoach11)],
            3=>const [ElemAdvancedTypePlan([3],[],coaching:h1CircleCoach12)],
            4=>const [ElemAdvancedTypePlan([3],[],coaching:h1CircleCoach13)],
            _=>const <ElemAdvancedTypePlan>[],
          },
        ];
      case 'h1-movement':
        if(pages.isEmpty)return null;
        if(level==3)return [ElemAdvancedTypePlan(const [0,2,4,6,8,10],pages),const ElemAdvancedTypePlan([1],[],coaching:h1MovCoach14),const ElemAdvancedTypePlan([3],[],coaching:h1MovCoach15)];
        if(level==5)return [ElemAdvancedTypePlan(const [0,2],pages)];
        return null;
      case 'h1-polynomial':
        return h1PolynomialStudyPlans(step);
      case 'h1-equation':
        return h1EquationStudyPlans(step);
      case 'm1-integer':
        if (level != 3) return null;
        return _map(step, pages, [
          [0], [1], [2], [3], [4],
          if (step.typeTitles.length == 6) [5],
        ]);
      case 'h3-prob':
        switch (level) {
          case 2:
            return _map(
              step,
              pages,
              [
                [0],
                [1],
                [2],
              ],
              extras: {
                1: _guide(
                  '검사 결과로 거꾸로 보기',
                  '100명 중 20명이 질병에 걸렸어요. 걸린 사람 20명 중 15명, 걸리지 않은 80명 중 10명이 양성일 때, 양성인 사람이 실제로 걸렸을 확률을 구해요.',
                  '양성인 15 + 10 = 25명이 분모예요. 따라서 15/25 = 3/5예요. 15/20은 질병에 걸린 사람 중 양성인 비율이라 다른 질문이에요.',
                  '15/25',
                  '15/20',
                  '‘양성인’이 조건이므로 양성 환자와 양성 비환자를 모두 분모에 넣어요.',
                ),
              },
            );
          case 3:
            return _map(
              step,
              pages,
              [
                [0],
                [1],
                [2],
              ],
              extras: {
                1: _guide(
                  '공을 옮긴 뒤에는 가지별로 곱하기',
                  'A의 흰 공 1개와 검은 공 1개 중 하나를 B(흰 공 1개)에 옮겨요. B에서 뽑은 공이 흰색일 때, 흰 공을 옮겼을 확률은요?',
                  '흰색을 옮기고 흰색을 뽑을 확률은 1/2, 검은색을 옮기고 흰색을 뽑을 확률은 1/4. 따라서 (1/2) ÷ (3/4) = 2/3이에요.',
                  '3/4',
                  '1/2',
                  '분모에는 관찰한 결과를 만드는 두 가지를 모두 더해요.',
                  question: '분모가 되는 「B에서 흰 공을 뽑을 확률」은 얼마일까요?',
                ),
              },
            );
          case 4:
            return _map(
              step,
              pages,
              [
                [0],
                [1, 2],
                [0],
              ],
              extras: {
                2: _guide(
                  '정해진 순서인가, 가능한 모든 순서인가?',
                  '공정한 동전을 3번 던져 앞면이 정확히 2번 나올 확률을 (1/2)³으로 구한 풀이를 확인해요.',
                  '그 식은 앞앞뒤처럼 한 순서의 확률이에요. 뒤가 들어갈 자리가 3곳이라 3 × (1/2)³ = 3/8이에요.',
                  '3',
                  '1',
                  '특정 순서가 고정되지 않았으므로 같은 확률을 갖는 순서가 몇 개인지 먼저 세어요.',
                  question: '앞면이 두 번 나오는 서로 다른 순서는 몇 가지일까요?',
                ),
              },
            );
          case 5:
            return _map(
              step,
              pages,
              [
                [0],
                [1],
                [2],
                [3],
              ],
              extras: {
                2: _guide(
                  '«이상»이 붙으면 횟수 범위부터',
                  '공정한 동전을 던져 앞면에 +1, 뒷면에 −1만큼 움직여요. 0에서 4번 움직여 2 이상인 경우를 세어요.',
                  '앞면이 k번이면 위치는 2k − 4예요. 2k − 4 ≥ 2이므로 k = 3, 4이고 확률은 (4 + 1)/16 = 5/16이에요.',
                  '3번 또는 4번',
                  '2번 이상',
                  '앞면이 정확히 2번이면 위치는 0이므로 포함하지 않아요.',
                  question: '마지막 위치가 2 이상이 되려면 앞면이 몇 번 나와야 할까요?',
                ),
              },
            );
        }
        return null;
      case 'h3-comb':
        if (level == 2 || level == 4) {
          final legacy = _map(
            level == 2 ? h3CombBaselineLadder.step(2)! : step,
            pages,
            [
              [0],
              [1],
              [2],
            ],
            extras: {
              if (level == 2)
                2: _guide(
                  '편지 문제와 달리 원탁은 회전부터 확인',
                  '서로 다른 4명이 원탁에 앉아요. 돌려서 겹치면 같은 배치지만, 반대 방향은 구별해요.',
                  '한 사람을 고정하면 회전해서 같은 배치를 다시 세지 않아요. 나머지 세 사람을 배열하면 3! = 6가지예요.',
                  '6가지',
                  '24가지',
                  '편지는 누가 누구를 고르는지, 원탁은 어떤 배열을 같은 것으로 보는지가 첫 단서예요.',
                  question: '한 사람을 고정하면 몇 가지일까요?',
                ),
              if (level == 4)
                0: _guide(
                  '특정 항은 지수, 계수의 합은 대입',
                  '(1 + x)⁵에서 홀수 차 항의 계수만 모두 더해요.',
                  'x = 1과 x = −1을 대입한 값의 차에서는 짝수 차 항이 없어지고 홀수 차 항만 두 배 남아요. (32 − 0) ÷ 2 = 16이에요.',
                  '16',
                  '32',
                  'x = 1만 대입하면 홀수뿐 아니라 모든 항의 계수 합이에요.',
                  question: '이 식의 홀수 차 항 계수의 합은 얼마일까요?',
                ),
            },
          );
          if (level == 4) return legacy;
          if (legacy == null || step.typeTitles.length != 5) return null;
          return [
            ...legacy,
            ElemAdvancedTypePlan([3], h3CombHardGuide10, coaching: h3CombCoach10),
            ElemAdvancedTypePlan([4], h3CombHardGuide13, coaching: h3CombCoach13),
          ];
        }
        if (level == 3) {
          return _map(h3CombBaselineLadder.step(3)!, pages, [[0], [1], [2]]);
        }
        if (level == 5)
          return _map(
            step,
            pages,
            [
              [0],
              [1],
              [2],
              [3],
              [],
            ],
            extras: {
              4: _guide(
                '함수 개수 보기마다 조건 다시 확인하기',
                'X = {1, 2, 3}에서 X로 가는 함수 중 f(1) = 1인 함수는 몇 개일까요?',
                '입력 1의 값은 이미 정했어요. 입력 2와 3 각각에서 출력 3가지씩 가능하므로 3² = 9개예요. 일대일이라는 조건이 추가되면 두 남은 출력을 서로 다르게 골라 2개예요.',
                '3²',
                '2³',
                '거듭제곱의 지수는 값을 아직 정하지 않은 입력의 개수예요.',
              ),
            },
          );
        return null;
      case 'h3-stat':
        if (level == 2) {
          return _map(
            step,
            pages,
            [
              [0],
              [1],
              [2],
            ],
            extras: {
              0: _guide(
                '이항분포: 성공 횟수의 평균과 분산부터',
                'X ~ B(6, 1/3)이면 성공 횟수의 평균은 2, 분산은 4/3이에요. E(X²) = V(X) + [E(X)]²이므로 16/3이에요.',
                'B(9, 1/3)의 평균은 3, 분산은 2예요. 따라서 E(X²) = 2 + 3² = 11이에요.',
                '11',
                '9',
                'B(n, p)에서는 먼저 E(X) = np와 V(X) = np(1 − p)를 써요. 평균의 제곱만 구하면 분산이 빠져요.',
                question: '이번에는 X ~ B(9, 1/3)일 때 E(X²)를 구해 볼까요?',
              ),
            },
          );
        }
        if (level >= 3 && level <= 4)
          return _map(step, pages, [
            [0],
            [1],
            [2],
          ]);
        if (level == 5)
          return _map(
            step,
            pages,
            [
              [0],
              [1],
              [2],
              [3],
              [],
            ],
            extras: {
              4: _guide(
                '두 정규분포의 보기마다 z값 확인하기',
                'X ~ N(10, 2²), Y ~ N(20, 4²)일 때 P(X ≥ 12)와 P(Y ≥ 24)를 비교해요.',
                '두 기준이 각각 평균에서 표준편차 한 개만큼 오른쪽에 있어요. 둘 다 P(Z ≥ 1)이므로 같아요.',
                '두 확률은 같다',
                'Y 쪽이 더 크다',
                '원래 기준의 크기보다 평균에서 표준편차 몇 개만큼 떨어졌는지를 비교해요.',
              ),
            },
          );
        return null;
      case 'h2-explog':
        if (level < 2 || level > 5) return null;
        if (pages.length < 3) return null;
        final existingCount = level == 5 ? 4 : 3;
        final added = switch (level) {
          2 => <ElemAdvancedTypePlan>[
              ElemAdvancedTypePlan([3], h2ExpLogGuide01, coaching: h2ExpLogCoach01),
              ElemAdvancedTypePlan([4], h2ExpLogGuide09, coaching: h2ExpLogCoach09),
              ElemAdvancedTypePlan([5], h2ExpLogGuide13, coaching: h2ExpLogCoach13),
          ],
          3 => <ElemAdvancedTypePlan>[
              ElemAdvancedTypePlan([3], h2ExpLogGuide02, coaching: h2ExpLogCoach02),
              ElemAdvancedTypePlan([4], h2ExpLogGuide04, coaching: h2ExpLogCoach04),
              ElemAdvancedTypePlan([5], h2ExpLogGuide10, coaching: h2ExpLogCoach10),
          ],
          4 => <ElemAdvancedTypePlan>[
              ElemAdvancedTypePlan([3], h2ExpLogGuide07, coaching: h2ExpLogCoach07),
              ElemAdvancedTypePlan([4], h2ExpLogGuide11, coaching: h2ExpLogCoach11),
              ElemAdvancedTypePlan([5], h2ExpLogGuide14, coaching: h2ExpLogCoach14),
          ],
          5 => <ElemAdvancedTypePlan>[
              ElemAdvancedTypePlan([4], h2ExpLogGuide08, coaching: h2ExpLogCoach08),
              ElemAdvancedTypePlan([5], h2ExpLogGuide12, coaching: h2ExpLogCoach12),
          ],
          _ => <ElemAdvancedTypePlan>[],
        };
        if (step.typeTitles.length != existingCount + added.length) return null;
        return [
          for (var i = 0; i < existingCount; i++)
            ElemAdvancedTypePlan([i], [
              ElemScreen(
                title: pages[i < pages.length ? i : pages.length - 1].title,
                lines: pages[i < pages.length ? i : pages.length - 1].lines,
                figure: pages[i < pages.length ? i : pages.length - 1].figure,
                figures: pages[i < pages.length ? i : pages.length - 1].figures,
                figureOpen: pages[i < pages.length ? i : pages.length - 1].figureOpen,
                check: pages[i < pages.length ? i : pages.length - 1].check,
              ),
            ]),
          ...added,
        ];
      case 'h2-trig':
        if (level < 2 || level > 5) return null;
        final existingCount = level == 5 ? 4 : 3;
        if (pages.length < existingCount) return null;
        final added = switch (level) {
          2 => <ElemAdvancedTypePlan>[
              ElemAdvancedTypePlan([3], h2TrigGuide04, coaching: h2TrigCoach04),
              ElemAdvancedTypePlan([4], h2TrigGuide07, coaching: h2TrigCoach07),
          ],
          3 => <ElemAdvancedTypePlan>[
              ElemAdvancedTypePlan([3], h2TrigGuide01, coaching: h2TrigCoach01),
              ElemAdvancedTypePlan([4], h2TrigGuide08, coaching: h2TrigCoach08),
              ElemAdvancedTypePlan([5], h2TrigGuide09, coaching: h2TrigCoach09),
              ElemAdvancedTypePlan([6], h2TrigGuide10, coaching: h2TrigCoach10),
          ],
          4 => <ElemAdvancedTypePlan>[
              ElemAdvancedTypePlan([3], h2TrigGuide02, coaching: h2TrigCoach02),
              ElemAdvancedTypePlan([4], h2TrigGuide03, coaching: h2TrigCoach03),
              ElemAdvancedTypePlan([5], h2TrigGuide06, coaching: h2TrigCoach06),
              ElemAdvancedTypePlan([6], h2TrigGuide11, coaching: h2TrigCoach11),
              ElemAdvancedTypePlan([7], h2TrigGuide14, coaching: h2TrigCoach14),
          ],
          5 => <ElemAdvancedTypePlan>[
              ElemAdvancedTypePlan([4], h2TrigGuide05, coaching: h2TrigCoach05),
              ElemAdvancedTypePlan([5], h2TrigGuide12, coaching: h2TrigCoach12),
              ElemAdvancedTypePlan([6], h2TrigGuide13, coaching: h2TrigCoach13),
          ],
          _ => <ElemAdvancedTypePlan>[],
        };
        if (step.typeTitles.length != existingCount + added.length) return null;
        return [
          for (var i = 0; i < existingCount; i++)
            ElemAdvancedTypePlan([i], [pages[i]]),
          ...added,
        ];
      case 'h2-seq':
        if (level < 2 || level > 5) return null;
        if (pages.length < 3) return null;
        final existingCount = level == 5 ? 4 : 3;
        final added = switch (level) {
          2 => <ElemAdvancedTypePlan>[
              ElemAdvancedTypePlan([3], h2SeqGuide08, coaching: h2SeqCoach08),
              ElemAdvancedTypePlan([4], h2SeqGuide02, coaching: h2SeqCoach02),
              ElemAdvancedTypePlan([5], h2SeqGuide04, coaching: h2SeqCoach04),
              ElemAdvancedTypePlan([6], h2SeqGuide03, coaching: h2SeqCoach03),
          ],
          3 => <ElemAdvancedTypePlan>[
              ElemAdvancedTypePlan([3], h2SeqGuide05, coaching: h2SeqCoach05),
              ElemAdvancedTypePlan([4], h2SeqGuide06, coaching: h2SeqCoach06),
              ElemAdvancedTypePlan([5], h2SeqGuide09, coaching: h2SeqCoach09),
          ],
          4 => <ElemAdvancedTypePlan>[
              ElemAdvancedTypePlan([3], h2SeqGuide07, coaching: h2SeqCoach07),
          ],
          5 => <ElemAdvancedTypePlan>[
              ElemAdvancedTypePlan([4], h2SeqGuide01, coaching: h2SeqCoach01),
              ElemAdvancedTypePlan([5], h2SeqGuide11, coaching: h2SeqCoach11),
          ],
          _ => <ElemAdvancedTypePlan>[],
        };
        if (step.typeTitles.length != existingCount + added.length) return null;
        return [
          for (var i = 0; i < existingCount; i++)
            ElemAdvancedTypePlan([i], [
              ElemScreen(
                title: pages[i < pages.length ? i : pages.length - 1].title,
                lines: pages[i < pages.length ? i : pages.length - 1].lines,
                figure: pages[i < pages.length ? i : pages.length - 1].figure,
                figures: pages[i < pages.length ? i : pages.length - 1].figures,
                figureOpen: pages[i < pages.length ? i : pages.length - 1].figureOpen,
                check: pages[i < pages.length ? i : pages.length - 1].check,
              ),
            ]),
          ...added,
        ];
      case 'h2-limit':
        if (level < 2 || level > 5) return null;
        if (level <= 3) {
          return _map(
            step,
            pages,
            [
              [0],
              [1],
              [2],
            ],
            ox: level == 2
                ? const {
                    1: [
                      ElemConceptOxItem(
                        statement:
                            'x = a에서 불연속인 함수 f(x)와 연속인 함수 g(x)의 곱 f(x)g(x)는 g(a) = 0이면 x = a에서 연속이다. (단, f(x)의 좌극한·우극한이 모두 유한하다.)',
                        answer: true,
                        reason:
                            'f(x)의 좌극한·우극한과 함숫값이 달라도 g(a) = 0이 곱해지면 세 값이 모두 0으로 같아져 연속이 돼요.',
                        misconceptionTag: 'lim_prod_zero_kills_jump',
                      ),
                      ElemConceptOxItem(
                        statement:
                            '두 함수 f(x), g(x)의 곱 f(x)g(x)가 x = a에서 연속이면 f(x)와 g(x)도 모두 x = a에서 연속이다.',
                        answer: false,
                        reason:
                            'f(x)가 x = a에서 불연속이어도 연속인 g(x)가 g(a) = 0이면 곱함수 f(x)g(x)는 연속이 될 수 있어요.',
                        misconceptionTag: 'lim_prod_converse_false',
                      ),
                      ElemConceptOxItem(
                        statement:
                            'x = a에서 불연속인 두 함수 f(x), g(x)의 곱 f(x)g(x)는 x = a에서 연속이 될 수 없다.',
                        answer: false,
                        reason:
                            '반례로 x < 0에서 −1, x ≥ 0에서 1인 f(x)와 같은 함수 g(x) = f(x)는 둘 다 x = 0에서 불연속이지만 곱 f(x)g(x) = 1은 연속이에요.',
                        misconceptionTag: 'lim_prod_two_discont_can_cont',
                      ),
                    ],
                  }
                : const {},
          );
        }
        if (level == 4) {
          if (pages.length < 3 || step.typeTitles.length != 9) return null;
          return [
            for (var i = 0; i < 3; i++)
              ElemAdvancedTypePlan([i], [pages[i]]),
            ElemAdvancedTypePlan([3], h2LimitGuide01, coaching: h2LimitCoach01),
            ElemAdvancedTypePlan([4], h2LimitGuide04, coaching: h2LimitCoach04),
            ElemAdvancedTypePlan([5], h2LimitGuide05, coaching: h2LimitCoach05),
            ElemAdvancedTypePlan([6], h2LimitGuide06, coaching: h2LimitCoach06),
            ElemAdvancedTypePlan([7], h2LimitGuide08, coaching: h2LimitCoach08),
            ElemAdvancedTypePlan([8], h2LimitGuide10, coaching: h2LimitCoach10),
          ];
        }
        if (step.typeTitles.length != 9) return null;
        return [
          ElemAdvancedTypePlan([0], h2LimitGuide02, coaching: h2LimitCoach02),
          ElemAdvancedTypePlan([1], h2LimitGuide03, coaching: h2LimitCoach03),
          ElemAdvancedTypePlan([2], h2LimitGuide07, coaching: h2LimitCoach07),
          ElemAdvancedTypePlan([3], h2LimitGuide09, coaching: h2LimitCoach09),
          ElemAdvancedTypePlan([4], h2LimitGuide11, coaching: h2LimitCoach11),
          ElemAdvancedTypePlan([5], h2LimitGuide12, coaching: h2LimitCoach12),
          ElemAdvancedTypePlan([6], h2LimitGuide13, coaching: h2LimitCoach13),
          ElemAdvancedTypePlan([7], h2LimitGuide14, coaching: h2LimitCoach14),
          ElemAdvancedTypePlan([8], h2LimitGuide15, coaching: h2LimitCoach15),
        ];
      case 'h2-diff':
      case 'h2-integ':
      case 'h3-vec':
      case 'h3-space':
      case 'h3-integ2':
        return level >= 2 && level <= 4
            ? _map(step, pages, [
                [0],
                [1],
                [2],
              ])
            : null;
      case 'h2-absfn':
        return level >= 2 && level <= 5
            ? _map(step, pages, [
                [0],
                [1],
                [2],
              ])
            : null;
      case 'h3-conic':
        if (level == 4)
          return _map(
            step,
            pages,
            [
              [0],
              [],
              [2],
            ],
            extras: {
              1: _guide(
                '곡선 밖의 점을 지나며 한 번만 만나는 직선',
                '점 (4, 0)에서 타원 {x²/4} + y² = 1에 그은 접선의 기울기를 구해요.',
                '수직선 x = 4는 타원을 만나지 않아요. 나머지는 y = m(x − 4)로 두고 타원 식에 대입해 x의 이차방정식 판별식을 0으로 둬요. 정리하면 12m² = 1, m = ±{1/√{12}}예요.',
                '판별식 = 0',
                '판별식 > 0',
                '두 식이 실수인 교점 한 곳에서 접하려면 x 방정식이 중근을 가져야 해요.',
                question: '접선식을 대입한 뒤 한 점에서만 만나려면 판별식은 어떤 값일까요?',
              ),
            },
          );
        return level == 2 || level == 3
            ? _map(step, pages, [
                [0],
                [1],
                [2],
              ])
            : null;
      case 'h3-seqlim':
        if (level == 2)
          return _map(
            step,
            pages,
            [
              [1],
              [0],
              [2],
            ],
            extras: {
              1: _guide(
                'n을 묶고 aₙ/n을 하나의 덩어리로',
                'lim aₙ/n = 2일 때 (aₙ + 3n)/(2aₙ + n)의 극한을 구해요.',
                '분자와 분모를 n으로 나누면 (aₙ/n + 3)/(2aₙ/n + 1)이 돼요. 분모의 극한이 5로 0이 아니므로 결과는 (2 + 3)/(4 + 1) = 1이에요.',
                '분자와 분모를 모두 n으로 나눈다',
                'aₙ = 2n으로 놓는다',
                'aₙ/n이 2로 수렴한다고 각 항이 정확히 2n인 것은 아니에요.',
              ),
            },
          );
        return level == 3 || level == 4
            ? _map(step, pages, [
                [0],
                [1],
                [2],
              ])
            : null;
      case 'h3-diff2':
        if (level == 2)
          return _map(
            step,
            pages,
            [
              [],
              [1],
              [2],
            ],
            extras: {
              0: _guide(
                '미분 공식 보기: 겉과 속의 미분 구별하기',
                'g(x) = ln(1 + x²)의 도함수를 구해요.',
                '겉의 ln을 미분하면 {1/(1 + x²)}, 속의 1 + x²을 미분하면 2x예요. 둘을 곱해 {2x/(1 + x²)}이 돼요.',
                '{2x/(1 + x²)}',
                '{1/(1 + x²)}',
                '로그 안쪽이 x가 아니므로 안쪽 식의 미분도 곱해야 해요.',
              ),
            },
          );
        return level == 3 || level == 4
            ? _map(step, pages, [
                [0],
                [1],
                [2],
              ])
            : null;
      case 'm2-prob':
        if (level < 2 || level > 4) return null;
        return _map(
          step,
          pages,
          [
            [0],
            [1],
            [2],
            [],
            [],
          ],
          extras: switch (level) {
            2 => {
              3: _guide(
                '경우의 수인지 확률인지 먼저 구별',
                '공정한 주사위 한 개에서 짝수 눈은 세 가지예요. ‘짝수가 나올 확률은 3이다’라는 보기를 판단해요.',
                '세 가지는 유리한 경우의 수예요. 전체 여섯 경우가 같은 가능성이므로 확률은 3/6 = 1/2예요.',
                '1/2',
                '3',
                '경우의 수를 확률이라고 읽지 않아요.',
              ),
              4: _guide(
                '순서를 세었는지 두 풀이 비교하기',
                '서로 다른 네 명 중 대표 두 명을 뽑는 두 풀이: 4 × 3과 (4 × 3) ÷ 2.',
                '대표의 자리가 따로 정해지지 않았으므로 A·B와 B·A는 같아요. 두 번째 풀이의 6가지가 맞아요.',
                '순서를 구별하지 않는다',
                '순서를 구별한다',
                '회장과 부회장처럼 역할이 서로 다르면 이때는 순서를 구별해요.',
              ),
            },
            3 => {
              3: _guide(
                '보기마다 다시 넣기 조건 확인',
                '흰 공 2개, 검은 공 1개 중 한 번씩 두 번 뽑아요. 다시 넣지 않을 때 첫 번째가 흰색이면 두 번째가 흰색일 확률은?',
                '남은 두 공 중 흰 공은 한 개예요. 따라서 1/2이고, 다시 넣는 경우의 2/3과 달라요.',
                '1/2',
                '2/3',
                '첫 결과가 주어졌으므로 분모도 남은 공의 수로 바꿔요.',
              ),
              4: _guide(
                '적어도 한 번의 반대 사건 확인',
                '공정한 동전을 두 번 던져 앞면이 적어도 한 번 나올 확률을 두 가지로 구해요.',
                '앞앞·앞뒤·뒤앞이라 3/4예요. 또는 뒤뒤만 빼서 1 − 1/4 = 3/4예요.',
                '둘 다 뒷면',
                '둘 다 앞면',
                '‘앞면이 한 번 이상’이 아니려면 앞면이 한 번도 없어야 해요.',
                question: '여사건으로 먼저 무엇을 빼야 할까요?',
              ),
            },
            _ => {
              3: _guide(
                '경로·카드·주사위 보기에서 조건 먼저 표시',
                '카드 0, 2, 3을 한 번씩 써서 세 자리 자연수를 만들어요. ‘3!가지’라는 보기가 맞을까요?',
                '첫자리는 2 또는 3, 남은 두 카드를 놓는 방법은 2가지라 2 × 2 = 4가지예요.',
                '4',
                '6',
                '첫자리에 0이 오면 세 자리 자연수가 아니에요.',
              ),
              4: _guide(
                '최단 경로를 나누는 기준 비교',
                '오른쪽 2번, 위쪽 1번 움직이는 최단 경로에서 첫 움직임이 오른쪽일 때 몇 가지일까요?',
                '첫 오른쪽은 이미 고정되었어요. 남은 오른쪽과 위쪽의 순서는 두 가지예요. 전체 세 경로 중 첫 움직임이 위쪽인 한 가지를 빼도 같아요.',
                '2',
                '3',
                '정해진 첫 움직임까지 다시 섞으면 조건에 맞지 않는 경로가 포함돼요.',
              ),
            },
          },
        );
    }
    return null;
  }

  static List<ElemAdvancedTypePlan>? _map(
    ElemAdvancedStep step,
    List<ElemScreen> pages,
    List<List<int>> pageSlots, {
    Map<int, ElemScreen> extras = const {},
    Map<int, List<ElemConceptOxItem>> ox = const {},
  }) {
    if (pageSlots.length != step.typeTitles.length ||
        pageSlots.indexed.any(
          (row) =>
              (row.$2.isEmpty && !extras.containsKey(row.$1)) ||
              row.$2.any((i) => i >= pages.length),
        ))
      return null;
    return [
      for (final (slot, refs) in pageSlots.indexed)
        ElemAdvancedTypePlan(
          [slot],
          [
            for (final i in refs)
              ElemScreen(
                title: pages[i].title,
                lines: pages[i].lines,
                figure: pages[i].figure,
                figures: pages[i].figures,
                figureOpen: pages[i].figureOpen,
                check: pages[i].check,
              ),
            if (extras[slot] case final extra?) extra,
          ],
          ox: ox[slot] ?? const [],
        ),
    ];
  }

  static ElemScreen _guide(
    String title,
    String prompt,
    String solution,
    String right,
    String wrong,
    String reveal, {
    String question = '풀이를 읽기 전에 아래에서 첫 판단을 골라 봐요.',
  }) {
    // Use a stable order for each card; keep its answer key paired with the choices.
    final rightFirst = title.codeUnits
        .fold<int>(0, (sum, code) => sum + code)
        .isEven;
    return ElemScreen(
      title: title,
      lines: [intro(prompt), tea(question)],
      check: ElemCheck(
        choices: rightFirst ? [right, wrong] : [wrong, right],
        answerIndex: rightFirst ? 0 : 1,
        reveal: '$reveal $solution',
      ),
    );
  }
}
