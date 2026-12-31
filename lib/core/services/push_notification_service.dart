import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:morpheusmath/core/firebase/firebase_bootstrap.dart';

abstract interface class FcmLifecycleClient {
  String? get currentUid;
  Future<bool> permission({required bool prompt});
  Future<String?> getToken();
  Stream<String> get tokenRefresh;
  Future<void> saveToken(String uid, String token);
}

/// Session gate; no old token deletion or remote consent assertion.
/// Only explicitly permitted initialization may bind a new UID.
/// Foreground recheck and refresh never prompt for permission.
class FcmLifecycleGate {
  FcmLifecycleGate(this._client);
  final FcmLifecycleClient _client;
  StreamSubscription<String>? _sub;
  String? _uid;
  int _epoch=0;
  bool _bound=false;
  Future<void> _serial=Future<void>.value();
  Future<void>? _pendingInit;
  int? _pendingEpoch;

  bool _valid(String uid,int epoch) =>
    _epoch==epoch && _uid==uid && _client.currentUid==uid;
  void invalidate() {
    _epoch++;
    _uid=null;
    _bound=false;
    final old=_sub;
    _sub=null;
    if(old!=null) unawaited(old.cancel().catchError((Object _){}));
  }
  void authChanged(String? uid) {
    if(uid!=_uid) invalidate();
  }
  Future<void> _enqueue(Future<void> Function() work) {
    final result=_serial.then((_)=>work());
    _serial=result.catchError((Object e,StackTrace st){
      debugPrint('FCM lifecycle operation failed');
    });
    return _serial;
  }
  Future<void> initializeExplicitly() {
    final uid=_client.currentUid;
    if(uid==null){invalidate();return Future<void>.value();}
    if(_uid==uid&&_bound)return recheck();
    if(_uid==uid&&_pendingEpoch==_epoch&&_pendingInit!=null)return _pendingInit!;
    // Immediately invalidates older async operations before queueing.
    invalidate();
    _uid=uid;
    final epoch=_epoch;
    final pending=_enqueue(()async{
      if(!_valid(uid,epoch))return;
      try{
        if(!await _client.permission(prompt:true)){
          if(_valid(uid,epoch))invalidate();
          return;
        }
        if(!_valid(uid,epoch))return;
        final token=await _client.getToken();
        if(!_valid(uid,epoch))return;
        if(token!=null&&token.isNotEmpty){
          // Recheck without another prompt before write.
          if(!await _client.permission(prompt:false)){
            if(_valid(uid,epoch))invalidate();return;
          }
          if(!_valid(uid,epoch))return;
          await _client.saveToken(uid,token);
        }
        if(!_valid(uid,epoch))return;
        _bound=true;
        _sub=_client.tokenRefresh.listen((token){
          if(!_valid(uid,epoch)||!_bound)return;
          unawaited(_enqueue(()=>_refresh(uid,epoch,token)));
        },onError:(Object e){if(_valid(uid,epoch))invalidate();});
      }catch(e){
        if(_valid(uid,epoch))invalidate();
        rethrow;
      }
    });
    _pendingEpoch=epoch;
    _pendingInit=pending;
    unawaited(pending.whenComplete((){if(identical(_pendingInit,pending)){_pendingInit=null;_pendingEpoch=null;}}));
    return pending;
  }
  Future<void> _refresh(String uid,int epoch,String token)async{
    if(!_valid(uid,epoch)||!_bound||token.isEmpty)return;
    try{
      if(!await _client.permission(prompt:false)){
        if(_valid(uid,epoch))invalidate();return;
      }
      if(!_valid(uid,epoch)||!_bound)return;
      await _client.saveToken(uid,token);
    }catch(e){
      if(_valid(uid,epoch))invalidate();rethrow;
    }
  }
  Future<void> recheck(){
    final uid=_uid;
    final epoch=_epoch;
    if(uid==null||!_bound)return Future<void>.value();
    if(!_valid(uid,epoch)){invalidate();return Future<void>.value();}
    return _enqueue(()async{
      if(!_valid(uid,epoch)||!_bound)return;
      try{
        if(!await _client.permission(prompt:false)&&_valid(uid,epoch)){
          invalidate();
        }
      }catch(e){if(_valid(uid,epoch))invalidate();rethrow;}
    });
  }
}
class _FirebaseFcmLifecycleClient implements FcmLifecycleClient{
  @override String? get currentUid=>FirebaseBootstrap.isReady?FirebaseAuth.instance.currentUser?.uid:null;
  @override Future<bool> permission({required bool prompt})async{
    final messaging=FirebaseMessaging.instance;
    final p=prompt?await messaging.requestPermission(alert:true,badge:true,sound:true,provisional:false):await messaging.getNotificationSettings();
    return p.authorizationStatus==AuthorizationStatus.authorized||
        p.authorizationStatus==AuthorizationStatus.provisional;
  }
  @override Future<String?> getToken()=>FirebaseMessaging.instance.getToken();
  @override Stream<String> get tokenRefresh=>FirebaseMessaging.instance.onTokenRefresh;
  @override Future<void> saveToken(String uid,String token)async{
    // Check again immediately before initiating write. An already-started
    // remote write cannot be cancelled here; stale server tokens are separate.
    if(currentUid!=uid)return;
    await FirebaseFirestore.instance.collection('users').doc(uid)
      .collection('fcmTokens').doc(token.hashCode.toRadixString(16)).set({
      'token':token,'platform':defaultTargetPlatform.name,
      'updatedAt':FieldValue.serverTimestamp(),
    });
  }
}
class _FcmForegroundObserver with WidgetsBindingObserver{
  @override void didChangeAppLifecycleState(AppLifecycleState state){
    if(state==AppLifecycleState.resumed)unawaited(PushNotificationService.recheckCurrentSession());
  }
}
class PushNotificationService {
  PushNotificationService._();
  static final _gate=FcmLifecycleGate(_FirebaseFcmLifecycleClient());
  static StreamSubscription<User?>? _authSub;
  static _FcmForegroundObserver? _observer;
  static Future<void> initializeForCurrentUser()async{
    if(!FirebaseBootstrap.isReady)return;
    // This remains called explicitly only after existing DeviceSessionGate.
    _authSub??=FirebaseAuth.instance.authStateChanges().listen((u){
      _gate.authChanged(u?.uid);
    },onError:(Object _)=>_gate.invalidate());
    if(_observer==null){
      _observer=_FcmForegroundObserver();
      WidgetsBinding.instance.addObserver(_observer!);
    }
    await _gate.initializeExplicitly();
  }
  static Future<void> recheckCurrentSession()=>_gate.recheck();
  static Future<void> dispose()async{
    _gate.invalidate();
    final old=_authSub;_authSub=null;
    await old?.cancel();
    final obs=_observer;_observer=null;
    if(obs!=null)WidgetsBinding.instance.removeObserver(obs);
  }
}

