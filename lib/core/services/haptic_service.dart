import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';

final hapticServiceProvider = Provider<HapticService>((ref) {
  return HapticService(ref);
});

class HapticService {
  HapticService(this._ref);

  final Ref _ref;

  bool get _enabled => _ref.read(vibrationEnabledProvider);

  Future<void> buttonTap() async {
    if (!_enabled) return;
    await HapticFeedback.lightImpact();
  }

  Future<void> correct() async {
    if (!_enabled) return;
    await HapticFeedback.mediumImpact();
  }

  Future<void> wrong() async {
    if (!_enabled) return;
    await HapticFeedback.heavyImpact();
  }
}
