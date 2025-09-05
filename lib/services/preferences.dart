import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static const String _keyLanguage = 'language';
  static const String _keyDefaultCountry = 'defaultCountry';
  static const String _keyRefereeTextEnabled = 'refereeTextEnabled';
  static const String _keyTTSEnabled = 'ttsEnabled';
  static const String _keyASREnabled = 'asrEnabled';
  static const String _keyIntervalEnabled = 'intervalEnabled';
  static const String _keyKeepScreenOn = 'keepScreenOn';
  
  final SharedPreferences _prefs;
  
  PreferencesService(this._prefs);
  
  String get language => _prefs.getString(_keyLanguage) ?? 'ja';
  Future<void> setLanguage(String value) => _prefs.setString(_keyLanguage, value);
  
  String get defaultCountry => _prefs.getString(_keyDefaultCountry) ?? 'JP';
  Future<void> setDefaultCountry(String value) => _prefs.setString(_keyDefaultCountry, value);
  
  bool get refereeTextEnabled => _prefs.getBool(_keyRefereeTextEnabled) ?? true;
  Future<void> setRefereeTextEnabled(bool value) => _prefs.setBool(_keyRefereeTextEnabled, value);
  
  bool get ttsEnabled => _prefs.getBool(_keyTTSEnabled) ?? true;
  Future<void> setTTSEnabled(bool value) => _prefs.setBool(_keyTTSEnabled, value);
  
  bool get asrEnabled => _prefs.getBool(_keyASREnabled) ?? false;
  Future<void> setASREnabled(bool value) => _prefs.setBool(_keyASREnabled, value);
  
  bool get intervalEnabled => _prefs.getBool(_keyIntervalEnabled) ?? true;
  Future<void> setIntervalEnabled(bool value) => _prefs.setBool(_keyIntervalEnabled, value);
  
  bool get keepScreenOn => _prefs.getBool(_keyKeepScreenOn) ?? true;
  Future<void> setKeepScreenOn(bool value) => _prefs.setBool(_keyKeepScreenOn, value);
}

final sharedPreferencesProvider = FutureProvider<SharedPreferences>((ref) async {
  return await SharedPreferences.getInstance();
});

final preferencesServiceProvider = Provider<PreferencesService>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return prefs.when(
    data: (prefs) => PreferencesService(prefs),
    loading: () => throw UnimplementedError(),
    error: (_, __) => throw UnimplementedError(),
  );
});

final languageProvider = StateNotifierProvider<LanguageNotifier, String>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return prefs.when(
    data: (prefs) => LanguageNotifier(prefs),
    loading: () => LanguageNotifier(null),
    error: (_, __) => LanguageNotifier(null),
  );
});

class LanguageNotifier extends StateNotifier<String> {
  final SharedPreferences? _prefs;
  
  LanguageNotifier(this._prefs) : super(_prefs?.getString('language') ?? 'ja');
  
  Future<void> setLanguage(String language) async {
    state = language;
    await _prefs?.setString('language', language);
  }
}

final defaultCountryProvider = StateNotifierProvider<DefaultCountryNotifier, String>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return prefs.when(
    data: (prefs) => DefaultCountryNotifier(prefs),
    loading: () => DefaultCountryNotifier(null),
    error: (_, __) => DefaultCountryNotifier(null),
  );
});

class DefaultCountryNotifier extends StateNotifier<String> {
  final SharedPreferences? _prefs;
  
  DefaultCountryNotifier(this._prefs) : super(_prefs?.getString('defaultCountry') ?? 'JP');
  
  Future<void> setCountry(String country) async {
    state = country;
    await _prefs?.setString('defaultCountry', country);
  }
}

final refereeTextEnabledProvider = StateNotifierProvider<BoolSettingNotifier, bool>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return prefs.when(
    data: (prefs) => BoolSettingNotifier(prefs, 'refereeTextEnabled', true),
    loading: () => BoolSettingNotifier(null, 'refereeTextEnabled', true),
    error: (_, __) => BoolSettingNotifier(null, 'refereeTextEnabled', true),
  );
});

final ttsEnabledProvider = StateNotifierProvider<BoolSettingNotifier, bool>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return prefs.when(
    data: (prefs) => BoolSettingNotifier(prefs, 'ttsEnabled', true),
    loading: () => BoolSettingNotifier(null, 'ttsEnabled', true),
    error: (_, __) => BoolSettingNotifier(null, 'ttsEnabled', true),
  );
});

final asrEnabledProvider = StateNotifierProvider<BoolSettingNotifier, bool>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return prefs.when(
    data: (prefs) => BoolSettingNotifier(prefs, 'asrEnabled', false),
    loading: () => BoolSettingNotifier(null, 'asrEnabled', false),
    error: (_, __) => BoolSettingNotifier(null, 'asrEnabled', false),
  );
});

final intervalEnabledProvider = StateNotifierProvider<BoolSettingNotifier, bool>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return prefs.when(
    data: (prefs) => BoolSettingNotifier(prefs, 'intervalEnabled', true),
    loading: () => BoolSettingNotifier(null, 'intervalEnabled', true),
    error: (_, __) => BoolSettingNotifier(null, 'intervalEnabled', true),
  );
});

final keepScreenOnProvider = StateNotifierProvider<BoolSettingNotifier, bool>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return prefs.when(
    data: (prefs) => BoolSettingNotifier(prefs, 'keepScreenOn', true),
    loading: () => BoolSettingNotifier(null, 'keepScreenOn', true),
    error: (_, __) => BoolSettingNotifier(null, 'keepScreenOn', true),
  );
});

class BoolSettingNotifier extends StateNotifier<bool> {
  final SharedPreferences? _prefs;
  final String _key;
  
  BoolSettingNotifier(this._prefs, this._key, bool defaultValue) 
      : super(_prefs?.getBool(_key) ?? defaultValue);
  
  Future<void> setValue(bool value) async {
    state = value;
    await _prefs?.setBool(_key, value);
  }
}