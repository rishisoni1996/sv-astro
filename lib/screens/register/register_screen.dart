import 'dart:developer' as dev;

import 'package:flutter/material.dart';
import 'package:flutter_app/modules/auth/providers/auth_provider.dart';
import 'package:flutter_app/modules/onboarding/onboarding_buffer.dart';
import 'package:flutter_app/modules/users/providers/user_provider.dart';
import 'package:flutter_app/modules/users/repositories/user_repository.dart';
import 'package:flutter_app/router/app_router.dart';
import 'package:flutter_app/screens/sign_in/auth_form_widgets.dart';
import 'package:flutter_app/utils/res/app_colors.dart';
import 'package:flutter_app/widgets/lumen_app_bar.dart';
import 'package:flutter_app/widgets/lumen_button.dart';
import 'package:flutter_app/widgets/lumen_starfield.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscurePassword = true;
  bool _submitted = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _nameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit(AuthProvider auth) async {
    setState(() => _submitted = true);
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final ok = await auth.register(
      email: _emailCtrl.text.trim(),
      name: _nameCtrl.text.trim(),
      password: _passwordCtrl.text,
    );
    if (!mounted) return;
    if (!ok || auth.lastAuth == null) return;

    final userProv = context.read<UserProvider>();
    userProv.setUser(auth.lastAuth!.user);

    // Replay buffered quiz answers (best-effort). Failures are logged but
    // don't block navigation — onboarding answers are nice-to-have, not
    // gating. The user can re-do onboarding from settings if needed.
    await _replayOnboarding();

    // Refetch /users/me so the auto-generated birthChart (Option A on
    // backend) is hydrated for cosmic + /you on first visit. Failure here
    // is non-blocking; the screens fall back to mock data.
    await userProv.fetchMe();

    if (!mounted) return;
    context.go(AppRoutes.homeToday);
  }

  Future<void> _replayOnboarding() async {
    final buffer = OnboardingBuffer.instance;
    if (buffer.isEmpty) return;

    final repo = UserRepository();
    final answers = buffer.snapshot();

    final results = await Future.wait(
      answers.entries.map((e) async {
        try {
          final res = await repo.submitOnboardingStep(e.key, e.value);
          return (res?.statusCode == 200, e.key, res?.message);
        } catch (err) {
          return (false, e.key, err.toString());
        }
      }),
    );

    for (final (ok, step, msg) in results) {
      if (!ok) {
        dev.log(
          'Onboarding step $step failed: $msg',
          name: 'ONBOARDING_REPLAY',
        );
      }
    }

    buffer.clear();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthProvider(),
      child: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          return Scaffold(
            backgroundColor: AppColors.bgDeep,
            resizeToAvoidBottomInset: true,
            body: Stack(
              children: [
                const Positioned.fill(child: LumenStarfield(starCount: 60)),
                SafeArea(
                  child: Column(
                    children: [
                      const LumenAppBar(title: 'Create account'),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                          child: Form(
                            key: _formKey,
                            autovalidateMode: _submitted
                                ? AutovalidateMode.onUserInteraction
                                : AutovalidateMode.disabled,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const SizedBox(height: 12),
                                Text(
                                  'Begin your journey',
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayMedium,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Just a few details to get started.',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                ),
                                const SizedBox(height: 28),
                                LumenTextField(
                                  controller: _nameCtrl,
                                  label: 'Name',
                                  hint: 'Your full name',
                                  textInputAction: TextInputAction.next,
                                  validator: nameValidator,
                                ),
                                const SizedBox(height: 16),
                                LumenTextField(
                                  controller: _emailCtrl,
                                  label: 'Email',
                                  hint: 'you@example.com',
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  validator: emailValidator,
                                ),
                                const SizedBox(height: 16),
                                LumenTextField(
                                  controller: _passwordCtrl,
                                  label: 'Password',
                                  hint: 'Min 8 characters',
                                  obscureText: _obscurePassword,
                                  textInputAction: TextInputAction.done,
                                  onSubmitted: (_) => _submit(auth),
                                  validator: strongPasswordValidator,
                                  trailing: IconButton(
                                    icon: Icon(
                                      _obscurePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      color: AppColors.textSecondary,
                                      size: 20,
                                    ),
                                    onPressed: () => setState(
                                      () =>
                                          _obscurePassword = !_obscurePassword,
                                    ),
                                  ),
                                ),
                                if (auth.errorMessage != null) ...[
                                  const SizedBox(height: 16),
                                  AuthErrorBanner(message: auth.errorMessage!),
                                ],
                                const SizedBox(height: 28),
                                LumenButton(
                                  label: 'Create account',
                                  isLoading: auth.isLoading,
                                  onPressed: () => _submit(auth),
                                ),
                                const SizedBox(height: 14),
                                Center(
                                  child: GestureDetector(
                                    onTap: () =>
                                        context.go(AppRoutes.emailSignIn),
                                    child: const Text(
                                      'Already have an account? Sign in',
                                      style: TextStyle(
                                        color: AppColors.accentPurple,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
