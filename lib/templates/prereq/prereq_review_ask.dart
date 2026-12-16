/// 선수 개념 복습 묻기(공용): 개념정리 「시작」을 누르면 호롱이가 「관련 개념을 복습하고 갈까요?」를 O/X 로 묻는다.
///
/// - O → 준비 개념 확인 후 개념정리, X → 바로 개념정리. 창 바깥을 누르면 null(아무것도 하지 않음).
/// - 이건 「예/아니오」 질문이라 한 번 누르면 바로 정해진다. 사회 · 과학 문항의
///   「같은 보기를 두 번 눌러 확정」 규칙은 **답을 채점하는 문항**에만 쓰고, 여기에는 쓰지 않는다.
/// - 대단원마다 한 번만 묻는다([PrereqAskStore]). 다시 보고 싶으면 노드 아래 「준비 n/m」 단추.
/// - 지금은 개념정리용 선수 개념만 묻는다(레벨 2 이상 추가 선수 개념은 아직 없음).
library;

import 'package:flutter/material.dart';
import 'package:morpheusmath/features/math_training/elementary/presentation/elem_hollong.dart';
import 'package:morpheusmath/features/science/presentation/mech_energy/ey_chrome.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 「이미 물어봤는지」만 저장한다(진도 · 별 · 체크 키는 건드리지 않는다).
class PrereqAskStore {
  PrereqAskStore(this._prefs, {this.prefix = 'elem_prereq_v1:ask:'});
  final SharedPreferences _prefs;
  final String prefix;

  String key(String unitId) => '$prefix$unitId';
  bool asked(String unitId) => _prefs.getBool(key(unitId)) ?? false;
  Future<void> markAsked(String unitId) => _prefs.setBool(key(unitId), true);
}

Future<bool?> showPrereqReviewAsk({
  required BuildContext context,
  required String unitId,
  required String unitTitle,
  required int count,
}) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) => Theme(
      data: EyChrome.theme(Theme.of(ctx)),
      child: Dialog(
        key: ValueKey('prereq-ask-$unitId'),
        backgroundColor: EyChrome.paperCard,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: EyChrome.line)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const ElemHollongAvatar(size: 56),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '관련 개념을 복습하고 갈까요?',
                            key: ValueKey('prereq-ask-title'),
                            style: TextStyle(color: EyChrome.ink, fontSize: 19, fontWeight: FontWeight.w900, height: 1.25),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '「$unitTitle」에 필요한 준비 개념 $count가지',
                            style: const TextStyle(color: EyChrome.inkSoft, fontSize: 15, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(child: _OxButton(keyName: 'prereq-ask-o', mark: 'O', label: '복습하고 갈게요', onTap: () => Navigator.of(ctx).pop(true))),
                    const SizedBox(width: 12),
                    Expanded(child: _OxButton(keyName: 'prereq-ask-x', mark: 'X', label: '바로 시작할게요', onTap: () => Navigator.of(ctx).pop(false))),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _OxButton extends StatelessWidget {
  const _OxButton({required this.keyName, required this.mark, required this.label, required this.onTap});
  final String keyName, mark, label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: EyChrome.paperCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: const BorderSide(color: EyChrome.seal, width: 1.6)),
        child: InkWell(
          key: ValueKey(keyName),
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(mark, style: const TextStyle(color: EyChrome.seal, fontSize: 28, fontWeight: FontWeight.w900)),
                    const SizedBox(width: 8),
                    Text(label, style: const TextStyle(color: EyChrome.ink, fontSize: 16, fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
