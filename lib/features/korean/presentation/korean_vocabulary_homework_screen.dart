import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_homework.dart';
import 'package:morpheusmath/features/korean/data/korean_vocabulary_training.dart';
import 'package:morpheusmath/features/korean/presentation/korean_vocabulary_unit_screen.dart';
import 'package:morpheusmath/features/social/data/school_record_service.dart';
import 'package:morpheusmath/features/social/domain/homework_models.dart';

/// 숙제 목록에서 연 국어 어휘 묶음.
class KoreanVocabularyHomeworkScreen extends ConsumerStatefulWidget {
  const KoreanVocabularyHomeworkScreen({required this.stageId, super.key});

  final String stageId;

  @override
  ConsumerState<KoreanVocabularyHomeworkScreen> createState() =>
      _KoreanVocabularyHomeworkScreenState();
}

class _KoreanVocabularyHomeworkScreenState
    extends ConsumerState<KoreanVocabularyHomeworkScreen> {
  KoreanVocabularyTrainingBand? _band;
  KoreanVocabularyTreeUnit? _unit;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final entries = await KoreanVocabularyTrainingRepository.load();
      final found = KoreanVocabularyHomework.findUnit(entries, widget.stageId);
      if (!mounted) return;
      setState(() {
        if (found == null) {
          _error = '이 어휘 묶음을 찾지 못했어.';
          return;
        }
        _band = found.band;
        _unit = found.unit;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = '어휘 자료를 불러오지 못했어.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final band = _band;
    final unit = _unit;
    if (band != null && unit != null) {
      return KoreanVocabularyUnitScreen(
        band: band,
        unit: unit,
        onPracticeFinished: (correct, total) {
          unawaited(
            recordSchoolLesson(
              ref,
              subject: HomeworkSubject.koreanVocab.wire,
              stageId: widget.stageId,
              correct: correct,
              total: total,
            ),
          );
        },
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('국어 어휘 숙제')),
      body: Center(
        child: _error == null
            ? const CircularProgressIndicator()
            : Text(_error!, style: const TextStyle(color: Color(0xFF12345B))),
      ),
    );
  }
}
