/// 기억보관소에 자리를 둔 이야기 주인공.
/// ColorBurst 캐릭터는 이 목록에 넣지 않는다.
class MemoryCharacter {
  const MemoryCharacter({
    required this.id,
    required this.displayNameKo,
    this.slotOnly = false,
  });

  final String id;
  final String displayNameKo;

  /// true면 자리는 있으나 아직 수록된 화가 없다.
  final bool slotOnly;
}
