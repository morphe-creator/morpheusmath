/// 초등 사회 「호롱이 대화」 단원 원고 입력 형식 (UX v2 공용 템플릿).
///
/// 단원마다 그림 3장·그림 배치·첫인사·마무리 낱말만 적는다.
/// 이야기·질문·핵심 개념·예시·O/X 문항은 기존 단원 데이터([ElemSocialUnit])를 그대로 쓰고,
/// 공용 변환기(`elemSocialDialogFromSpec`)가 같은 형식의 대화 스텝으로 만든다.
/// 이 파일 형식은 `tool/gen_dialog_specs.py`가 `tool/dialog_content.py`에서 만들어 낸다.
library;

/// 단원 그림 1장.
class ElemSocDialogImage {
  const ElemSocDialogImage(this.file, this.caption);

  /// 파일 이름(확장자 포함). 예: `g4-soc-1_map_table.webp`.
  final String file;

  /// 그림 아래 한 줄 캡션(최대 20자).
  final String caption;
}

/// 한 단원의 대화 원고 입력.
class ElemSocDialogSpec {
  const ElemSocDialogSpec({
    required this.unitId,
    required this.assetDir,
    required this.images,
    required this.stepImage,
    required this.hello,
    required this.recap,
  });

  final String unitId;

  /// 예: `assets/images/elem_social/g4/unit01`.
  final String assetDir;

  /// 그림 3장. 첫 장은 첫인사·단원 표지에도 쓴다.
  final List<ElemSocDialogImage> images;

  /// 개념 5단계 → 그림 번호(0~2).
  final List<int> stepImage;

  /// 첫 스텝 둘째 줄(그림을 보며 말 걸기).
  final String hello;

  /// 마무리에서 되짚는 핵심 낱말(쉼표로 구분).
  final String recap;

  String assetAt(int i) => '$assetDir/${images[i].file}';

  List<String> get assets => [for (var i = 0; i < images.length; i++) assetAt(i)];
}
