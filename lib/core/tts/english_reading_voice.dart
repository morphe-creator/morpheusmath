/// Speaker selection for English reading only. Never infer an unnamed person's gender.
library;

enum EnglishReadingRole { narrator, elia, boy, girl, guide, adultMale, adultFemale }

EnglishReadingRole readingRoleForSpeaker(String? speaker) {
  final s = (speaker ?? '').trim().toLowerCase();
  if (const {'엘리아','elia'}.contains(s)) return EnglishReadingRole.elia;
  if (const {'호롱이','호롱','horongi','horong','hollong'}.contains(s)) return EnglishReadingRole.guide;
  if (const {'jun','leo','doyun','남학생','남자아이','소년','boy','male student'}.contains(s)) return EnglishReadingRole.boy;
  if (const {'mina','hana','sora','seoyeon','여학생','여자아이','소녀','girl','female student'}.contains(s)) return EnglishReadingRole.girl;
  if (const {'mom','mother','woman','엄마','여자 선생님'}.contains(s)) return EnglishReadingRole.adultFemale;
  if (const {'dad','father','man','mr. kim','아빠','남자 선생님'}.contains(s)) return EnglishReadingRole.adultMale;
  return EnglishReadingRole.narrator;
}

String? readingVoiceGender(EnglishReadingRole role) => switch (role) {
  EnglishReadingRole.elia || EnglishReadingRole.girl || EnglishReadingRole.adultFemale => 'female',
  EnglishReadingRole.boy || EnglishReadingRole.adultMale => 'male',
  _ => null,
};

double readingVoicePitch(EnglishReadingRole role,{required bool nativeMatched}) => switch (role) {
  EnglishReadingRole.elia || EnglishReadingRole.girl => nativeMatched ? 1.12 : 1.18,
  EnglishReadingRole.boy => nativeMatched ? 1.07 : 0.83,
  EnglishReadingRole.guide => 1.32,
  EnglishReadingRole.adultMale => nativeMatched ? 1.0 : 0.87,
  EnglishReadingRole.adultFemale => nativeMatched ? 1.0 : 1.10,
  EnglishReadingRole.narrator => 1.0,
};

String normalizeReadingLocale(String s) => s.trim().toLowerCase().replaceAll('_','-');

/// Only select a voice when its language and gender are both known. Android
/// may expose opaque names without gender; those use pitch fallback, not a
/// guessed male/female label. Prefer available local voices then quality.
Map<String,String>? selectReadingNativeVoice(List<Map<String,String>> voices,
  {required String language, required EnglishReadingRole role}) {
  final wanted=readingVoiceGender(role);
  if(wanted==null) return null;
  final lang=normalizeReadingLocale(language);
  String? gender(Map<String,String> v) {
    final g=(v['gender']??'').trim().toLowerCase();
    if(g=='female'||g=='male') return g;
    final n=(v['name']??'').toLowerCase().split(RegExp(r'[^a-z]+'));
    if(n.contains('female')&&!n.contains('male')) return 'female';
    if(n.contains('male')&&!n.contains('female')) return 'male';
    // These named system voices are unambiguous; never guess opaque IDs.
    const female={'samantha','victoria','karen','moira','tessa','zira','jenny','aria','ana'};
    const male={'alex','daniel','fred','tom','david','guy','davis'};
    final f=n.any(female.contains), m=n.any(male.contains);
    if(f!=m) return f?'female':'male';
    return null;
  }
  int quality(Map<String,String> v) => switch ((v['quality']??'').toLowerCase()) {
    'very high'||'premium'=>3,'high'||'enhanced'=>2,'normal'=>1,_=>0,
  };
  final list=voices.where((v)=>(v['name']??'').isNotEmpty &&
    normalizeReadingLocale(v['locale']??'') == lang &&
    gender(v)==wanted &&
    !(v['features']??'').toLowerCase().contains('notinstalled')).toList();
  list.sort((a,b){
    final al=a['network_required']=='1'?1:0,bl=b['network_required']=='1'?1:0;
    if(al!=bl)return al.compareTo(bl);
    final q=quality(b).compareTo(quality(a));if(q!=0)return q;
    return a['name']!.compareTo(b['name']!);
  });
  if(list.isEmpty)return null;
  final v=list.first;
  return {'name':v['name']!,'locale':v['locale']!,if((v['identifier']??'').isNotEmpty)'identifier':v['identifier']!};
}
