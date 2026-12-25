import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../demo/demo_store.dart';

/// App theme mode, seeded from the persisted preference. Seeding here
/// (instead of mutating the provider in MyApp.initState) matters:
/// writing state during the first build deactivated the Navigator
/// subtree and crashed splash navigation on every dark-mode launch
/// (red screen, 2026-12-25).
final themeModeProvider = StateProvider<ThemeMode>(
  (ref) =>
      DemoStore.instance.themeMode == 'dark' ? ThemeMode.dark : ThemeMode.light,
);
