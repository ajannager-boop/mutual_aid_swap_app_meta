import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/request_model.dart';

/// On-device scheduled notifications for the user's own listing
/// expiry and upcoming group events. No push backend, no cost:
/// Android alarms armed locally (see ExpiryAlarmReceiver.kt),
/// re-armed after reboot. No-op on web/iOS for now.
abstract final class LocalNotifications {
  static const _channel = MethodChannel('paylas/local_notifications');
  static const _prefsKey = 'local_notif_ids';
  static const _primingKey = 'notif_priming_decided';
  static bool _permissionAsked = false;

  static bool get _supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Whether on-device reminders can work on this platform at all
  /// (drives the onboarding priming page).
  static bool get supported => _supported;

  /// Asks the system for the Android 13+ notification permission.
  /// Only call after the user explicitly opted in (onboarding
  /// priming "Enable" tap) — never cold.
  static Future<void> requestPermission() async {
    if (!_supported) return;
    _permissionAsked = true;
    try {
      await _channel.invokeMethod('requestPermission');
    } catch (_) {}
  }

  /// Records the onboarding priming choice. When the user said
  /// "not now", [sync] must not spring the system prompt on them
  /// later; alarms still schedule and start showing if they grant
  /// the permission in system settings.
  static Future<void> markPrimingDecided({required bool enabled}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_primingKey, enabled);
    } catch (_) {}
    if (enabled) await requestPermission();
  }

  static int _idFor(String key) => key.hashCode & 0x7fffffff;

  /// Reconciles scheduled alarms with the current listing list:
  /// own open listings get an expiry alarm; group events the user
  /// organizes or joined get a reminder 24h before start. Alarms
  /// for listings that closed/expired/were deleted are cancelled.
  static Future<void> sync({
    required List<RequestModel> requests,
    required String uid,
    required String expiryTitle,
    required String Function(String listingTitle) expiryBody,
    required String reminderTitle,
    required String Function(String listingTitle) reminderBody,
  }) async {
    if (!_supported || uid.isEmpty) return;
    try {
      final now = DateTime.now();
      final desired = <int, ({String title, String body, DateTime at})>{};
      for (final r in requests) {
        if (r.ownerId == uid && r.isOpen && r.expiresAt.isAfter(now)) {
          desired[_idFor('exp_${r.id}')] = (
            title: expiryTitle,
            body: expiryBody(r.title),
            at: r.expiresAt,
          );
        }
        final eventAt = r.eventAt;
        if (r.isGroup &&
            r.isOpen &&
            eventAt != null &&
            (r.ownerId == uid || r.participants.contains(uid))) {
          final remindAt = eventAt.subtract(const Duration(hours: 24));
          if (remindAt.isAfter(now)) {
            desired[_idFor('rem_${r.id}')] = (
              title: reminderTitle,
              body: reminderBody(r.title),
              at: remindAt,
            );
          }
        }
      }
      final prefs = await SharedPreferences.getInstance();
      final previous =
          (prefs.getStringList(_prefsKey) ?? const []).map(int.parse).toSet();
      for (final id in previous.difference(desired.keys.toSet())) {
        await _channel.invokeMethod('cancel', {'id': id});
      }
      // Existing users who never saw the priming page keep the old
      // behaviour (ask once when the first reminder is armed).
      // Users who declined priming are not prompted again.
      final primingEnabled = prefs.getBool(_primingKey);
      if (desired.isNotEmpty && !_permissionAsked && primingEnabled != false) {
        _permissionAsked = true;
        await _channel.invokeMethod('requestPermission');
      }
      for (final entry in desired.entries) {
        await _channel.invokeMethod('schedule', {
          'id': entry.key,
          'title': entry.value.title,
          'body': entry.value.body,
          'atMillis': entry.value.at.millisecondsSinceEpoch,
        });
      }
      await prefs.setStringList(
          _prefsKey, desired.keys.map((e) => e.toString()).toList());
    } catch (_) {
      // Local reminders are best-effort; in-app notifications remain.
    }
  }
}
