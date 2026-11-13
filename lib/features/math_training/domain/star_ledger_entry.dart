import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';

/// 별 원장 한 줄.
class StarLedgerEntry {
  const StarLedgerEntry({
    required this.at,
    required this.kind,
    required this.delta,
    required this.category,
    required this.labelKo,
    this.contentId,
  });

  final DateTime at;
  final StarKind kind;
  /// 음수=소모, 양수=충전/환급.
  final int delta;
  final StarLedgerCategory category;
  final String labelKo;
  final String? contentId;

  Map<String, dynamic> toJson() => {
        'at': at.toIso8601String(),
        'kind': kind.name,
        'delta': delta,
        'category': category.storageKey,
        'labelKo': labelKo,
        if (contentId != null && contentId!.isNotEmpty) 'contentId': contentId,
      };

  factory StarLedgerEntry.fromJson(Map<String, dynamic> json) {
    final kindName = json['kind']?.toString() ?? 'red';
    final kind = StarKind.values.firstWhere(
      (k) => k.name == kindName,
      orElse: () => StarKind.red,
    );
    return StarLedgerEntry(
      at: DateTime.tryParse(json['at']?.toString() ?? '') ?? DateTime.now(),
      kind: kind,
      delta: (json['delta'] as num?)?.toInt() ?? 0,
      category: StarLedgerCategory.fromStorageKey(json['category']?.toString()),
      labelKo: json['labelKo']?.toString() ?? '',
      contentId: json['contentId']?.toString(),
    );
  }
}
