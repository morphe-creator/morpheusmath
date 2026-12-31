import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/constants/star_economy.dart';
import 'package:morpheusmath/core/constants/star_ledger_category.dart';
import 'package:morpheusmath/core/firebase/firebase_bootstrap.dart';
import 'package:morpheusmath/core/services/family_access_policy.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/core/services/teacher_entitlement.dart';
import 'package:morpheusmath/core/widgets/cosmic_dialog_shell.dart';
import 'package:morpheusmath/core/services/wallet_star_gate.dart';
import 'package:morpheusmath/features/math_training/data/gamification_repository.dart';
import 'package:morpheusmath/features/math_training/services/math_worksheet_exporter.dart';

import 'content_download_offline.dart';
import 'content_download_policy.dart';
import 'content_download_service.dart';

/// 선생님 구독(teacher_monthly, 테스트 오버라이드 포함) 또는 관리자면 Word도 받는다.
/// 숙제 보내기 등 선생님 도구와 같은 판정([TeacherEntitlement.canUseTeacherTools])을 쓴다.
bool contentDownloadIsTeacher(WidgetRef ref) {
  final email = ref.read(googleAccountProvider)?.email ??
      ref.read(googleAuthServiceProvider).currentAccount?.email;
  return TeacherEntitlement.canUseTeacherTools(
    email,
    ref.read(sharedPreferencesProvider),
  );
}

/// 결과: 기기에 저장된 파일. 취소·실패면 null(안내는 이 함수가 띄운다).
Future<File?> runContentDownload({
  required BuildContext context,
  required WidgetRef ref,
  required ContentFile file,
  StarLedgerCategory category = StarLedgerCategory.other,
  ContentDownloadService? service,
}) async {
  void snack(String m) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
    }
  }

  if (!FirebaseBootstrap.isReady) {
    snack('서버에 연결할 수 없습니다. 잠시 뒤 다시 시도해 주세요.');
    return null;
  }
  if (FamilyAccessPolicy.isRestrictedAge &&
      !FamilyAccessPolicy.onlineDataAllowed) {
    snack('보호자 동의가 계정에 연결된 뒤 파일을 받을 수 있어요.');
    return null;
  }
  final svc = service ?? ContentDownloadService();
  if (svc.uid == null) {
    snack('파일을 받으려면 로그인해 주세요.');
    return null;
  }

  try {
    final info = await svc.serverInfo(file);
    final cached = await svc.cachedSha(file, expectedSize: info.size);
    final record = await svc.readRecord(file);
    final action = decideContentDownload(
      serverSha: info.sha,
      cachedSha: cached,
      record: record,
    );

    File source;
    if (!action.needsDownload) {
      source = await svc.cachedFile(file);
    } else {
      if (action == ContentDownloadAction.paidRedownload) {
        if (!context.mounted) return null;
        final ok = await _confirmPaid(context, ref, file, action.yellowCost);
        if (!ok) return null;
      }
      source = await svc.download(file, sha: info.sha, size: info.size);
      if (action == ContentDownloadAction.paidRedownload) {
        if (!context.mounted) return null;
        // 받기에 성공한 뒤에만 차감한다.
        final spent = await WalletStarGate.trySpend(
          context: context,
          ref: ref,
          cost: action.yellowCost,
          actionLabel: '${file.title} 다시 받기',
          kind: StarKind.yellow,
          category: category,
          contentId: file.recordId,
        );
        if (!spent) return null;
      }
      await svc.writeRecord(
        file,
        sha: info.sha,
        previous: record,
        paid: action == ContentDownloadAction.paidRedownload,
      );
    }

    // 사용자가 찾기 쉬운 저장 폴더로 복사한다.
    final dir = await MathWorksheetExporter.preferredSaveDirectory();
    if (!await dir.exists()) await dir.create(recursive: true);
    final out = File('${dir.path}${Platform.pathSeparator}${file.displayName}');
    await source.copy(out.path);
    return out;
  } catch (e) {
    if (isContentDownloadOfflineError(e)) {
      if (!context.mounted) return null;
      final retry = await showContentDownloadOfflineDialog(context);
      if (retry && context.mounted) {
        return runContentDownload(
          context: context,
          ref: ref,
          file: file,
          category: category,
          service: svc,
        );
      }
      return null;
    }
    snack('파일 받기 실패: $e');
    return null;
  }
}

Future<bool> _confirmPaid(
  BuildContext context,
  WidgetRef ref,
  ContentFile file,
  int cost,
) async {
  final bal = ref.read(gamificationRepositoryProvider).starsOf(StarKind.yellow);
  final enough = bal >= cost;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => CosmicDialogShell(
      title: '다시 받기',
      accentColor: StarKind.yellow.color,
      maxWidth: 400,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('취소'),
        ),
        FilledButton(
          onPressed: enough ? () => Navigator.pop(ctx, true) : null,
          style: FilledButton.styleFrom(
            backgroundColor: StarKind.yellow.color,
            foregroundColor: Colors.black87,
          ),
          child: Text('노랑별 $cost개로 받기'),
        ),
      ],
      child: Text(
        '이 파일은 이미 한 번 받았습니다.\n'
        '다시 받으면 노랑별 $cost개가 사용됩니다. (보유 $bal개)\n'
        '${enough ? '받기에 성공한 뒤에 차감됩니다.' : '노랑별이 부족합니다. 상점에서 충전한 뒤 다시 시도해 주세요.'}',
        style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.45),
      ),
    ),
  );
  return ok == true;
}
