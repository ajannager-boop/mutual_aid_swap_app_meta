import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'demo/demo_store.dart';

/// null = follow the system language. Supported: en, tr, nl, de.
/// Seeded from the persisted choice; see themeModeProvider for why
/// this must not be mutated in MyApp.initState.
final localeProvider = StateProvider<Locale?>((ref) {
  final code = DemoStore.instance.languageCode;
  return code.isEmpty ? null : Locale(code);
});

const supportedLanguageCodes = ['en', 'tr', 'nl', 'de'];

/// Native name of each supported language, for the language picker.
const languageNativeNames = {
  'en': 'English',
  'tr': 'Türkçe',
  'nl': 'Nederlands',
  'de': 'Deutsch',
};
