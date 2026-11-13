import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:morpheusmath/core/services/iap_service.dart';

/// 학습으로 들어가는 경로. 로비·상점·설정·친구는 여기 넣지 않는다.
abstract final class StoreCatalog {
  static bool isLearningPath(String location) {
    const prefixes = <String>[
      '/classroom',
      '/math',
      '/word-training',
      '/grammar-training',
      '/korean',
      '/children-learning',
      '/history',
      '/science',
      '/social',
      '/duel',
      '/ai-wrong-note',
    ];
    return prefixes.any(location.startsWith);
  }
}

/// 스토어에 상품이 없으면 학습실 대신 이 화면을 연다.
class StoreProductBlockScreen extends ConsumerWidget {
  const StoreProductBlockScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final iap = ref.watch(iapServiceProvider);
    final missing = iap.missingLearningProductIds.toList()..sort();
    return Scaffold(
      backgroundColor: const Color(0xFF1B2436),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    '학습실 문을 열 수 없습니다',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    '스토어에 아직 등록되지 않은 상품이 있습니다. '
                    '상품이 확인되기 전에는 교실과 문제 풀이로 들어가지 않습니다.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                      height: 1.45,
                    ),
                  ),
                  if (missing.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    Text(
                      '없는 상품: ${missing.join(', ')}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFFFFCC80),
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),
                  ],
                  const SizedBox(height: 22),
                  FilledButton(
                    onPressed: () => iap.queryProducts(),
                    child: const Text('다시 확인'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
