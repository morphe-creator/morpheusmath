import 'package:flutter/material.dart';

import '../model/worksheet_capacity.dart';
import '../model/worksheet_model.dart';
import '../model/worksheet_request.dart';
import '../render_rules.dart';

/// 학습지 만들기 설정 시트 (Word · PDF 공용).
///
/// 문서 종류(요약 · 설명) · 구성(개념만 · 개념+문제 · 문제만) · 문항 수(단원별 자동 최대치, 50 이하)
/// · 유형별 문항 수 · 형식(Word · PDF) · 정답 · 해설 포함을 고르고 [onSubmit] 으로 [WorksheetRequest] 를 돌려준다.
///
/// 앱 연결: `showWorksheetExportOptionsSheet(context, unit)` → 요청을 `WorksheetExporter.render` 로 넘기고
/// `MathWorksheetExporter.preferredSaveDirectory()` 에 저장 → `showDocumentSavedDialog` (공유 · 인쇄).
class WorksheetExportOptionsSheet extends StatefulWidget {
  const WorksheetExportOptionsSheet({
    super.key,
    required this.unit,
    required this.onSubmit,
    this.onCancel,
    this.initial,
    this.allowedFormats = WorksheetFormat.values,
  });

  final WorksheetUnitSpec unit;
  final ValueChanged<WorksheetRequest> onSubmit;
  final VoidCallback? onCancel;
  final WorksheetRequest? initial;

  /// 예: 학생 계정은 [WorksheetFormat.pdf] 만 (기존 앱: Word 는 선생님 구독)
  final List<WorksheetFormat> allowedFormats;

  @override
  State<WorksheetExportOptionsSheet> createState() => _WorksheetExportOptionsSheetState();
}

/// 바텀 시트로 띄우고 고른 요청을 돌려준다 (취소하면 null).
Future<WorksheetRequest?> showWorksheetExportOptionsSheet(
  BuildContext context,
  WorksheetUnitSpec unit, {
  WorksheetRequest? initial,
  List<WorksheetFormat> allowedFormats = WorksheetFormat.values,
}) {
  return showModalBottomSheet<WorksheetRequest>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (ctx) => ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * .92),
      child: WorksheetExportOptionsSheet(
        unit: unit,
        initial: initial,
        allowedFormats: allowedFormats,
        onSubmit: (r) => Navigator.of(ctx).pop(r),
        onCancel: () => Navigator.of(ctx).pop(),
      ),
    ),
  );
}

class _WorksheetExportOptionsSheetState extends State<WorksheetExportOptionsSheet> {
  static const _ink = Color(0xFF1A2332);
  static const _muted = Color(0xFF4B5563);
  static const _line = Color(0xFFE2E8F0);

  late final WorksheetCapacity cap = WorksheetCapacity.of(widget.unit);
  late WorksheetDocType docType = widget.initial?.docType ?? WorksheetDocType.summary;
  late WorksheetComposition composition = widget.initial?.composition ?? (cap.maxTotal == 0 ? WorksheetComposition.conceptOnly : WorksheetComposition.conceptAndProblems);
  late WorksheetFormat format = widget.allowedFormats.contains(widget.initial?.format) ? widget.initial!.format : widget.allowedFormats.first;
  late bool includeAnswers = widget.initial?.includeAnswers ?? true;
  late Map<WorksheetProblemKind, int> counts = Map.of(widget.initial?.counts ?? cap.split(cap.maxTotal < 6 ? cap.maxTotal : 6));
  late int seed = widget.initial?.seed ?? DateTime.now().millisecondsSinceEpoch % 100000;

  Color get theme => Color(widget.unit.themeColor);
  int get total => counts.values.fold(0, (a, b) => a + b);

  void _setTotal(int t) => setState(() => counts = cap.split(t));

  void _bump(WorksheetProblemKind k, int d) {
    final v = ((counts[k] ?? 0) + d).clamp(0, cap.maxFor(k));
    if (d > 0 && total >= cap.maxTotal) return;
    setState(() => counts = {...counts, k: v});
  }

  void _submit() {
    widget.onSubmit(WorksheetRequest(
      unit: widget.unit,
      docType: docType,
      composition: composition,
      format: format,
      counts: composition.hasProblems ? counts : {for (final k in WorksheetProblemKind.values) k: 0},
      seed: seed,
      includeAnswers: includeAnswers,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final canProblems = cap.maxTotal > 0;
    final valid = !composition.hasProblems || total > 0;
    return Material(
      color: Colors.white,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _header(),
                  const SizedBox(height: 14),
                  _label('문서 종류'),
                  _choices<WorksheetDocType>(
                    WorksheetDocType.values,
                    docType,
                    (v) => v == WorksheetDocType.summary ? '요약 · 핵심 표' : '설명 · 대화로 풀어 보기',
                    (v) => setState(() => docType = v),
                    keyPrefix: 'ws-doctype',
                  ),
                  const SizedBox(height: 12),
                  _label('구성'),
                  _choices<WorksheetComposition>(
                    WorksheetComposition.values,
                    composition,
                    (v) => v.label,
                    (v) => setState(() => composition = v),
                    enabled: (v) => canProblems || v == WorksheetComposition.conceptOnly,
                    keyPrefix: 'ws-composition',
                  ),
                  if (composition.hasProblems && canProblems) ...[
                    const SizedBox(height: 14),
                    _countSection(),
                  ],
                  const SizedBox(height: 12),
                  _label('파일 형식'),
                  _choices<WorksheetFormat>(
                    widget.allowedFormats,
                    format,
                    (v) => v == WorksheetFormat.docx ? 'Word (.docx)' : 'PDF (.pdf)',
                    (v) => setState(() => format = v),
                    keyPrefix: 'ws-format',
                  ),
                  if (composition.hasProblems && canProblems)
                    SwitchListTile.adaptive(
                      key: const ValueKey('ws-answers'),
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      value: includeAnswers,
                      activeTrackColor: theme,
                      onChanged: (v) => setState(() => includeAnswers = v),
                      title: const Text('정답 및 해설 붙이기', style: TextStyle(color: _ink, fontWeight: FontWeight.w700, fontSize: 14)),
                      subtitle: const Text('새 쪽에 빠른 정답표 · 문항별 해설', style: TextStyle(color: _muted, fontSize: 12)),
                    ),
                ],
              ),
            ),
          ),
          const Divider(height: 1, color: _line),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    composition.hasProblems && canProblems ? '${composition.label} · $total문항 · ${format.label}' : '${composition.label} · ${format.label}',
                    key: const ValueKey('ws-summary'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: _muted, fontSize: 12.5, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(onPressed: widget.onCancel, child: const Text('취소')),
                const SizedBox(width: 4),
                FilledButton.icon(
                  key: const ValueKey('ws-submit'),
                  style: FilledButton.styleFrom(backgroundColor: theme, foregroundColor: Colors.white),
                  onPressed: valid ? _submit : null,
                  icon: Icon(format == WorksheetFormat.docx ? Icons.description_outlined : Icons.picture_as_pdf_outlined, size: 18),
                  label: const Text('만들기'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _header() {
    final u = widget.unit;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(color: theme, borderRadius: BorderRadius.circular(6)),
          child: Text(u.badge, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('학습지 만들기', style: TextStyle(color: _muted, fontSize: 12, fontWeight: FontWeight.w700)),
              Text(u.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _ink, fontSize: 17, fontWeight: FontWeight.w900)),
              Text(WorksheetStyle.courseTitle(u.course.gradeLabel, u.course.label), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _muted, fontSize: 12)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _label(String s) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(s, style: const TextStyle(color: _ink, fontSize: 13.5, fontWeight: FontWeight.w800)),
      );

  Widget _choices<T>(List<T> values, T selected, String Function(T) label, ValueChanged<T> onTap, {bool Function(T)? enabled, required String keyPrefix}) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final v in values)
          ChoiceChip(
            key: ValueKey('$keyPrefix-${(v as Enum).name}'),
            label: Text(label(v)),
            selected: v == selected,
            showCheckmark: false,
            backgroundColor: Colors.white,
            disabledColor: const Color(0xFFF1F5F9),
            selectedColor: theme,
            side: BorderSide(color: v == selected ? theme : _line),
            labelStyle: TextStyle(color: v == selected ? Colors.white : _ink, fontWeight: FontWeight.w700, fontSize: 13),
            onSelected: (enabled?.call(v) ?? true) ? (_) => onTap(v) : null,
          ),
      ],
    );
  }

  Widget _countSection() {
    final max = cap.maxTotal;
    final poolNote = cap.isDynamicGenerator
        ? '변형 생성기 포함 · 최대 $max문항 (고정 ${cap.fixedPool} · 변형 ${cap.generatorPool > 999 ? '999+' : cap.generatorPool})'
        : '고정 문항 ${cap.fixedPool}개 · 최대 $max문항';
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
      decoration: BoxDecoration(border: Border.all(color: _line), borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(child: Text('문항 수', style: TextStyle(color: _ink, fontSize: 13.5, fontWeight: FontWeight.w800))),
              Text('$total / $max', key: const ValueKey('ws-total'), style: TextStyle(color: theme, fontSize: 15, fontWeight: FontWeight.w900)),
            ],
          ),
          Text(poolNote, key: const ValueKey('ws-pool'), style: const TextStyle(color: _muted, fontSize: 11.5)),
          if (max > 1)
            Slider(
              key: const ValueKey('ws-slider'),
              min: 1,
              max: max.toDouble(),
              divisions: max - 1,
              value: total.clamp(1, max).toDouble(),
              activeColor: theme,
              label: '$total문항',
              onChanged: (v) => _setTotal(v.round()),
            ),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final p in cap.presets)
                ActionChip(
                  key: ValueKey('ws-preset-${p.total}'),
                  label: Text('${p.label} ${p.total}'),
                  visualDensity: VisualDensity.compact,
                  backgroundColor: total == p.total ? theme : Colors.white,
                  side: BorderSide(color: total == p.total ? theme : _line),
                  labelStyle: TextStyle(color: total == p.total ? Colors.white : _ink, fontSize: 12, fontWeight: FontWeight.w700),
                  onPressed: () => _setTotal(p.total),
                ),
            ],
          ),
          const SizedBox(height: 6),
          for (final k in WorksheetProblemKind.values)
            if (cap.maxFor(k) > 0) _kindRow(k),
        ],
      ),
    );
  }

  Widget _kindRow(WorksheetProblemKind k) {
    final v = counts[k] ?? 0;
    final m = cap.maxFor(k);
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        children: [
          Expanded(
            child: Text.rich(
              TextSpan(children: [
                TextSpan(text: k.label, style: const TextStyle(color: _ink, fontSize: 13, fontWeight: FontWeight.w700)),
                TextSpan(text: '  최대 $m', style: const TextStyle(color: _muted, fontSize: 11.5)),
              ]),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            key: ValueKey('ws-minus-${k.name}'),
            visualDensity: VisualDensity.compact,
            onPressed: v > 0 ? () => _bump(k, -1) : null,
            icon: const Icon(Icons.remove_circle_outline, size: 20),
          ),
          SizedBox(
            width: 30,
            child: Text('$v', key: ValueKey('ws-count-${k.name}'), textAlign: TextAlign.center, style: const TextStyle(color: _ink, fontSize: 14, fontWeight: FontWeight.w800)),
          ),
          IconButton(
            key: ValueKey('ws-plus-${k.name}'),
            visualDensity: VisualDensity.compact,
            onPressed: v < m && total < cap.maxTotal ? () => _bump(k, 1) : null,
            icon: Icon(Icons.add_circle_outline, size: 20, color: theme),
          ),
        ],
      ),
    );
  }
}
