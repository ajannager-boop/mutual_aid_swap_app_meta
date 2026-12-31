import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/demo/demo_store.dart';
import '../../core/invite.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/google_sign_in_button.dart';
import '../widgets/language_picker.dart';
import 'home_screen.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});
  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _busy = false;
  bool _showPassword = false;
  // Optional referral source; preselected from an invite link tag.
  String _referral = '';

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    final pending = DemoStore.instance.pendingReferral;
    if (kReferralSources.contains(pending)) _referral = pending;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await ref.read(authRepositoryProvider).signUp(
          _email.text.trim(), _password.text, _name.text.trim(),
          referralSource: _referral);
      DemoStore.instance.setDemoMode(false);
      ref.read(demoModeProvider.notifier).state = false;
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      final code = e is FirebaseAuthException ? e.code : '';
      final message = switch (code) {
        'email-already-in-use' => l10n.signUpEmailInUse,
        'weak-password' => l10n.signUpWeakPassword,
        'invalid-email' => l10n.signUpInvalidEmail,
        'network-request-failed' => l10n.signInNetworkError,
        'too-many-requests' => l10n.signInTooManyAttempts,
        'operation-not-allowed' => l10n.signUpFailed,
        _ => l10n.signUpFailed,
      };
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.signUp),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(child: LanguagePickerButton()),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.signUpTitle,
                        style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textOf(context)),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        AppLocalizations.of(context)!.signUpSubtitle,
                        style: TextStyle(
                            fontSize: 14, color: AppColors.mutedOf(context)),
                      ),
                      const SizedBox(height: 22),
                      TextFormField(
                        controller: _name,
                        autofillHints: const [AutofillHints.name],
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.words,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)!.fullName,
                          prefixIcon: Icon(Icons.person_outline_rounded,
                              color: AppColors.mutedOf(context)),
                        ),
                        validator: (v) => v!.trim().isEmpty
                            ? AppLocalizations.of(context)!.enterYourName
                            : null,
                      ),
                      const SizedBox(height: 12),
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
                        autofillHints: const [AutofillHints.newPassword],
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _busy ? null : _submit(),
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
                        validator: (v) => v!.length < 6
                            ? AppLocalizations.of(context)!.passwordTooShort
                            : null,
                      ),
                      const SizedBox(height: 12),
                      // Visible label above the field: the long DE/NL
                      // question as an inline decorator label
                      // overflowed at 320dp/1.3 text scale, and a
                      // hint would hide behind the selected value.
                      Text(
                        AppLocalizations.of(context)!.referralQuestion,
                        style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.mutedOf(context)),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: _referral,
                        isExpanded: true,
                        decoration: InputDecoration(
                          prefixIcon: Icon(Icons.campaign_outlined,
                              color: AppColors.mutedOf(context)),
                        ),
                        items: [
                          DropdownMenuItem(
                            value: '',
                            child: Text(
                                AppLocalizations.of(context)!.referralNone),
                          ),
                          for (final code in kReferralSources)
                            DropdownMenuItem(
                              value: code,
                              child: Text(switch (code) {
                                'friend' =>
                                  AppLocalizations.of(context)!.referralFriend,
                                'qr' =>
                                  AppLocalizations.of(context)!.referralQr,
                                'poster' =>
                                  AppLocalizations.of(context)!.referralPoster,
                                'social' =>
                                  AppLocalizations.of(context)!.referralSocial,
                                'invite' =>
                                  AppLocalizations.of(context)!.referralInvite,
                                _ =>
                                  AppLocalizations.of(context)!.referralOther,
                              }),
                            ),
                        ],
                        onChanged: (v) => setState(() => _referral = v ?? ''),
                      ),
                      const SizedBox(height: 22),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: FilledButton(
                          onPressed: _busy ? null : _submit,
                          child: _busy
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.white),
                                )
                              : Text(
                                  AppLocalizations.of(context)!.createAccount),
                        ),
                      ),
                      const SizedBox(height: 12),
                      GoogleSignInButton(
                        onSignedIn: () {
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                                builder: (_) => const HomeScreen()),
                            (route) => false,
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      Text.rich(
                        TextSpan(
                          style: TextStyle(
                              fontSize: 12.5,
                              color: AppColors.mutedOf(context),
                              height: 1.4),
                          children: [
                            TextSpan(
                                text: AppLocalizations.of(context)!
                                    .signUpPrivacyPrefix),
                            TextSpan(
                              text: AppLocalizations.of(context)!.privacyPolicy,
                              style: TextStyle(
                                color: AppColors.primaryOf(context),
                                fontWeight: FontWeight.w700,
                                decoration: TextDecoration.underline,
                              ),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () {
                                  final l10n = AppLocalizations.of(context)!;
                                  showDialog<void>(
                                    context: context,
                                    builder: (ctx) => AlertDialog(
                                      title: Text(l10n.privacyPolicy),
                                      content: SingleChildScrollView(
                                          child: Text(l10n.privacyBody)),
                                      actions: [
                                        FilledButton(
                                          onPressed: () => Navigator.pop(ctx),
                                          child: Text(l10n.commonOk),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                            ),
                            const TextSpan(text: '.'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        AppLocalizations.of(context)!.signUpNote,
                        style: TextStyle(
                            fontSize: 12, color: AppColors.mutedOf(context)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
