import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/demo/demo_store.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/brand_hero.dart';
import '../widgets/google_sign_in_button.dart';
import '../widgets/language_picker.dart';
import '../widgets/platform_card.dart';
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
  bool _showPassword = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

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
    final formKey = GlobalKey<FormState>();
    final email = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(AppLocalizations.of(context)!.passwordReset),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: ctrl,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            autofocus: true,
            decoration:
                InputDecoration(labelText: AppLocalizations.of(context)!.email),
            validator: (v) {
              final value = (v ?? '').trim();
              final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
              return ok ? null : AppLocalizations.of(context)!.validEmailError;
            },
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(AppLocalizations.of(context)!.commonCancel)),
          FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(ctx, ctrl.text.trim());
                }
              },
              child: Text(AppLocalizations.of(context)!.commonSend)),
        ],
      ),
    );
    if (email == null || email.isEmpty) return;
    try {
      await ref.read(authRepositoryProvider).resetPassword(email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(AppLocalizations.of(context)!.passwordResetSent)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(AppLocalizations.of(context)!.passwordResetFailed)),
      );
    }
  }

  Widget _brandColumn(BuildContext context, {required bool wide}) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const BrandLogoRow(size: 46),
        const SizedBox(height: 22),
        BrandHeadline(text: l10n.heroHeadline, fontSize: wide ? 42 : 34),
        const SizedBox(height: 20),
        BrandIllustration(height: wide ? 300 : 190),
        // No InviteQrCard here: the PlatformCard under the form
        // already carries the same invite + QR (the two cards
        // duplicated each other on the login screen).
      ],
    );
  }

  Widget _formCard(BuildContext context) {
    final dark = AppColors.isDark(context);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        border: Border.all(color: AppColors.borderOf(context)),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withOpacity(dark ? 0.35 : 0.08),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLocalizations.of(context)!.loginWelcome,
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textOf(context)),
              ),
              const SizedBox(height: 6),
              Text(
                AppLocalizations.of(context)!.loginSubtitle,
                style:
                    TextStyle(fontSize: 13, color: AppColors.mutedOf(context)),
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.email,
                  prefixIcon: Icon(Icons.alternate_email_rounded,
                      color: AppColors.mutedOf(context)),
                ),
                validator: (v) => v!.isEmpty || !v.contains('@')
                    ? AppLocalizations.of(context)!.validEmailError
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _password,
                obscureText: !_showPassword,
                autofillHints: const [AutofillHints.password],
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _busy ? null : _signIn(),
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context)!.password,
                  prefixIcon: Icon(Icons.lock_outline_rounded,
                      color: AppColors.mutedOf(context)),
                  suffixIcon: IconButton(
                    tooltip: _showPassword
                        ? AppLocalizations.of(context)!.hidePassword
                        : AppLocalizations.of(context)!.showPassword,
                    icon: Icon(_showPassword
                        ? Icons.visibility_off_rounded
                        : Icons.visibility_rounded),
                    onPressed: () =>
                        setState(() => _showPassword = !_showPassword),
                  ),
                ),
                validator: (v) => v!.isEmpty
                    ? AppLocalizations.of(context)!.enterPasswordError
                    : null,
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
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : Text(AppLocalizations.of(context)!.signIn),
                ),
              ),
              const SizedBox(height: 12),
              GoogleSignInButton(
                onSignedIn: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                  );
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: Divider(color: AppColors.borderOf(context))),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Text(AppLocalizations.of(context)!.orDivider,
                        style: TextStyle(
                            fontSize: 12, color: AppColors.mutedOf(context))),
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
                    foregroundColor: AppColors.primaryOf(context),
                    side: BorderSide(color: AppColors.primaryOf(context)),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    textStyle: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                ),
              ),
              Center(
                child: TextButton(
                  onPressed: _busy
                      ? null
                      : () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => const SignupScreen()),
                          ),
                  child: Text(AppLocalizations.of(context)!.noAccountSignUp),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = AppColors.isDark(context);
    return Scaffold(
      backgroundColor: dark ? AppColors.darkBackground : AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 900;
            final formColumn = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Align(
                  alignment: Alignment.centerRight,
                  child: LanguagePickerButton(),
                ),
                const SizedBox(height: 10),
                _formCard(context),
                const SizedBox(height: 16),
                // Platform / QR entry on the welcome page too:
                // Play (coming soon) + iPhone/Web + QR share.
                const PlatformCard(),
              ],
            );
            return Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                    horizontal: wide ? 48 : 22, vertical: 28),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: wide ? 1080 : 460),
                  child: wide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                                flex: 6,
                                child: _brandColumn(context, wide: true)),
                            const SizedBox(width: 44),
                            Expanded(flex: 5, child: formColumn),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _brandColumn(context, wide: false),
                            const SizedBox(height: 20),
                            formColumn,
                          ],
                        ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
