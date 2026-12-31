import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/demo/demo_store.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';

/// "Continue with Google" — one tap instead of a new password
/// (Ercan, 2026-12-25). Email/password stays available alongside.
/// Only basic profile + email are requested; Google accounts arrive
/// with a verified email, so the verified badge applies immediately.
class GoogleSignInButton extends ConsumerStatefulWidget {
  final VoidCallback onSignedIn;
  const GoogleSignInButton({super.key, required this.onSignedIn});

  @override
  ConsumerState<GoogleSignInButton> createState() => _GoogleSignInButtonState();
}

class _GoogleSignInButtonState extends ConsumerState<GoogleSignInButton> {
  bool _busy = false;

  Future<void> _tap() async {
    setState(() => _busy = true);
    try {
      final user = await ref.read(authRepositoryProvider).signInWithGoogle();
      if (user == null) return; // user cancelled the picker
      DemoStore.instance.setDemoMode(false);
      ref.read(demoModeProvider.notifier).state = false;
      if (!mounted) return;
      widget.onSignedIn();
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      final message = switch (e.code) {
        'operation-not-allowed' ||
        'configuration-not-found' ||
        'google-not-configured' =>
          l10n.googleNotEnabled,
        'account-exists-with-different-credential' =>
          l10n.accountExistsDifferent,
        'popup-closed-by-user' || 'cancelled-popup-request' => null,
        // Keep the code visible: a bare "sign-in failed" hid the
        // Play-signing SHA misconfiguration for a day (2026-12-28).
        _ => '${l10n.signInFailed} (${e.code})',
      };
      if (message != null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text('${AppLocalizations.of(context)!.signInFailed} ($e)')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton(
        onPressed: _busy ? null : _tap,
        style: OutlinedButton.styleFrom(
          // Google's button is white with dark text in both themes;
          // theme text on the white login card was invisible in dark.
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF1F2A2E),
          side: BorderSide(color: AppColors.borderOf(context)),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
        child: _busy
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'G',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF4285F4),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      AppLocalizations.of(context)!.continueWithGoogle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
