import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Languages the app ships. Keep in sync with the `app_*.arb` files.
const List<Locale> kSupportedLocales = [
  Locale('en'),
  Locale('hi'),
  Locale('mr'),
];

/// Holds the app's current [Locale], persisted on-device so the choice sticks
/// across launches. Watched by the root [MaterialApp] so switching is instant.
class LocaleController extends StateNotifier<Locale> {
  LocaleController() : super(const Locale('en')) {
    _load();
  }

  static const _key = 'app_locale';
  final _storage = const FlutterSecureStorage();

  Future<void> _load() async {
    try {
      final code = await _storage.read(key: _key);
      if (code != null &&
          kSupportedLocales.any((l) => l.languageCode == code)) {
        state = Locale(code);
      }
    } catch (_) {
      // best-effort; default English stays
    }
  }

  Future<void> setLocale(Locale locale) async {
    if (!kSupportedLocales.any((l) => l.languageCode == locale.languageCode)) {
      return;
    }
    state = locale;
    try {
      await _storage.write(key: _key, value: locale.languageCode);
    } catch (_) {
      // best-effort persistence
    }
  }
}

final localeProvider =
    StateNotifierProvider<LocaleController, Locale>((ref) => LocaleController());
