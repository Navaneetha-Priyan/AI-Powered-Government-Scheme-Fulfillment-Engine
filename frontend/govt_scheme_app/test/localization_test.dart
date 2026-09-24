import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:govt_scheme_app/core/network/api_service.dart';
import 'package:govt_scheme_app/core/services/storage_service.dart';
import 'package:govt_scheme_app/providers/app_provider.dart';
import 'package:govt_scheme_app/repositories/auth_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<(AppProvider, StorageService)> createProvider({
    Map<String, Object> values = const {},
  }) async {
    SharedPreferences.setMockInitialValues(values);
    final storageService = await StorageService.create();
    final authRepository = AuthRepository(
      ApiService(storageService: storageService),
    );
    final provider = AppProvider(authRepository, storageService: storageService);
    return (provider, storageService);
  }

  test('defaults to English when no locale has been saved', () async {
    final (provider, _) = await createProvider();
    expect(provider.locale, const Locale('en'));
  });

  test('loads the persisted Tamil locale on startup', () async {
    final (provider, _) = await createProvider(values: {'selected_locale': 'ta'});
    expect(provider.locale, const Locale('ta'));
  });

  test('setLocale updates the locale and persists the choice', () async {
    final (provider, storageService) = await createProvider();
    await provider.setLocale(const Locale('ta'));
    expect(provider.locale, const Locale('ta'));
    expect(storageService.selectedLocale, 'ta');
  });

  test('setLocale with the current locale is a no-op', () async {
    final (provider, storageService) = await createProvider(
      values: {'selected_locale': 'en'},
    );
    await provider.setLocale(const Locale('en'));
    expect(provider.locale, const Locale('en'));
    expect(storageService.selectedLocale, 'en');
  });
}
