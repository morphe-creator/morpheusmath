/// Cumulative realized trade performance, separate from the player's cash.
class SailVoyageProgress {
  const SailVoyageProgress({this.net = 0, this.level2Unlocked = false});

  // Initial balancing value; the same target is displayed in the voyage panel.
  static const level2Target = 500;
  final int net;
  final bool level2Unlocked;
  int get level => level2Unlocked ? 2 : 1;

  SailVoyageProgress record(int change) {
    final sum = net + change;
    return SailVoyageProgress(
      net: sum,
      level2Unlocked: level2Unlocked || sum >= level2Target,
    );
  }

  Map<String, dynamic> toJson() => {'net': net, 'lv2': level2Unlocked};

  factory SailVoyageProgress.fromJson(Map<String, dynamic> json) {
    final net = (json['net'] as num?)?.toInt() ?? 0;
    return SailVoyageProgress(
      net: net,
      level2Unlocked: json['lv2'] == true || net >= level2Target,
    );
  }
}
