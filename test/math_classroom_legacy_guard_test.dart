import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/admin_config.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/core/router/app_router.dart';
import 'package:morpheusmath/core/services/google_auth_service.dart';
import 'package:morpheusmath/core/services/settings_repository.dart';
import 'package:morpheusmath/features/main/presentation/classroom_hub_screen.dart';
import 'package:morpheusmath/features/math_training/presentation/math_training_screen.dart';
import 'package:morpheusmath/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const labels = ['초등 학습소', '중고등 수학학습소', '그래프 연구소', 'AI 오답노트'];
  for (final size in [const Size(844,390), const Size(1280,800)]) {
    for(final admin in [false,true]) {
      testWidgets('math classroom 2x2, no legacy door at $size admin=$admin', (t) async {
        t.view.physicalSize=size; t.view.devicePixelRatio=1;
        addTearDown(t.view.reset);
        SharedPreferences.setMockInitialValues({});
        final prefs=await SharedPreferences.getInstance();
        await t.pumpWidget(ProviderScope(overrides:[sharedPreferencesProvider.overrideWithValue(prefs), googleAccountProvider.overrideWithValue(GoogleAccountSnapshot(id:'test',email:admin?AdminConfig.googleEmail:'student@example.com',displayName:'Test'))],child:const MaterialApp(home:ClassroomHubScreen.math())));
        await t.pump(); await t.pump(const Duration(milliseconds:100));
        expect(find.text('구 연산학습소'),findsNothing);
        for(final label in labels) { expect(find.text(label),findsOneWidget); expect(find.text(label).hitTestable(),findsOneWidget); }
        final a=t.getCenter(find.text(labels[0])), b=t.getCenter(find.text(labels[1])), c=t.getCenter(find.text(labels[2])), d=t.getCenter(find.text(labels[3]));
        expect(a.dy,closeTo(b.dy,2)); expect(c.dy,closeTo(d.dy,2)); expect(a.dy,lessThan(c.dy)); expect(a.dx,lessThan(b.dx)); expect(c.dx,lessThan(d.dx));
        expect(t.takeException(),isNull);
      });
    }
  }
  for(final account in [null,const GoogleAccountSnapshot(id:'student',email:'student@example.com',displayName:'Student')]) {
    testWidgets('actual router rejects legacy home for ${account?.id ?? "guest"}', (t) async {
      t.view.physicalSize=const Size(844,390); t.view.devicePixelRatio=1; addTearDown(t.view.reset);
      SharedPreferences.setMockInitialValues({StorageKeys.languageSelected:true,StorageKeys.profileSetupComplete:true,StorageKeys.backgroundMusicEnabled:false});
      final prefs=await SharedPreferences.getInstance();
      final container=ProviderContainer(overrides:[sharedPreferencesProvider.overrideWithValue(prefs),googleAccountProvider.overrideWithValue(account)]);
      addTearDown(container.dispose);
      final router=container.read(routerProvider);
      router.go(AppRoutes.mathTraining);
      await t.pumpWidget(UncontrolledProviderScope(container:container,child:MaterialApp.router(routerConfig:router,locale:const Locale('ko'),localizationsDelegates:AppLocalizations.localizationsDelegates,supportedLocales:AppLocalizations.supportedLocales)));
      await t.pump(); await t.pump(const Duration(milliseconds:100));
      expect(router.routeInformationProvider.value.uri.path,AppRoutes.classroomMath);
      expect(find.byType(ClassroomHubScreen),findsOneWidget);
      expect(find.byType(MathTrainingScreen),findsNothing);
      expect(t.takeException(),isNull);
    });
  }
  testWidgets('direct legacy widget fails closed for non-admin', (t) async {
    SharedPreferences.setMockInitialValues({}); final prefs=await SharedPreferences.getInstance();
    await t.pumpWidget(ProviderScope(overrides:[sharedPreferencesProvider.overrideWithValue(prefs),googleAccountProvider.overrideWithValue(null)],child:const MaterialApp(home:MathTrainingScreen())));
    await t.pump();
    expect(find.byKey(const ValueKey('legacy-math-developer-only')),findsOneWidget);
    expect(t.takeException(),isNull);
  });
  testWidgets('actual router allows developer legacy home', (t) async {
    t.view.physicalSize=const Size(1280,800); t.view.devicePixelRatio=1;
    addTearDown(t.view.reset);
    SharedPreferences.setMockInitialValues({StorageKeys.languageSelected:true,StorageKeys.profileSetupComplete:true,StorageKeys.backgroundMusicEnabled:false});
    final prefs=await SharedPreferences.getInstance();
    final container=ProviderContainer(overrides:[sharedPreferencesProvider.overrideWithValue(prefs),googleAccountProvider.overrideWithValue(const GoogleAccountSnapshot(id:'dev',email:AdminConfig.googleEmail,displayName:'Developer'))]);
    addTearDown(container.dispose);
    final router=container.read(routerProvider);
    router.go(AppRoutes.mathTraining);
    await t.pumpWidget(UncontrolledProviderScope(container:container,child:MaterialApp.router(routerConfig:router,locale:const Locale('ko'),localizationsDelegates:AppLocalizations.localizationsDelegates,supportedLocales:AppLocalizations.supportedLocales)));
    await t.pump(); await t.pump(const Duration(milliseconds:100));
    expect(router.routeInformationProvider.value.uri.path,AppRoutes.mathTraining);
    expect(find.byType(MathTrainingScreen),findsOneWidget);
    expect(find.byKey(const ValueKey('legacy-math-developer-only')),findsNothing);
    expect(find.text('개념별 보기'),findsOneWidget);
    expect(t.takeException(),isNull);
  });
}
