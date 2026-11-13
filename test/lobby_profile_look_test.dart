import 'package:flutter_test/flutter_test.dart';
import 'package:morpheusmath/core/constants/storage_keys.dart';
import 'package:morpheusmath/features/profile/data/profile_repository.dart';
import 'package:morpheusmath/features/profile/domain/profile_catalog.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('lobby does not fall back to the default character when none is saved', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = ProfileRepository(await SharedPreferences.getInstance());
    expect(repo.resolvedCharacterId, isNull);
    expect(repo.effectiveCharacterId, ProfileCatalog.defaultCharacterId);
  });

  test('resolved character id is the saved id only when it is in the catalog', () async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.profileCharacterId: 'fox_student',
    });
    final repo = ProfileRepository(await SharedPreferences.getInstance());
    expect(repo.resolvedCharacterId, 'fox_student');

    SharedPreferences.setMockInitialValues({
      StorageKeys.profileCharacterId: 'retired_old_character',
    });
    final unknown = ProfileRepository(await SharedPreferences.getInstance());
    expect(unknown.resolvedCharacterId, isNull);
  });
}
