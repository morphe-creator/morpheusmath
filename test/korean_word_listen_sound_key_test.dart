import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/features/korean/data/korean_word_listen_bank.dart';

void main() {
  test('받침 소리가 같은 낱말은 발음 열쇠가 같다', () {
    final key = KoreanWordListenBank.soundKey;
    expect(key('낫'), key('낮'));
    expect(key('낮'), key('낯'));
    expect(key('빗'), key('빛'));
    expect(key('부엌'), key('부억'));
    expect(key('닭'), key('닥'));
    expect(key('밭'), key('받'));
    expect(key('낮'), isNot(key('남')));
    expect(key('나비'), isNot(key('나무')));
  });
}
