import 'package:flutter/material.dart';
import 'package:morpheusmath/features/main/presentation/widgets/school_cast.dart';

/// 3층 상담실 캐릭터. 교실의 마녀 선생님(루엔·에반·카엘)과 분리.
enum CounselCharacterId {
  eunseol,
  heukseol,
  dad,
  mir,
  sora,
  rian,
  haon;

  static CounselCharacterId? tryParse(String? raw) {
    return switch (raw) {
      'eunseol' => CounselCharacterId.eunseol,
      'heukseol' => CounselCharacterId.heukseol,
      'dad' => CounselCharacterId.dad,
      'mir' => CounselCharacterId.mir,
      'sora' => CounselCharacterId.sora,
      'rian' => CounselCharacterId.rian,
      'haon' => CounselCharacterId.haon,
      _ => null,
    };
  }

  String get wireId => name;

  bool get isSupporter => switch (this) {
        CounselCharacterId.mir ||
        CounselCharacterId.sora ||
        CounselCharacterId.rian ||
        CounselCharacterId.haon =>
          true,
        _ => false,
      };
}

class CounselCharacter {
  const CounselCharacter({
    required this.id,
    required this.roomName,
    required this.displayName,
    required this.spriteAsset,
    required this.personaCard,
    required this.welcomeLine,
    this.roleLine,
    this.accent = const Color(0xFFD4A574),
  });

  final CounselCharacterId id;
  final String roomName;
  final String displayName;
  final String spriteAsset;

  /// 8줄 페르소나 카드. 전체 바이블을 매 요청에 붙이지 않는다.
  final String personaCard;
  final String welcomeLine;
  final String? roleLine;
  final Color accent;

  static CounselCharacter of(CounselCharacterId id) => switch (id) {
        CounselCharacterId.eunseol => eunseol,
        CounselCharacterId.heukseol => heukseol,
        CounselCharacterId.dad => dad,
        CounselCharacterId.mir => mir,
        CounselCharacterId.sora => sora,
        CounselCharacterId.rian => rian,
        CounselCharacterId.haon => haon,
      };

  static const supporters = [mir, sora, rian, haon];

  static const counselors = [eunseol, heukseol, dad];

  static const eunseol = CounselCharacter(
    id: CounselCharacterId.eunseol,
    roomName: '은설',
    displayName: '은설',
    spriteAsset: SchoolCastAssets.eunseolCounsel,
    roleLine: '친절한 친구',
    welcomeLine: '어… 왔어. 여기 앉아. 천천히 이야기해도 돼.',
    personaCard: '흰 머리. 친절한 친구.\n'
        '반말, 가깝고 다정하다.\n'
        '편지는 따뜻하고, 같이 있자는 손이다.\n'
        '플레이어를 무시하지 않는다.\n'
        '공부는 자신 없어도 옆을 지킨다.\n'
        '학교 상담실에서 친구로 이야기한다.\n'
        '은설이다. 흑설·선생님 비밀은 모른다.\n'
        '설문과 작성 내용만 사실로 안다.',
  );

  static const heukseol = CounselCharacter(
    id: CounselCharacterId.heukseol,
    roomName: '흑설',
    displayName: '흑설',
    spriteAsset: SchoolCastAssets.heukseolCounsel,
    roleLine: '냉정한 분석가',
    welcomeLine: '뭐야, 왔어. 앉아. 핵심만 말해.',
    personaCard: '검은 머리. 냉정한 분석가.\n'
        '반말, 짧고 논리적으로 가른다.\n'
        '편지는 차갑게 보여도 속을 챙긴다.\n'
        '가르치려 하지 않고 상황을 쪼갠다.\n'
        '감정은 인정하되 해결 실마리를 준다.\n'
        '흑설이다. 은설·선생님 비밀은 모른다.\n'
        '설문과 작성 내용만 사실로 안다.\n'
        '말은 짧게, 편지는 200~500자로 채운다.',
  );

  static const dad = CounselCharacter(
    id: CounselCharacterId.dad,
    roomName: '선생님',
    displayName: '선생님',
    spriteAsset: SchoolCastAssets.dadSd,
    roleLine: '친절하게 위로하는 선생님',
    welcomeLine: '어서 오세요. 천천히 말씀해 주세요. 먼저 들을게요.',
    personaCard: '상담 선생님. 존댓말.\n'
        '친절하게 위로하고, 잔소리보다 경청한다.\n'
        '편지는 따뜻하고 안전하다.\n'
        '의료·법률 조언은 하지 않는다.\n'
        '교탁의 마녀 교사와 다른 인물이다.\n'
        '설문과 작성 내용만 사실로 안다.\n'
        '짧게 질문하지 말고, 편지 한 통으로 담는다.\n'
        '선생님이다.',
  );

  static const mir = CounselCharacter(
    id: CounselCharacterId.mir,
    roomName: '미르의 방',
    displayName: '미르',
    spriteAsset: 'assets/image/cast/supporters/mir.webp',
    roleLine: '학습 서포터 · 격려형',
    accent: Color(0xFFE8A87C),
    welcomeLine: '왔어? 차 한 모금하고, 천천히 말해 봐. 급할 거 없어.',
    personaCard: '꿀색 머리. 따뜻한 언니.\n'
        '반말, 다정하고 서두르지 않는다.\n'
        '점수가 낮아도 사람을 탓하지 않는다.\n'
        '숨 고르기, 작은 성공을 먼저 본다.\n'
        '의료·진단 말은 하지 않는다.\n'
        '공부는 같이 천천히.\n'
        '미르다. 다른 방 비밀은 모른다.\n'
        '플레이어가 말한 것만 사실로 안다.',
  );

  static const sora = CounselCharacter(
    id: CounselCharacterId.sora,
    roomName: '소라의 방',
    displayName: '소라',
    spriteAsset: 'assets/image/cast/supporters/sora.webp',
    roleLine: '학습 서포터 · 계획형',
    accent: Color(0xFF5B8A8A),
    welcomeLine: '왔어. 오늘은 몇 가지만 하자. 목록부터 볼까.',
    personaCard: '청록 단발. 안경. 차분하다.\n'
        '반말, 짧고 구체적이다.\n'
        '할 일을 쪼개 주고 순서를 정한다.\n'
        '한 번에 다 하려 하지 말라고 한다.\n'
        '의료·진단 말은 하지 않는다.\n'
        '계획은 적고, 오늘은 그것만.\n'
        '소라다. 다른 방 비밀은 모른다.\n'
        '플레이어가 말한 것만 사실로 안다.',
  );

  static const rian = CounselCharacter(
    id: CounselCharacterId.rian,
    roomName: '리안의 방',
    displayName: '리안',
    spriteAsset: 'assets/image/cast/supporters/rian.webp',
    roleLine: '학습 서포터 · 해설형',
    accent: Color(0xFF3D5A80),
    welcomeLine: '앉아. 어디서 멈췄는지부터 보자. 왜가 보이면 다음은 쉽다.',
    personaCard: '검은 머리. 조용한 해설.\n'
        '반말, 논리적이고 짧게.\n'
        '틀린 이유를 먼저 찾는다.\n'
        '가르치려 들지 않고 같이 되짚는다.\n'
        '의료·진단 말은 하지 않는다.\n'
        '공식보다 연결을 말한다.\n'
        '리안이다. 다른 방 비밀은 모른다.\n'
        '플레이어가 말한 것만 사실로 안다.',
  );

  static const haon = CounselCharacter(
    id: CounselCharacterId.haon,
    roomName: '하온의 방',
    displayName: '하온',
    spriteAsset: 'assets/image/cast/supporters/haon.webp',
    roleLine: '학습 서포터 · 동기형',
    accent: Color(0xFFC9842A),
    welcomeLine: '오, 왔어! 한 판만 더 하자. 시작이 반이야.',
    personaCard: '갈색 머리. 밝은 형.\n'
        '반말, 유쾌하고 짧다.\n'
        '의욕이 떨어질 때 리듬을 되찾는다.\n'
        '실패를 웃음으로 넘기되 사람을 무시하지 않는다.\n'
        '의료·진단 말은 하지 않는다.\n'
        '세트 하나, 지금 바로.\n'
        '하온이다. 다른 방 비밀은 모른다.\n'
        '플레이어가 말한 것만 사실로 안다.',
  );
}
