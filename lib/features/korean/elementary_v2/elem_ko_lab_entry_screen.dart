/// 국어학습실 「초등 국어학습소」의 실제 앱 연결.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass.dart';
import 'package:morpheusmath/core/learning_pass/learning_pass_sheet.dart';
import 'package:morpheusmath/features/learning_pass/new_classroom_learning_pass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/app_sound_apply.dart';
import 'package:morpheusmath/core/services/quiz_answer_sound.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/features/korean/elementary_v2/elem_ko_all.dart';
import 'package:morpheusmath/features/korean/elementary_v2/src/widgets/common.dart';

const _narrationKey = 'elem_ko_grade12_narration_enabled';
final _narrationProvider = NotifierProvider<_NarrationSetting, bool>(
  _NarrationSetting.new,
);

class _NarrationSetting extends Notifier<bool> {
  @override
  bool build() {
    try {
      return ref.read(sharedPreferencesProvider).getBool(_narrationKey) ?? true;
    } on UnimplementedError {
      return true;
    }
  }

  Future<void> setEnabled(bool enabled) async {
    state = enabled;
    try {
      await ref.read(sharedPreferencesProvider).setBool(_narrationKey, enabled);
    } on UnimplementedError {
      // Standalone previews can keep an in-memory setting.
    }
  }
}

class ElemKoLabEntryScreen extends ConsumerStatefulWidget {
  const ElemKoLabEntryScreen({super.key});

  @override
  ConsumerState<ElemKoLabEntryScreen> createState() => _ElemKoLabEntryState();
}

class _ElemKoLabEntryState extends ConsumerState<ElemKoLabEntryScreen> {
  late final _speaker = _CourseSpeaker(
    () => ref.read(wordTtsServiceProvider),
    () => ref.read(_narrationProvider),
  );

  Future<void> _showSoundSettings() => showDialog<void>(
    context: context,
    builder: (context) => Consumer(
      builder: (context, settings, _) => AlertDialog(
        title: const Text('소리 설정'),
        scrollable: true,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('닫기'),
          ),
        ],
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SwitchListTile(
              key: const ValueKey('elem-ko-bgm-switch'),
              contentPadding: EdgeInsets.zero,
              title: const Text('배경음'),
              value: settings.watch(backgroundMusicEnabledProvider),
              onChanged: (value) =>
                  applyBackgroundMusicEnabled(settings, value),
            ),
            SwitchListTile(
              key: const ValueKey('elem-ko-narration-switch'),
              contentPadding: EdgeInsets.zero,
              title: const Text('읽어주기'),
              value: settings.watch(_narrationProvider),
              onChanged: (value) {
                unawaited(
                  settings.read(_narrationProvider.notifier).setEnabled(value),
                );
                if (!value) unawaited(_speaker.stop());
              },
            ),
            SwitchListTile(
              key: const ValueKey('elem-ko-sfx-switch'),
              contentPadding: EdgeInsets.zero,
              title: const Text('정답·오답 효과음'),
              value: settings.watch(soundEffectsEnabledProvider),
              onChanged: (value) => applySoundEffectsEnabled(settings, value),
            ),
          ],
        ),
      ),
    ),
  );

  /// 학년군별 단원 순서(고르기 화면의 학기 탭 순서).
  static List<String> _unitIds(int band) => switch (band) {
    0 => [
      for (final t in kElemKo12AllTerms)
        for (final c in t.chapters) c.id,
    ],
    1 => [
      for (final t in kUpper34Terms)
        for (final u in t.units) u.id,
    ],
    _ => [
      for (final t in kUpper56Terms)
        for (final u in t.units) u.id,
    ],
  };

  /// 학년군마다 앞 2단원은 맛보기. 이후 단원은 이용권이 있어야 연다.
  Future<bool> _gate(int band, String unitId) async {
    final pass = elemKoreanPass(band, _unitIds(band));
    LearningPassCatalog.register(pass);
    if (!pass.containsUnit(unitId)) return true;
    return ensureLearningPassUnit(context, subject: pass, unitId: unitId);
  }

  @override
  Widget build(BuildContext context) {
    final narration = ref.watch(_narrationProvider);
    return Theme(
      data: ThemeData(
        fontFamily: 'ElemKoK',
        scaffoldBackgroundColor: kBg,
        useMaterial3: true,
        colorSchemeSeed: kGreen,
      ),
      child: Scaffold(
        backgroundColor: kBg,
        body: ElemKoNarrationScope(
          enabled: narration,
          child: ElemKoAllCourse(
            beforeOpen: _gate,
            onLeave: () => Navigator.of(context).maybePop(),
            speaker: _speaker,
            onAnswer: (correct) =>
                playQuizAnswerSoundFromContext(context, correct),
            lowerSoundButton: IconButton(
              key: const ValueKey('elem-ko-sound-settings'),
              tooltip: '소리 설정',
              color: const Color(0xFF173D67),
              onPressed: _showSoundSettings,
              icon: const Icon(Icons.tune_rounded),
            ),
          ),
        ),
      ),
    );
  }
}

class _CourseSpeaker implements ElemKoSpeaker {
  _CourseSpeaker(this._service, this._isEnabled);

  final WordTtsService Function() _service;
  final bool Function() _isEnabled;
  WordTtsService? _activeService;
  int _token = 0;

  @override
  Future<void> speak(String text) async {
    if (!_isEnabled()) return;
    final token = ++_token;
    final service = _activeService = _service();
    try {
      await service.speakKoreanWhile(
        text,
        () => token == _token && _isEnabled(),
      );
    } finally {
      if (token == _token) _activeService = null;
    }
  }

  @override
  Future<void> stop() async {
    _token++;
    final service = _activeService;
    _activeService = null;
    try {
      await service?.stop();
    } catch (_) {
      // The device's speech engine may already have finished.
    }
  }
}
