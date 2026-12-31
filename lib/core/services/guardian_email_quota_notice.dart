import 'package:flutter/material.dart';

enum GuardianEmailAvailability {
  available,
  daily,
  monthly,
  replyReserve,
  rate,
  cooldown,
  unavailable,
}

/// 서버 응답으로부터 보호자 동의 메일 발송 한도/재시도 상태를 파싱한다.
/// 클라이언트에서 자동 재시도나 권한 부여를 수행하지 않는다.
class GuardianEmailQuotaNotice {
  const GuardianEmailQuotaNotice(
    this.status, {
    this.serverNow,
    this.retryAt,
    this.remainingDaily,
    this.dailyLimit,
  });

  final GuardianEmailAvailability status;
  final DateTime? serverNow;
  final DateTime? retryAt;
  final int? remainingDaily;
  final int? dailyLimit;

  factory GuardianEmailQuotaNotice.fromServer(Map<String, Object?> response) {
    final status = switch (response['status']) {
      'available' => GuardianEmailAvailability.available,
      'daily' => GuardianEmailAvailability.daily,
      'monthly' => GuardianEmailAvailability.monthly,
      'replyReserve' => GuardianEmailAvailability.replyReserve,
      'rate' => GuardianEmailAvailability.rate,
      'cooldown' => GuardianEmailAvailability.cooldown,
      _ => GuardianEmailAvailability.unavailable,
    };
    DateTime? parse(Object? value) {
      if (value is! String ||
          !RegExp(r'^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d(?:\.\d+)?Z$')
              .hasMatch(value)) {
        return null;
      }
      return DateTime.tryParse(value);
    }

    int? parseInt(Object? value) =>
        value is num && value.isFinite ? value.toInt() : null;

    final now = parse(response['serverNow']);
    final reset = parse(response['retryAt']);
    if (now == null) {
      return const GuardianEmailQuotaNotice(
        GuardianEmailAvailability.unavailable,
      );
    }
    return GuardianEmailQuotaNotice(
      status,
      serverNow: now,
      retryAt: reset != null && reset.isAfter(now) ? reset : null,
      remainingDaily: parseInt(response['remainingDaily']),
      dailyLimit: parseInt(response['dailyLimit']),
    );
  }

  bool get blocked => status != GuardianEmailAvailability.available;

  static DateTime _kst(DateTime d) => d.toUtc().add(const Duration(hours: 9));

  String? get retryLabel {
    if (retryAt == null) return null;
    final d = _kst(retryAt!);
    String pad(int n) => n.toString().padLeft(2, '0');
    return '${d.year}년 ${d.month}월 ${d.day}일 ${pad(d.hour)}:${pad(d.minute)} (한국시간) 이후 다시 시도할 수 있어요.';
  }

  String get message {
    switch (status) {
      case GuardianEmailAvailability.available:
        return '';
      case GuardianEmailAvailability.daily:
        final n = serverNow == null ? null : _kst(serverNow!);
        final r = retryAt == null ? null : _kst(retryAt!);
        final tomorrow = n != null &&
            r != null &&
            DateTime.utc(r.year, r.month, r.day) ==
                DateTime.utc(n.year, n.month, n.day + 1);
        return tomorrow
            ? '오늘의 보호자 동의 메일 발송 한도에 도달했습니다. 내일 다시 시도해 주세요.'
            : '오늘의 보호자 동의 메일 발송 한도에 도달했습니다. 한도가 초기화된 뒤 다시 시도해 주세요.';
      case GuardianEmailAvailability.monthly:
        return '이번 달의 보호자 동의 메일 발송 한도에 도달했습니다. 한도가 초기화된 뒤 다시 시도해 주세요.';
      case GuardianEmailAvailability.replyReserve:
        return '이미 발송한 보호자 동의 메일의 답신을 처리하기 위해 새 요청을 잠시 제한하고 있습니다.';
      case GuardianEmailAvailability.rate:
        return '요청이 잠시 많습니다. 잠시 후 직접 다시 시도해 주세요.';
      case GuardianEmailAvailability.cooldown:
        return '방금 동의 메일을 보냈어요. 잠시 기다린 뒤 다시 보낼 수 있습니다.';
      case GuardianEmailAvailability.unavailable:
        return '현재 보호자 동의 메일 발송 가능 여부를 확인할 수 없습니다. 나중에 다시 확인해 주세요.';
    }
  }
}

/// 한도 초과/제한 안내 배너. 기존 학습·로컬 기록은 건드리지 않는다.
class GuardianEmailQuotaBanner extends StatelessWidget {
  const GuardianEmailQuotaBanner({super.key, required this.notice});

  final GuardianEmailQuotaNotice notice;

  @override
  Widget build(BuildContext context) {
    if (!notice.blocked) return const SizedBox.shrink();
    return Semantics(
      liveRegion: true,
      child: Card(
        color: const Color(0xFFFFF8E8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Color(0xFFE0C88A)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                notice.message,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF4A3600),
                ),
              ),
              if (notice.retryLabel != null) ...[
                const SizedBox(height: 4),
                Text(
                  notice.retryLabel!,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B5310),
                  ),
                ),
              ],
              const SizedBox(height: 4),
              const Text(
                '동의 전에도 기기 안에서 학습과 별 적립·사용은 그대로 이용할 수 있습니다.',
                style: TextStyle(fontSize: 12, color: Color(0xFF5A5A5A)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
