import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/features/iq_lab/data/iq_item_bank.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_item.dart';
import 'package:morpheusmath/features/iq_lab/domain/iq_session.dart';
import 'package:morpheusmath/features/iq_lab/presentation/iq_question_view.dart';

class IqSessionScreen extends StatefulWidget {
  const IqSessionScreen({super.key, required this.args});

  final IqSessionArgs args;

  @override
  State<IqSessionScreen> createState() => _IqSessionScreenState();
}

class _IqSessionScreenState extends State<IqSessionScreen> {
  late final IqSession _session;
  int _index = 0;
  Timer? _timer;
  int? _remainingSeconds;

  static const _paper = Color(0xFFF4F0E6);
  static const _bar = Color(0xFF4A2C12);
  static const _barInk = Color(0xFFFFF3C4);
  static const _track = Color(0xFF7A4A24);
  static const _fill = Color(0xFFE8C36A);

  @override
  void initState() {
    super.initState();
    _session = IqItemBank.startSession(widget.args);
    if (widget.args.hasTimeLimit) {
      _remainingSeconds = widget.args.timeLimitSeconds;
      _timer = Timer.periodic(const Duration(seconds: 1), _onTick);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _onTick(Timer timer) {
    final left = _remainingSeconds;
    if (left == null) return;
    if (left <= 1) {
      timer.cancel();
      _remainingSeconds = 0;
      _finish();
      return;
    }
    setState(() => _remainingSeconds = left - 1);
  }

  IqItem get _item => _session.items[_index];

  void _pick(int choice) {
    _session.answer(_index, choice);
    if (_index + 1 == _session.length) {
      IqItemBank.extendAdaptiveSession(_session);
    }
    if (_index + 1 < _session.length) {
      setState(() => _index++);
      return;
    }
    _finish();
  }

  void _finish() {
    _timer?.cancel();
    if (!mounted) return;
    final result = _session.toResult();
    context.pushReplacement(AppRoutes.iqResult, extra: result);
  }

  String _clock(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final item = _item;
    final titleRight = _remainingSeconds == null
        ? ''
        : '  ${_clock(_remainingSeconds!)}';
    final progress = (_index + 1) / _session.length;
    return Scaffold(
      backgroundColor: _paper,
      appBar: AppBar(
        backgroundColor: _bar,
        foregroundColor: _barInk,
        elevation: 0,
        title: Text('문제 ${_index + 1}/${_session.length}$titleRight'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6),
          child: LinearProgressIndicator(
            key: const ValueKey('iq-progress-bar'),
            value: progress,
            minHeight: 6,
            backgroundColor: _track,
            color: _fill,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
          child: IqQuestionView(item: item, onPick: _pick),
        ),
      ),
    );
  }
}
