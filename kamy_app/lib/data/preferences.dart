import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppThemePreference { light, dark }

enum AccentPreference { lime, mint, pink, lavender }

enum LocalePreference { indonesian, english }

class UserPreferences {
  const UserPreferences({
    required this.displayName,
    required this.avatar,
    required this.theme,
    required this.accent,
    required this.textScale,
    required this.locale,
  });

  static const defaults = UserPreferences(
    displayName: 'Kamu',
    avatar: 'person',
    theme: AppThemePreference.light,
    accent: AccentPreference.lime,
    textScale: 1.0,
    locale: LocalePreference.indonesian,
  );

  static const availableTextScales = [0.9, 1.0, 1.15];

  final String displayName;
  final String avatar;
  final AppThemePreference theme;
  final AccentPreference accent;
  final double textScale;
  final LocalePreference locale;

  UserPreferences copyWith({
    String? displayName,
    String? avatar,
    AppThemePreference? theme,
    AccentPreference? accent,
    double? textScale,
    LocalePreference? locale,
  }) {
    return UserPreferences(
      displayName: displayName ?? this.displayName,
      avatar: avatar ?? this.avatar,
      theme: theme ?? this.theme,
      accent: accent ?? this.accent,
      textScale: textScale ?? this.textScale,
      locale: locale ?? this.locale,
    );
  }
}

class PreferencesController extends ChangeNotifier {
  PreferencesController({this._store});

  static const _keyName = 'display_name';
  static const _keyAvatar = 'avatar';
  static const _keyTheme = 'theme';
  static const _keyAccent = 'accent';
  static const _keyTextScale = 'text_scale';
  static const _keyLocale = 'locale';

  SharedPreferences? _store;
  UserPreferences _preferences = UserPreferences.defaults;
  bool _loaded = false;

  UserPreferences get preferences => _preferences;
  bool get isLoaded => _loaded;

  Future<void> load() async {
    final store = await _resolveStore();
    final name = store.getString(_keyName)?.trim();

    _preferences = UserPreferences(
      displayName: name == null || name.isEmpty
          ? UserPreferences.defaults.displayName
          : name,
      avatar: store.getString(_keyAvatar) ?? UserPreferences.defaults.avatar,
      theme: _enumFrom(
        store.getString(_keyTheme),
        AppThemePreference.values,
        AppThemePreference.light,
      ),
      accent: _enumFrom(
        store.getString(_keyAccent),
        AccentPreference.values,
        AccentPreference.lime,
      ),
      textScale: _textScaleFrom(store.getDouble(_keyTextScale)),
      locale: _enumFrom(
        store.getString(_keyLocale),
        LocalePreference.values,
        LocalePreference.indonesian,
      ),
    );
    _loaded = true;
    notifyListeners();
  }

  Future<void> setDisplayName(String value) {
    final name = value.trim();
    return _persist(
      _preferences.copyWith(
        displayName: name.isEmpty ? UserPreferences.defaults.displayName : name,
      ),
    );
  }

  Future<void> setAvatar(String value) {
    return _persist(
      _preferences.copyWith(
        avatar: value.isEmpty ? UserPreferences.defaults.avatar : value,
      ),
    );
  }

  Future<void> setTheme(AppThemePreference value) {
    return _persist(_preferences.copyWith(theme: value));
  }

  Future<void> setAccent(AccentPreference value) {
    return _persist(_preferences.copyWith(accent: value));
  }

  Future<void> setTextScale(double value) {
    final scale = UserPreferences.availableTextScales.contains(value)
        ? value
        : 1.0;
    return _persist(_preferences.copyWith(textScale: scale));
  }

  Future<void> setLocale(LocalePreference value) {
    return _persist(_preferences.copyWith(locale: value));
  }

  Future<SharedPreferences> _resolveStore() async {
    final store = _store ?? await SharedPreferences.getInstance();
    _store = store;
    return store;
  }

  Future<void> _persist(UserPreferences next) async {
    final store = await _resolveStore();
    await store.setString(_keyName, next.displayName);
    await store.setString(_keyAvatar, next.avatar);
    await store.setString(_keyTheme, next.theme.name);
    await store.setString(_keyAccent, next.accent.name);
    await store.setDouble(_keyTextScale, next.textScale);
    await store.setString(_keyLocale, next.locale.name);

    _preferences = next;
    _loaded = true;
    notifyListeners();
  }

  T _enumFrom<T extends Enum>(String? value, List<T> values, T fallback) {
    for (final candidate in values) {
      if (candidate.name == value) {
        return candidate;
      }
    }
    return fallback;
  }

  double _textScaleFrom(double? value) {
    if (value != null && UserPreferences.availableTextScales.contains(value)) {
      return value;
    }
    return UserPreferences.defaults.textScale;
  }
}
