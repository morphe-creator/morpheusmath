import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 나중에 선생님이 보낸 진단·학습 요청 개수를 붙이는 자리. 지금은 항상 0이다.
final lobbyTeacherRequestCountProvider = Provider<int>((ref) => 0);
