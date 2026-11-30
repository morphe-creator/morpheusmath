import 'package:flutter/material.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';
import 'package:morpheusmath/features/english/domain/sentence_db_builders.dart' show ProblemDifficulty;

/// 문제 세트 만들기 — 유형 한 줄.
class ProblemSetRow {
  const ProblemSetRow({
    required this.id,
    required this.label,
    this.needsFetch = false,
    this.isAi = true,
    this.supportsDifficulty = false,
    this.maxCount = 10,
    this.exclusive = false,
    this.disabledReason,
  });

  final String id;
  final String label;

  /// 이 유형 자료(문장 DB)를 AI에서 새로 받아야 하나 (아직 저장 안 됨).
  final bool needsFetch;

  /// AI 자료를 쓰는 유형인가 (false = 지문만으로 만드는 로컬 유형).
  final bool isAi;

  /// 난이도 선택이 문제에 실제로 반영되는 유형인가.
  final bool supportsDifficulty;
  final int maxCount;

  /// 다른 유형과 함께 못 고르는 유형(작문 카드: 화면이 달라 단독 출제).
  final bool exclusive;
  final String? disabledReason;

  bool get enabled => disabledReason == null;
}

class ProblemSetEntry {
  const ProblemSetEntry({
    required this.id,
    required this.difficulty,
    required this.count,
  });

  final String id;
  final ProblemDifficulty difficulty;
  final int count;
}

class ProblemSetSelection {
  const ProblemSetSelection(this.entries);

  final List<ProblemSetEntry> entries;

  int get total => entries.fold(0, (a, e) => a + e.count);
  bool get isEmpty => entries.isEmpty || total <= 0;
}

/// 유형 체크 + 유형별 난이도 + 유형별 문항 수로 한 세트를 구성한다 (가로 화면 기준 한 줄 배치).
/// [yellowCostFor]는 고른 유형 중 자료를 새로 받아야 하는 몫의 노랑 별 개수를 알려 준다.
Future<ProblemSetSelection?> showProblemSetBuilderDialog({
  required BuildContext context,
  required List<ProblemSetRow> rows,
  required int Function(Set<String> checkedIds) yellowCostFor,
  ProblemDifficulty defaultDifficulty = ProblemDifficulty.high,
  int defaultCount = 3,
  Set<String> initiallyChecked = const {},
}) {
  final checked = <String>{...initiallyChecked.where((id) => rows.any((r) => r.id == id && r.enabled))};
  final diff = <String, ProblemDifficulty>{for (final r in rows) r.id: defaultDifficulty};
  final counts = <String, int>{
    for (final r in rows) r.id: defaultCount < r.maxCount ? defaultCount : r.maxCount,
  };

  return showDialog<ProblemSetSelection>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (context, setLocal) {
        int total() => checked.fold(0, (a, id) => a + (counts[id] ?? 0));
        final yellow = yellowCostFor(checked);

        void toggle(ProblemSetRow r, bool on) {
          setLocal(() {
            if (on) {
              if (r.exclusive) {
                checked
                  ..clear()
                  ..add(r.id);
              } else {
                checked.removeWhere((id) => rows.any((x) => x.id == id && x.exclusive));
                checked.add(r.id);
              }
            } else {
              checked.remove(r.id);
            }
          });
        }

        return CosmicDialogShell(
          title: '문제 세트 만들기',
          accentColor: Colors.deepPurpleAccent,
          maxWidth: 760,
          maxHeight: 520,
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  '풀 유형을 체크하고, 유형마다 난이도와 문항 수를 정하세요. 한 유형만 골라 반복 연습해도 돼요.',
                  style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.4),
                ),
                const SizedBox(height: 6),
                Text(
                  '총 ${total()}문항 · ${yellow > 0 ? '새 자료 받기: 노랑 별 $yellow개(처음 한 번) · 이번 세트는 무료' : '하늘 별 ${StarEconomy.englishAiSetBlueCost}개 (만점이면 돌려받아요)'}',
                  style: TextStyle(
                    color: yellow > 0 ? Colors.amberAccent : Colors.lightBlueAccent,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                const SizedBox(height: 8),
                for (final r in rows)
                  _row(
                    r,
                    on: checked.contains(r.id),
                    difficulty: diff[r.id]!,
                    count: counts[r.id]!,
                    onToggle: (v) => toggle(r, v),
                    onDifficulty: (d) => setLocal(() => diff[r.id] = d),
                    onCount: (c) => setLocal(() => counts[r.id] = c),
                  ),
              ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('취소')),
            FilledButton(
              onPressed: total() > 0
                  ? () => Navigator.pop(
                        ctx,
                        ProblemSetSelection([
                          for (final r in rows)
                            if (checked.contains(r.id) && (counts[r.id] ?? 0) > 0)
                              ProblemSetEntry(
                                id: r.id,
                                difficulty: r.supportsDifficulty ? diff[r.id]! : defaultDifficulty,
                                count: counts[r.id]!,
                              ),
                        ]),
                      )
                  : null,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.deepPurpleAccent,
                foregroundColor: Colors.white,
              ),
              child: Text('세트 만들기 (${total()}문항)'),
            ),
          ],
        );
      },
    ),
  );
}

Widget _row(
  ProblemSetRow r, {
  required bool on,
  required ProblemDifficulty difficulty,
  required int count,
  required ValueChanged<bool> onToggle,
  required ValueChanged<ProblemDifficulty> onDifficulty,
  required ValueChanged<int> onCount,
}) {
  final enabled = r.enabled;
  final status = !enabled
      ? r.disabledReason!
      : !r.isAi
          ? '지문만으로 만들어요'
          : r.needsFetch
              ? '자료 새로 받기 (노랑 별)'
              : '자료 저장됨';
  final statusColor = !enabled
      ? Colors.white38
      : (r.isAi && r.needsFetch ? Colors.amberAccent : Colors.greenAccent);
  return Opacity(
    opacity: enabled ? 1 : 0.45,
    child: Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: on ? Colors.deepPurpleAccent.withValues(alpha: 0.8) : Colors.white24,
        ),
      ),
      child: Row(
        children: [
          Checkbox(
            value: on,
            onChanged: enabled ? (v) => onToggle(v ?? false) : null,
            activeColor: Colors.deepPurpleAccent,
            visualDensity: VisualDensity.compact,
          ),
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  r.label,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
                ),
                Text(status, style: TextStyle(color: statusColor, fontSize: 11)),
              ],
            ),
          ),
          Expanded(
            flex: 4,
            child: Align(
              alignment: Alignment.center,
              child: r.supportsDifficulty
                  ? SegmentedButton<ProblemDifficulty>(
                      segments: const [
                        ButtonSegment(value: ProblemDifficulty.normal, label: Text('일반')),
                        ButtonSegment(value: ProblemDifficulty.high, label: Text('고난도')),
                      ],
                      selected: {difficulty},
                      showSelectedIcon: false,
                      onSelectionChanged: on ? (s) => onDifficulty(s.first) : null,
                      style: const ButtonStyle(
                        visualDensity: VisualDensity.compact,
                        textStyle: WidgetStatePropertyAll(TextStyle(fontSize: 12)),
                      ),
                    )
                  : const Text('난이도 고정', style: TextStyle(color: Colors.white38, fontSize: 11)),
            ),
          ),
          IconButton(
            onPressed: !enabled || !on || count <= 1 ? null : () => onCount(count - 1),
            icon: const Icon(Icons.remove_circle_outline, size: 20),
            color: Colors.white70,
            visualDensity: VisualDensity.compact,
          ),
          SizedBox(
            width: 26,
            child: Text(
              '$count',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.deepPurpleAccent, fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
          IconButton(
            onPressed: !enabled || !on || count >= r.maxCount ? null : () => onCount(count + 1),
            icon: const Icon(Icons.add_circle_outline, size: 20),
            color: Colors.deepPurpleAccent,
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    ),
  );
}