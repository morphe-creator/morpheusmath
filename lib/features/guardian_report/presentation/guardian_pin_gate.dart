import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/features/guardian_report/data/guardian_pin_repository.dart';

/// 보호자 리포트 4자리 PIN 설정 / 잠금 해제 게이트.
class GuardianPinGate extends ConsumerStatefulWidget {
  const GuardianPinGate({
    super.key,
    required this.onUnlocked,
  });

  final VoidCallback onUnlocked;

  @override
  ConsumerState<GuardianPinGate> createState() => _GuardianPinGateState();
}

class _GuardianPinGateState extends ConsumerState<GuardianPinGate> {
  String _entry = '';
  static int _failCount = 0;
  static DateTime? _lockedUntil;
  String? _firstPinForSetup;
  String? _errorText;

  bool get _hasPin => ref.read(guardianPinRepositoryProvider).hasPin;

  void _onDigit(String d) {
    final lockedUntil = _lockedUntil;
    if (lockedUntil != null && DateTime.now().isBefore(lockedUntil)) {
      setState(() {
        _errorText = '잠시 후 다시 입력해 주세요.';
      });
      return;
    }
    if (_entry.length >= 4) return;
    setState(() {
      _errorText = null;
      _entry += d;
    });
    if (_entry.length == 4) {
      _handleComplete(_entry);
    }
  }

  void _onBackspace() {
    if (_entry.isEmpty) return;
    setState(() {
      _errorText = null;
      _entry = _entry.substring(0, _entry.length - 1);
    });
  }

  Future<void> _handleComplete(String code) async {
    final repo = ref.read(guardianPinRepositoryProvider);
    if (!repo.hasPin) {
      if (_firstPinForSetup == null) {
        setState(() {
          _firstPinForSetup = code;
          _entry = '';
        });
        return;
      }
      if (_firstPinForSetup != code) {
        setState(() {
          _firstPinForSetup = null;
          _entry = '';
          _errorText = '두 번 입력한 PIN이 달라요. 처음부터 다시 입력해 주세요.';
        });
        return;
      }
      await repo.setPin(code);
      if (mounted) widget.onUnlocked();
      return;
    }

    if (repo.verifyPin(code)) {
      _failCount = 0;
      _lockedUntil = null;
      widget.onUnlocked();
    } else {
      _failCount++;
      if (_failCount >= 5) {
        _lockedUntil = DateTime.now().add(const Duration(seconds: 30));
        _failCount = 0;
      }
      setState(() {
        _entry = '';
        _errorText = _lockedUntil != null && DateTime.now().isBefore(_lockedUntil!)
            ? 'PIN이 여러 번 틀렸어요. 30초 뒤에 다시 입력해 주세요.'
            : 'PIN이 일치하지 않아요. 다시 입력해 주세요.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final setupMode = !_hasPin;
    final title = setupMode
        ? (_firstPinForSetup == null
            ? '보호자 4자리 PIN을 설정해 주세요'
            : '확인을 위해 한 번 더 입력해 주세요')
        : '보호자 PIN 4자리를 입력해 주세요';

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Container(
          key: const ValueKey('guardian-pin-gate'),
          constraints: const BoxConstraints(maxWidth: 340),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE2DDD0)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x141D3557),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_rounded, color: Color(0xFF1D3557), size: 30),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1D3557),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < 4; i++)
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i < _entry.length
                            ? const Color(0xFF1D3557)
                            : const Color(0xFFE2E8F0),
                      ),
                    ),
                ],
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 8),
                Text(
                  _errorText!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFB91C1C),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  for (final d in const ['1', '2', '3', '4', '5', '6', '7', '8', '9'])
                    _PinKeyButton(label: d, onTap: () => _onDigit(d)),
                  const SizedBox(width: 72, height: 42),
                  _PinKeyButton(label: '0', onTap: () => _onDigit('0')),
                  SizedBox(
                    width: 72,
                    height: 42,
                    child: OutlinedButton(
                      key: const ValueKey('pin-key-back'),
                      onPressed: _onBackspace,
                      child: const Icon(Icons.backspace_outlined, size: 18),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PinKeyButton extends StatelessWidget {
  const _PinKeyButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      height: 42,
      child: FilledButton.tonal(
        key: ValueKey('pin-key-$label'),
        onPressed: onTap,
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFFF1F5F9),
          foregroundColor: const Color(0xFF1D3557),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
