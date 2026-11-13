import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

class KoreanSituationSpeechRecorder {
  KoreanSituationSpeechRecorder({AudioRecorder? recorder})
      : _recorder = recorder ?? AudioRecorder();

  final AudioRecorder _recorder;

  Future<String?> start(String questionId, {String kind = 'prompt'}) async {
    if (!await _recorder.hasPermission()) return null;
    final directory = await getApplicationDocumentsDirectory();
    final folder = Directory('${directory.path}/situation_speech');
    await folder.create(recursive: true);
    final path = '${folder.path}/$questionId-$kind.m4a';
    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.aacLc,
        sampleRate: 44100,
        numChannels: 1,
      ),
      path: path,
    );
    return path;
  }

  Future<String?> stop() => _recorder.stop();

  Future<void> dispose() => _recorder.dispose();
}
