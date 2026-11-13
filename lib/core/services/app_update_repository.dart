import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/app_launch_config.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';

final appUpdateRepositoryProvider = Provider<AppUpdateRepository>((ref) {
  return AppUpdateRepository(ref.watch(googleAuthServiceProvider));
});

class AppUpdateRepository {
  AppUpdateRepository(this._auth);

  final GoogleAuthService _auth;

  Future<AppUpdateInfo?> loadAvailableUpdate() async {
    if (!_auth.isSignedIn) return null;
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('appMeta')
          .doc('release')
          .get();
      final data = snapshot.data();
      if (data == null) return null;
      final latestVersion = data['latestVersion'] as String?;
      final latestBuild = (data['latestBuild'] as num?)?.toInt() ?? 0;
      if (latestVersion == null || latestVersion.trim().isEmpty) return null;

      final current = AppVersion.parse(
        AppLaunchConfig.appVersion,
        AppLaunchConfig.buildNumber,
      );
      final latest = AppVersion.parse(latestVersion, latestBuild);
      if (latest.compareTo(current) <= 0) return null;

      return AppUpdateInfo(
        latestVersion: latestVersion,
        latestBuild: latestBuild,
        notes: data['releaseNotes'] as String?,
        minimumVersion: data['minimumVersion'] as String?,
        minimumBuild: (data['minimumBuild'] as num?)?.toInt(),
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
    this.minimumVersion,
    this.minimumBuild,
  });

  final String latestVersion;
  final int latestBuild;
  final String? notes;
  final String? minimumVersion;
  final int? minimumBuild;

  String get noticeKey => '$latestVersion+$latestBuild';
}

class AppVersion implements Comparable<AppVersion> {
  const AppVersion(this.parts, this.build);

  final List<int> parts;
  final int build;

  factory AppVersion.parse(String rawVersion, int build) {
    final parts = rawVersion
        .split('.')
        .map((part) => int.tryParse(part.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
        .toList();
    while (parts.length < 3) {
      parts.add(0);
    }
    return AppVersion(parts, build);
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
