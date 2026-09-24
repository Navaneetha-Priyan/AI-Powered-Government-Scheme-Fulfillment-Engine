import '../core/network/api_exception.dart';
import '../core/services/storage_service.dart';
import '../repositories/auth_repository.dart';
import '../models/system_models.dart';

import 'package:flutter/material.dart';

class AppProvider extends ChangeNotifier {
  AppProvider(this._authRepository, {StorageService? storageService})
      : _storageService = storageService {
    _locale = Locale(_storageService?.selectedLocale ?? defaultLanguageCode);
  }

  static const String defaultLanguageCode = 'en';

  final AuthRepository _authRepository;
  final StorageService? _storageService;

  ThemeMode _themeMode = ThemeMode.system;
  Locale _locale = const Locale(defaultLanguageCode);

  bool _isLoading = false;
  String? _errorMessage;
  BackendHealth? _backendHealth;
  BackendInfo? _backendInfo;
  String? _version;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  BackendHealth? get backendHealth => _backendHealth;
  BackendInfo? get backendInfo => _backendInfo;
  ThemeMode get themeMode => _themeMode;
  Locale get locale => _locale;

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }

  /// Switches the application language and persists the choice so it
  /// survives application restarts. Defaults back to English when the
  /// requested language is not supported.
  Future<void> setLocale(Locale locale) async {
    if (locale == _locale) return;
    _locale = locale;
    notifyListeners();
    await _storageService?.saveSelectedLocale(locale.languageCode);
  }

  String? get version => _version;
  bool get backendReachable => _backendHealth != null;

  Future<void> initialize() async {

    _setLoading(true);
    try {
      _backendHealth = await _authRepository.getHealth();
      _backendInfo = await _authRepository.getInfo();
      _version = await _authRepository.getVersion();
      _errorMessage = null;
    } on ApiException catch (error) {
      _errorMessage = error.message;
      _backendHealth = null;
      _backendInfo = null;
      _version = null;
    } catch (_) {
      _errorMessage = 'Unable to reach the backend service';
      _backendHealth = null;
      _backendInfo = null;
      _version = null;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
