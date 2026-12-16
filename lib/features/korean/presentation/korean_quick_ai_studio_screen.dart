import 'package:flutter/widgets.dart';
import 'package:morpheusmath/features/english/domain/quick_english_ai_models.dart';
import 'package:morpheusmath/features/english/presentation/english_quick_ai_studio_screen.dart';

/// 「빠른 비문학 분석」: 1층 로비 → 국어학습실 → 비문학 분석실 → ⚡ 빠른 비문학 분석.
///
/// 영어 빠른 AI 분석소와 같은 화면·AI 호출·Word/PDF 빌더를 비문학 설정으로 쓴다.
class KoreanQuickAiStudioScreen extends StatelessWidget {
  const KoreanQuickAiStudioScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const EnglishQuickAiStudioScreen(subject: QuickAiSubject.nonfiction);
}
