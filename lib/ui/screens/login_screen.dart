import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/demo/demo_store.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/app_logo.dart';
import '../widgets/google_sign_in_button.dart';
import 'home_screen.dart';
import 'signup_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _busy = false;

  void _enterDemo() {
    DemoStore.instance.setOnboardingSeen();
    DemoStore.instance.setDemoMode(true);
    ref.read(demoModeProvider.notifier).state = true;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;
    final email = _email.text.trim();
    final pass = _password.text;
    setState(() => _busy = true);
    try {
      await ref.read(authRepositoryProvider).signIn(email, pass);
      DemoStore.instance.setDemoMode(false);
      ref.read(demoModeProvider.notifier).state = false;
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } catch (e) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      final code = e is FirebaseAuthException ? e.code : '';
      final message = switch (code) {
        'wrong-password' ||
        'user-not-found' ||
        'invalid-credential' ||
        'invalid-email' =>
          l10n.signInWrongCredentials,
        'too-many-requests' => l10n.signInTooManyAttempts,
        'network-request-failed' => l10n.signInNetworkError,
        _ => l10n.signInFailed,
      };
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _forgotPassword() async {
    final ctrl = TextEditingController(text: _email.text.trim());
    final email = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(AppLocalizations.of(context)!.passwordReset),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(labelText: AppLocalizations.of(context)!.email),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppLocalizations.of(context)!.commonCancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, ctrl.text.trim()), child: Text(AppLocalizations.of(context)!.commonSend)),
        ],
      ),
    );
    if (email == null || email.isEmpty) return;
    try {
      await ref.read(authRepositoryProvider).resetPassword(email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.passwordResetSent)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.passwordResetFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.heroGradient),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  children: [
                    const AppLogo(size: 68),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceOf(context),
                        border: Border.all(color: AppColors.borderOf(context)),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 30,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppLocalizations.of(context)!.loginWelcome,
                              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textOf(context)),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              AppLocalizations.of(context)!.loginSubtitle,
                              style: TextStyle(fontSize: 13, color: AppColors.mutedOf(context)),
                            ),
                            const SizedBox(height: 18),
                            TextFormField(
                              controller: _email,
                              keyboardType: TextInputType.emailAddress,
                              decoration: InputDecoration(
                                labelText: AppLocalizations.of(context)!.email,
                                prefixIcon: Icon(Icons.alternate_email_rounded, color: AppColors.mutedOf(context)),
                              ),
                              validator: (v) => v!.isEmpty || !v.contains('@') ? AppLocalizations.of(context)!.validEmailError : null,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _password,
                              obscureText: true,
                              decoration: InputDecoration(
                                labelText: AppLocalizations.of(context)!.password,
                                prefixIcon: Icon(Icons.lock_outline_rounded, color: AppColors.mutedOf(context)),
                              ),
                              validator: (v) => v!.isEmpty ? AppLocalizations.of(context)!.enterPasswordError : null,
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: _busy ? null : _forgotPassword,
                                child: Text(AppLocalizations.of(context)!.forgotPassword),
                              ),
                            ),
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: FilledButton(
                                onPressed: _busy ? null : _signIn,
                                child: _busy
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                      )
                                    : Text(AppLocalizations.of(context)!.signIn),
                              ),
                            ),
                            const SizedBox(height: 12),
                            GoogleSignInButton(
                              onSignedIn: () {
                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute(
                                      builder: (_) => const HomeScreen()),
                                );
                              },
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(child: Divider(color: AppColors.borderOf(context))),
                                Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 10),
                                  child: Text(AppLocalizations.of(context)!.orDivider, style: TextStyle(fontSize: 12, color: AppColors.mutedOf(context))),
                                ),
                                Expanded(child: Divider(color: AppColors.borderOf(context))),
                              ],
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: OutlinedButton.icon(
                                onPressed: _busy ? null : _enterDemo,
                                icon: const Icon(Icons.explore_rounded, size: 20),
                                label: Text(AppLocalizations.of(context)!.continueDemo),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.primary,
                                  side: const BorderSide(color: AppColors.primary),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                  textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                                ),
                              ),
                            ),
                            Center(
                              child: TextButton(
                                onPressed: _busy
                                    ? null
                                    : () => Navigator.of(context).push(
                                          MaterialPageRoute(builder: (_) => const SignupScreen()),
                                        ),
                                child: Text(AppLocalizations.of(context)!.noAccountSignUp),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
