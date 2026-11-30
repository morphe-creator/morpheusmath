import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/social/presentation/social_study_chrome.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_catalog.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_models.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_placement_store.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_progress.dart';
import 'package:morpheusmath/features/staged_reading/data/staged_reading_routes.dart';
import 'package:morpheusmath/features/staged_reading/presentation/staged_reading_scaffold.dart';

/// 문장 완성 쓰기. 채점하지 않고 예시와 스스로 점검만 보여 준다.
class StagedReadingWritingScreen extends ConsumerStatefulWidget {
  const StagedReadingWritingScreen({
    super.key,
    required this.fieldId,
    required this.unitId,
  });

  final String fieldId;
  final String unitId;

  @override
  ConsumerState<StagedReadingWritingScreen> createState() =>
      _StagedReadingWritingScreenState();
}

class _StagedReadingWritingScreenState
    extends ConsumerState<StagedReadingWritingScreen> {
  final _controllers = <String, TextEditingController>{};
  final _showSample = <String, bool>{};
  StagedReadingUnit? _unit;
  var _loaded = false;

  @override
  void initState() {
    super.initState();
    final unit = StagedReadingCatalog.byId(widget.unitId);
    _unit = unit != null && unit.field == widget.fieldId ? unit : null;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final unit = _unit;
    if (unit == null) return;
    final prefs = ref.read(sharedPreferencesProvider);
    for (final writing in unit.writings) {
      final key = StagedReadingProgress.writingDraftKey(
        field: unit.field,
        writingId: writing.id,
      );
      _controllers[writing.id] = TextEditingController(
        text: prefs.getString(key) ?? '',
      );
      _showSample[writing.id] = false;
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _saveAndLeave() async {
    final unit = _unit;
    if (unit == null) return;
    final prefs = ref.read(sharedPreferencesProvider);
    for (final writing in unit.writings) {
      final key = StagedReadingProgress.writingDraftKey(
        field: unit.field,
        writingId: writing.id,
      );
      await prefs.setString(key, _controllers[writing.id]?.text ?? '');
    }
    if (!mounted) return;
    final pendingId = StagedReadingPlacementStore.pendingCueUnitId(prefs);
    final next = pendingId == null ? null : StagedReadingCatalog.byId(pendingId);
    if (next != null && next.field == unit.field && next.id != unit.id) {
      context.go(StagedReadingRoutes.unitOf(next.field, next.id, track: StagedReadingRoutes.trackOfContext(context)));
      return;
    }
    context.go(StagedReadingRoutes.stageOf(widget.fieldId, unit.stage, track: StagedReadingRoutes.trackOfContext(context)));
  }

  @override
  Widget build(BuildContext context) {
    final unit = _unit;
    if (unit == null) {
      return const StagedReadingScaffold(
        title: '생각 쓰기',
        body: Center(child: Text('단원을 찾지 못했어요.')),
      );
    }
    if (unit.writings.isEmpty) {
      return StagedReadingScaffold(
        title: '생각 쓰기',
        body: Center(
          child: TextButton(
            onPressed: () => context.go(
              StagedReadingRoutes.stageOf(widget.fieldId, unit.stage, track: StagedReadingRoutes.trackOfContext(context)),
            ),
            child: const Text('이 단원에는 쓰기 활동이 없어요. 목록으로'),
          ),
        ),
      );
    }

    return StagedReadingScaffold(
      title: '${unit.displayTitle} · 생각 쓰기',
      body: ListView(
        key: ValueKey('staged-reading-writing-${unit.id}'),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          for (final writing in unit.writings) ...[
            StagedReadingCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    writing.prompt,
                    style: const TextStyle(
                      color: SocialStudyChrome.ink,
                      fontWeight: FontWeight.w800,
                      height: 1.45,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    key: ValueKey('staged-reading-writing-field-${writing.id}'),
                    controller: _controllers[writing.id],
                    minLines: 5,
                    maxLines: 10,
                    decoration: InputDecoration(
                      hintText: writing.starter,
                      filled: true,
                      fillColor: SocialStudyChrome.paper,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: SocialStudyChrome.line,
                        ),
                      ),
                    ),
                  ),
                  if (writing.sampleAnswer.trim().isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton(
                        onPressed: () {
                          setState(() {
                            _showSample[writing.id] =
                                !(_showSample[writing.id] ?? false);
                          });
                        },
                        child: Text(
                          (_showSample[writing.id] ?? false)
                              ? '예시 가리기'
                              : '예시 보기',
                        ),
                      ),
                    ),
                    if (_showSample[writing.id] ?? false)
                      Text(
                        writing.sampleAnswer,
                        style: const TextStyle(
                          color: SocialStudyChrome.inkSoft,
                          height: 1.45,
                        ),
                      ),
                  ],
                  if (writing.selfCheckHint.trim().isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      writing.selfCheckHint,
                      style: const TextStyle(
                        color: SocialStudyChrome.inkSoft,
                        height: 1.45,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          FilledButton(
            key: ValueKey('staged-reading-writing-save-${unit.id}'),
            style: FilledButton.styleFrom(
              backgroundColor: SocialStudyChrome.seal,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: _saveAndLeave,
            child: const Text('저장하고 다음으로'),
          ),
        ],
      ),
    );
  }
}
