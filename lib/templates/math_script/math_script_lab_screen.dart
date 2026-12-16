/// 실험소: 대본 목록 → 고르면 템플릿으로 재생, 검사 결과(오류 · 경고) 목록.
///
/// 개발자 계정에게만 보이게 하는 것은 진입 버튼(3층 교무실)이 한다. 이 화면은 계정을 모른다.
library;

import 'package:flutter/material.dart';

import 'math_script_model.dart';
import 'math_script_parser.dart';
import 'math_script_player.dart';
import 'math_script_source.dart';
import 'math_script_step_view.dart';

/// 목록에 올린 대본 하나(원문 + 검사 결과).
class LabScript {
  LabScript(this.entry, this.text, this.script);
  final ScriptEntry entry;
  final String text;
  final MathScript script;
}

class MathScriptLabScreen extends StatefulWidget {
  const MathScriptLabScreen({super.key, this.source, this.legacyPlayer = false});

  /// true 면 예전 임시 재생기([MathScriptPlayer])로 연다(예비). 기본은 고등 수학학습소 개념 틀.
  final bool legacyPlayer;

  /// 비우면 assets/math_script/ 를 읽는다(테스트는 [MemoryScriptSource]).
  final ScriptSource? source;

  @override
  State<MathScriptLabScreen> createState() => _MathScriptLabScreenState();
}

class _MathScriptLabScreenState extends State<MathScriptLabScreen> {
  late final ScriptSource source = widget.source ?? AssetScriptSource();
  late Future<List<LabScript>> future = _load();

  Future<List<LabScript>> _load() async {
    final entries = await source.list();
    final out = <LabScript>[];
    for (final e in entries) {
      final text = await source.read(e.id);
      out.add(LabScript(e, text, parseMathScript(text)));
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('실험소 · 수학 대본'),
        actions: [
          IconButton(
            key: const ValueKey('ms-lab-reload'),
            tooltip: '다시 읽기',
            onPressed: () => setState(() => future = _load()),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: FutureBuilder<List<LabScript>>(
        future: future,
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('대본을 읽지 못했어요: ${snap.error}'));
          }
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final list = snap.data!;
          if (list.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  '대본이 없어요.\nassets/math_script/ 에 .txt 대본을 넣고 pubspec.yaml 의 assets 에 '
                  'assets/math_script/ 를 적어 주세요.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (_, i) => _tile(context, list[i]),
          );
        },
      ),
    );
  }

  Widget _tile(BuildContext context, LabScript l) {
    final s = l.script;
    final ok = s.ok;
    return Card(
      child: ListTile(
        key: ValueKey('ms-lab-item-${l.entry.fileName}'),
        leading: Icon(ok ? Icons.check_circle_rounded : Icons.error_rounded,
            color: ok ? Colors.green : Colors.red),
        title: Text(s.title.isEmpty ? l.entry.fileName : s.title,
            style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text('${l.entry.fileName} · ${s.pages.length}쪽 · 대사 ${s.stepCount}개'
            ' · 오류 ${s.errorCount} · 경고 ${s.warningCount}'),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => MathScriptLabViewer(l: l, legacyPlayer: widget.legacyPlayer),
          ),
        ),
      ),
    );
  }
}

class MathScriptLabViewer extends StatelessWidget {
  const MathScriptLabViewer({super.key, required this.l, this.legacyPlayer = false});
  final LabScript l;
  final bool legacyPlayer;

  void _showIssues(BuildContext context, MathScript s, List<String> lines) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _IssueSheet(script: s, lines: lines),
    );
  }

  Widget _issueButton(BuildContext context, MathScript s, List<String> lines) => TextButton.icon(
        key: const ValueKey('ms-issues'),
        onPressed: () => _showIssues(context, s, lines),
        icon: Icon(
          s.ok ? Icons.check_circle_outline_rounded : Icons.error_outline_rounded,
          color: s.ok ? Colors.green : Colors.red,
        ),
        label: Text('오류 ${s.errorCount} · 경고 ${s.warningCount}'),
      );

  Widget _banner(MathScript s) => Container(
        key: const ValueKey('ms-error-banner'),
        width: double.infinity,
        color: const Color(0xFFFFEBEE),
        padding: const EdgeInsets.all(10),
        child: Text(
          '오류 ${s.errorCount}개가 있어요. 고친 뒤 목록에서 다시 읽기를 눌러 주세요. '
          '(아래는 읽은 부분까지만 보여 줘요)',
          style: const TextStyle(color: Color(0xFFB71C1C), fontWeight: FontWeight.w700),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final s = l.script;
    final lines = l.text.replaceAll('\r\n', '\n').split('\n');
    if (legacyPlayer) return _legacy(context, s, lines);
    // 학습소 개념 틀은 자기 위쪽 줄(뒤로 · 제목)을 가지고 있어서, 검사 단추는 얇은 줄로 위에 붙인다.
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            SizedBox(
              height: 36,
              child: Align(alignment: Alignment.centerRight, child: _issueButton(context, s, lines)),
            ),
            if (!s.ok) _banner(s),
            Expanded(child: MathScriptStepView(script: s)),
          ],
        ),
      ),
    );
  }

  Widget _legacy(BuildContext context, MathScript s, List<String> lines) {
    return Scaffold(
      appBar: AppBar(
        title: Text(s.title.isEmpty ? l.entry.fileName : s.title,
            style: const TextStyle(fontSize: 16)),
        actions: [_issueButton(context, s, lines)],
      ),
      body: s.ok
          ? MathScriptPlayer(script: s)
          : Column(
              children: [
                _banner(s),
                Expanded(child: MathScriptPlayer(script: s)),
              ],
            ),
    );
  }
}

class _IssueSheet extends StatelessWidget {
  const _IssueSheet({required this.script, required this.lines});
  final MathScript script;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final issues = script.issues;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
        child: issues.isEmpty
            ? const Padding(
                padding: EdgeInsets.all(24),
                child: Text('검사 결과: 이상 없음', key: ValueKey('ms-no-issues')),
              )
            : ListView.separated(
                key: const ValueKey('ms-issue-list'),
                shrinkWrap: true,
                padding: const EdgeInsets.all(12),
                itemCount: issues.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final it = issues[i];
                  final src = it.line > 0 && it.line <= lines.length ? lines[it.line - 1].trim() : '';
                  return ListTile(
                    dense: true,
                    leading: Icon(it.isError ? Icons.error_rounded : Icons.warning_amber_rounded,
                        color: it.isError ? Colors.red : Colors.orange),
                    title: Text('${it.line > 0 ? '${it.line}줄 ' : ''}${it.message}'),
                    subtitle: src.isEmpty ? null : Text(src, maxLines: 2, overflow: TextOverflow.ellipsis),
                  );
                },
              ),
      ),
    );
  }
}
