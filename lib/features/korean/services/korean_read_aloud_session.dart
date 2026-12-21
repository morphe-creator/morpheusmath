/// Cancels speech owned by an old question or a screen that has been left.
class KoreanReadAloudSession {
  KoreanReadAloudSession({
    required this.speak,
    required this.stopAudio,
    required this.onChanged,
  });

  final Future<void> Function(String, bool Function()) speak;
  final Future<void> Function() stopAudio;
  final void Function() onChanged;

  int _request = 0;
  bool _reading = false;
  bool _disposed = false;
  Future<void> _stopBarrier = Future<void>.value();

  bool get isReading => _reading;

  Future<void> play(String text) async {
    text = text.trim();
    if (_disposed || text.isEmpty) return;
    final request = ++_request;
    _reading = true;
    onChanged();
    bool current() => !_disposed && request == _request;

    try {
      await _stopBarrier;
      if (current()) await speak(text, current);
    } catch (_) {
      // Keep the activity usable without a system voice.
    } finally {
      if (current()) {
        _reading = false;
        onChanged();
      }
    }
  }

  void stop() {
    if (!_reading) return;
    ++_request;
    _reading = false;
    _stopBarrier = _stopBarrier.then((_) async {
      try {
        await stopAudio();
      } catch (_) {
        // Missing or already disconnected engines require no cleanup.
      }
    });
    if (!_disposed) onChanged();
  }

  void dispose() {
    _disposed = true;
    stop();
  }
}
