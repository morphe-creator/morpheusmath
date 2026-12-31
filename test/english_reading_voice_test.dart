import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:morpheusmath/features/english/presentation/english_eraser_guided_screen.dart';
import 'package:morpheusmath/features/english/presentation/english_eraser_messenger.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/services/word_tts_service.dart';
import 'package:morpheusmath/core/tts/english_reading_voice.dart';

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();
  test('known dialogue characters map to roles, ambiguous labels remain neutral',(){
    expect(readingRoleForSpeaker('엘리아'),EnglishReadingRole.elia);
    expect(readingRoleForSpeaker('남학생'),EnglishReadingRole.boy);
    expect(readingRoleForSpeaker('Jun'),EnglishReadingRole.boy);
    expect(readingRoleForSpeaker('Mina'),EnglishReadingRole.girl);
    expect(readingRoleForSpeaker('호롱이'),EnglishReadingRole.guide);
    expect(readingRoleForSpeaker('Dad'),EnglishReadingRole.adultMale);
    expect(readingRoleForSpeaker('Student'),EnglishReadingRole.narrator);
    expect(readingRoleForSpeaker('Jian'),EnglishReadingRole.narrator);
    expect(readingRoleForSpeaker(null),EnglishReadingRole.narrator);
  });
  test('native selection uses language and known gender, not opaque Android names',(){
    final v=[
      {'name':'opaque-abc','locale':'en-US','quality':'very high'},
      {'name':'An English Male','locale':'en-GB','gender':'male'},
      {'name':'English Female local','locale':'en-US','gender':'female','network_required':'0'},
      {'name':'English Male remote','locale':'en-US','gender':'male','network_required':'1','quality':'high'},
      {'name':'English Male local','locale':'en-US','gender':'male','network_required':'0'},
      {'name':'English Male missing','locale':'en-US','gender':'male','features':'notInstalled'},
    ];
    expect(selectReadingNativeVoice(v,language:'en-US',role:EnglishReadingRole.elia)?['name'],'English Female local');
    expect(selectReadingNativeVoice(v,language:'en-US',role:EnglishReadingRole.boy)?['name'],'English Male local');
    expect(selectReadingNativeVoice([v.first],language:'en-US',role:EnglishReadingRole.boy),isNull);
    expect(selectReadingNativeVoice(v,language:'en-US',role:EnglishReadingRole.narrator),isNull);
    expect(readingVoicePitch(EnglishReadingRole.elia,nativeMatched:false),greaterThan(readingVoicePitch(EnglishReadingRole.boy,nativeMatched:false)));
    expect(readingVoicePitch(EnglishReadingRole.guide,nativeMatched:false),isNot(readingVoicePitch(EnglishReadingRole.narrator,nativeMatched:false)));
  });
  test('native TTS receives locale, distinct selected voices, rate and guarded fallback',() async {
    final messenger=TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    const channel=MethodChannel('flutter_tts');
    final calls=<MethodCall>[];
    bool cancelOnSetVoice=false,active=true;
    messenger.setMockMethodCallHandler(channel,(call)async{
      calls.add(call);
      if(call.method=='getVoices')return [
        {'name':'English Female local','locale':'en-US','gender':'female','network_required':'0'},
        {'name':'English Male local','locale':'en-US','gender':'male','network_required':'0'},
      ];
      if(cancelOnSetVoice&&call.method=='setVoice')active=false;
      return 1;
    });
    addTearDown(()=>messenger.setMockMethodCallHandler(channel,null));
    final tts=WordTtsService();
    await tts.speakReadingRoleAtRateWhile('Hello',.225,()=>active,EnglishReadingRole.elia,false);
    await tts.speakReadingRoleAtRateWhile('Blue, please.',.225,()=>active,EnglishReadingRole.boy,false);
    final voiceCalls=calls.where((c)=>c.method=='setVoice').toList();
    expect(voiceCalls.map((c)=>c.arguments['name']),['English Female local','English Male local']);
    expect(calls.where((c)=>c.method=='speak').map((c)=>c.arguments),['Hello','Blue, please.']);
    final before=calls.length;
    await tts.speakReadingRoleAtRateWhile('안녕',.225,()=>active,EnglishReadingRole.boy,true);
    final tail=calls.skip(before).toList();
    expect(tail.where((c)=>c.method=='setLanguage').last.arguments,'ko-KR');
    expect(tail.where((c)=>c.method=='setPitch').last.arguments,.83);
    expect(tail.where((c)=>c.method=='speak').last.arguments,'안녕');
    final start=calls.length;cancelOnSetVoice=true;
    await tts.speakReadingRoleAtRateWhile('must not speak',.225,()=>active,EnglishReadingRole.elia,false);
    expect(calls.skip(start).where((c)=>c.method=='speak'),isEmpty);
  });
  testWidgets('actual eraser lesson sends separate Elia and student roles in both languages',(t)async{
    t.view.physicalSize=const Size(844,390);t.view.devicePixelRatio=1;
    addTearDown(t.view.reset);
    final played=<(String,EraserSpeaker,bool)>[];
    await t.pumpWidget(MaterialApp(home:EnglishEraserGuidedScreen(title:'지우개',
      imageAsset:'assets/english_reading/grade2.webp',
      hotspot:const Rect.fromLTWH(.5,.2,.1,.1),
      speakEnglish:(_)async{},speakKorean:(_)async{},stopSpeaking:()async{},correctSound:()async{},
      speakAs:(text,actor,korean,guard)async{if(guard())played.add((text,actor,korean));},
    )));
    await t.pumpAndSettle();
    for(var i=0;i<7;i++){await t.tap(find.byKey(const ValueKey('eraser-next')));await t.pumpAndSettle();}
    expect(played.any((x)=>x.$1=='어떤 지우개를 원해?'&&x.$2==EraserSpeaker.elia&&x.$3),true);
    expect(played.any((x)=>x.$1=='파란색 지우개를 부탁해.'&&x.$2==EraserSpeaker.student&&x.$3),true);
    expect(played.any((x)=>x.$1=='Which eraser do you want?'&&x.$2==EraserSpeaker.elia&&!x.$3),true);
    expect(played.any((x)=>x.$1=='The blue one, please.'&&x.$2==EraserSpeaker.student&&!x.$3),true);
    expect(t.takeException(),isNull);
  });
}
