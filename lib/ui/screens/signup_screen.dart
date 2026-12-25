import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/demo/demo_store.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/google_sign_in_button.dart';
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

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(authRepositoryProvider)
          .signUp(_email.text.trim(), _password.text, _name.text.trim());
      DemoStore.instance.setDemoMode(false);
      ref.read(demoModeProvider.notifier).state = false;
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (route) => false,
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.signUpFailed),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.signUp)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.signUpTitle,
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.textOf(context)),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      AppLocalizations.of(context)!.signUpSubtitle,
                      style: TextStyle(fontSize: 14, color: AppColors.mutedOf(context)),
                    ),
                    const SizedBox(height: 22),
                    TextFormField(
                      controller: _name,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context)!.fullName,
                        prefixIcon: Icon(Icons.person_outline_rounded, color: AppColors.mutedOf(context)),
                      ),
                      validator: (v) => v!.trim().isEmpty ? AppLocalizations.of(context)!.enterYourName : null,
                    ),
                    const SizedBox(height: 12),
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
                      validator: (v) => v!.length < 6 ? AppLocalizations.of(context)!.passwordTooShort : null,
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
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : Text(AppLocalizations.of(context)!.createAccount),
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
                    Text(
                      AppLocalizations.of(context)!.signUpNote,
                      style: TextStyle(fontSize: 12, color: AppColors.mutedOf(context)),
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