import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

final appUpdateRepositoryProvider = Provider<AppUpdateRepository>((ref) {
  return AppUpdateRepository();
});

class AppUpdateRepository {
  AppUpdateRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<AppUpdateInfo?> loadAvailableUpdate() async {
    try {
      final results = await Future.wait([
        _firestore.collection('appMeta').doc('release').get(),
        PackageInfo.fromPlatform(),
      ]);
      final snapshot = results[0] as DocumentSnapshot<Map<String, dynamic>>;
      final packageInfo = results[1] as PackageInfo;
      final data = snapshot.data();
      if (data == null) return null;
      final latestVersion = data['latestVersion'] as String?;
      final latestBuild = (data['latestBuild'] as num?)?.toInt() ?? 0;
      if (latestVersion == null || latestVersion.trim().isEmpty) return null;

      final current = AppVersion.parse(
        packageInfo.version,
        int.tryParse(packageInfo.buildNumber) ?? 0,
      );
      final latest = AppVersion.parse(latestVersion, latestBuild);
      if (latest.compareTo(current) <= 0) return null;

      return AppUpdateInfo(
        latestVersion: latest.versionString,
        latestBuild: latest.build,
        notes: data['releaseNotes'] as String?,
      );
    } catch (error, stackTrace) {
      debugPrint('AppUpdateRepository: $error\n$stackTrace');
      return null;
    }
  }
}

class AppUpdateInfo {
  const AppUpdateInfo({
    required this.latestVersion,
    required this.latestBuild,
    this.notes,
  });

  final String latestVersion;
  final int latestBuild;
  final String? notes;

  String get noticeKey => '$latestVersion+$latestBuild';
}

class AppVersion implements Comparable<AppVersion> {
  const AppVersion(this.parts, this.build);

  final List<int> parts;
  final int build;

  String get versionString {
    final values = List<int>.from(parts);
    while (values.length < 3) {
      values.add(0);
    }
    return values.take(3).join('.');
  }

  /// [rawVersion] may be `0.1.6` or `0.1.6+38`.
  /// A `+build` suffix is used when [build] is 0 or omitted.
  factory AppVersion.parse(String rawVersion, [int build = 0]) {
    final trimmed = rawVersion.trim();
    final plusIndex = trimmed.indexOf('+');
    var versionPart = trimmed;
    var parsedBuild = build;
    if (plusIndex >= 0) {
      versionPart = trimmed.substring(0, plusIndex);
      final suffix = int.tryParse(
        trimmed.substring(plusIndex + 1).replaceAll(RegExp(r'[^0-9]'), ''),
      );
      if (parsedBuild == 0 && suffix != null) {
        parsedBuild = suffix;
      }
    }
    final parts = versionPart
        .split('.')
        .map((part) => int.tryParse(part.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
        .toList();
    while (parts.length < 3) {
      parts.add(0);
    }
    return AppVersion(parts, parsedBuild);
  }

  @override
  int compareTo(AppVersion other) {
    for (var i = 0; i < 3; i++) {
      final result = parts[i].compareTo(other.parts[i]);
      if (result != 0) return result;
    }
    return build.compareTo(other.build);
  }
}
