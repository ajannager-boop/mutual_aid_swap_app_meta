import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// null = follow the system language. Supported: en, tr, nl, de.
final localeProvider = StateProvider<Locale?>((ref) => null);

const supportedLanguageCodes = ['en', 'tr', 'nl', 'de'];

/// Native name of each supported language, for the language picker.
const languageNativeNames = {
  'en': 'English',
  'tr': 'Türkçe',
  'nl': 'Nederlands',
  'de': 'Deutsch',
};
