/// 「대항해 모페 거상」 서버 레벨 기록 준비(Patch 3, 클라이언트 구조만).
///
/// 로컬 개방과 서버 확정을 나눠요. 레벨은 클라이언트에서 먼저 열고
/// 플레이를 끊지 않되, 공식 클리어·랭킹·보상·역할 콘텐츠 입장은 서버
/// 검증 뒤에 허용해요. 이 파일은 서버 배포 없이 기록 구조와 상태 전이만
/// 준비해요. 실제 제출은 이후 패치에서 Cloud Functions가 맡고,
/// 클라이언트는 공식 기록을 직접 쓰지 못해요.
///
/// 기록에는 이메일·실명·학교·학년·학습 단원 상세·위치·기기 식별자를
/// 넣지 않아요.
library;

/// 서버 검증 상태. 로컬 개방은 이 상태와 무관하게 먼저 이뤄져요.
enum SailLevelRecordStatus { local, pending, verified, rejected }

extension SailLevelRecordStatusText on SailLevelRecordStatus {
  String get label => switch (this) {
        SailLevelRecordStatus.local => '로컬 기록',
        SailLevelRecordStatus.pending => '공식 기록 확인 대기',
        SailLevelRecordStatus.verified => '공식 기록 확인 완료',
        SailLevelRecordStatus.rejected => '공식 기록 반려',
      };
}

/// 레벨 클리어 한 건의 기록. 서버 제출 payload의 원본이에요.
class SailLevelRecord {
  const SailLevelRecord({
    required this.attemptId,
    required this.clearedLevel,
    required this.unlockedLevel,
    required this.rulesVersion,
    required this.levelProfit,
    required this.netAssets,
    required this.debt,
    required this.settledVoyages,
    required this.usedVariables,
    required this.createdMs,
    this.status = SailLevelRecordStatus.pending,
  });

  /// 시도 식별자(개인 정보 없이 결정론적으로 만들어요).
  final String attemptId;

  /// 클리어한 레벨(1~4). Lv4 클리어면 4예요.
  final int clearedLevel;

  /// 이 기록으로 열린 레벨. Lv4 클리어면 4로 유지돼요.
  final int unlockedLevel;

  final int rulesVersion;

  /// 레벨 수익 = 순자산 − 레벨 시작 순자산 − 외부 투입금.
  final int levelProfit;
  final int netAssets;
  final int debt;
  final int settledVoyages;

  /// 그 레벨에서 실제로 쓴 변수 이름들.
  final List<String> usedVariables;

  final int createdMs;
  final SailLevelRecordStatus status;

  SailLevelRecord copyWith({SailLevelRecordStatus? status}) => SailLevelRecord(
        attemptId: attemptId,
        clearedLevel: clearedLevel,
        unlockedLevel: unlockedLevel,
        rulesVersion: rulesVersion,
        levelProfit: levelProfit,
        netAssets: netAssets,
        debt: debt,
        settledVoyages: settledVoyages,
        usedVariables: usedVariables,
        createdMs: createdMs,
        status: status ?? this.status,
      );

  /// 서버에 제출할 payload. 개인 식별 정보는 포함하지 않아요.
  Map<String, dynamic> toServerPayload() => {
        'attemptId': attemptId,
        'clearedLevel': clearedLevel,
        'unlockedLevel': unlockedLevel,
        'rulesVersion': rulesVersion,
        'levelProfit': levelProfit,
        'netAssets': netAssets,
        'debt': debt,
        'settledVoyages': settledVoyages,
        'usedVariables': usedVariables,
        'createdMs': createdMs,
      };

  Map<String, dynamic> toJson() => {
        ...toServerPayload(),
        'status': status.name,
      };

  factory SailLevelRecord.fromJson(Map<String, dynamic> j) => SailLevelRecord(
        attemptId: j['attemptId'] as String? ?? '',
        clearedLevel: ((j['clearedLevel'] as num?)?.toInt() ?? 1).clamp(1, 4).toInt(),
        unlockedLevel: ((j['unlockedLevel'] as num?)?.toInt() ?? 1).clamp(1, 4).toInt(),
        rulesVersion: (j['rulesVersion'] as num?)?.toInt() ?? 1,
        levelProfit: (j['levelProfit'] as num?)?.toInt() ?? 0,
        netAssets: (j['netAssets'] as num?)?.toInt() ?? 0,
        debt: (j['debt'] as num?)?.toInt() ?? 0,
        settledVoyages: ((j['settledVoyages'] as num?)?.toInt() ?? 0).clamp(0, 1 << 30).toInt(),
        usedVariables: [
          for (final v in ((j['usedVariables'] as List?) ?? const []))
            if (v is String) v,
        ],
        createdMs: (j['createdMs'] as num?)?.toInt() ?? 0,
        status: SailLevelRecordStatus.values.firstWhere(
          (s) => s.name == j['status'],
          orElse: () => SailLevelRecordStatus.local,
        ),
      );
}

/// 개인 정보 없는 결정론적 시도 ID.
String sailLevelAttemptId({
  required int clearedLevel,
  required int seasonNo,
  required int settledVoyages,
  required int netAssets,
  required int createdMs,
}) {
  var h = 0x811c9dc5;
  for (final c in 'lv$clearedLevel-$seasonNo-$settledVoyages-$netAssets-$createdMs'.codeUnits) {
    h = ((h ^ c) * 0x01000193) & 0xFFFFFFFF;
  }
  return 'sail-lv$clearedLevel-${h.toRadixString(16).padLeft(8, '0')}';
}
