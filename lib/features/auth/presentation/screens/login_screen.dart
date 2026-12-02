import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/router/route_guard.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/shared/layout/horus_auth_layout.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/shared/widgets/app_button.dart';
import 'package:horus/shared/widgets/app_text_field.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  String? _error;
  bool _obscurePassword = true;
  bool _isSigningIn = false;
  bool _showUniversityDomain = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn() async {
    if (_isSigningIn) return;
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      (email.isEmpty ? _emailFocus : _passwordFocus).requestFocus();
      _showError(t.auth.login.required_fields);
      return;
    }
    if (!isUniversityEmail(email)) {
      _emailFocus.requestFocus();
      _showError(t.auth.login.invalid_email);
      return;
    }

    setState(() {
      _isSigningIn = true;
      _error = null;
    });
    HapticFeedback.mediumImpact();
    await ref.read(authControllerProvider.notifier).signIn(email, password);
    if (!mounted) return;

    final authState = ref.read(authControllerProvider);
    if (authState.isAuthenticated) {
      HapticFeedback.lightImpact();
      context.go(resolveInitialDestination(authState));
    } else if (authState.error != null) {
      _showError(_authErrorMessage(authState.error!));
      setState(() => _isSigningIn = false);
      HapticFeedback.heavyImpact();
    } else {
      setState(() => _isSigningIn = false);
    }
  }

  String _authErrorMessage(String code) => switch (code) {
    'invalid_university_email' => t.auth.login.invalid_email,
    'sign_in_failed' => t.auth.login.sign_in_failed,
    'email_not_confirmed' => t.auth.login.email_not_confirmed,
    'network_error' => t.auth.login.network_error,
    'too_many_attempts' => t.auth.login.too_many_attempts,
    'account_unavailable' => t.auth.login.account_unavailable,
    _ => t.auth.login.sign_in_failed,
  };

  void _showError(String message) => setState(() => _error = message);

  @override
  Widget build(BuildContext context) => HorusAuthLayout(
    title: t.auth.experience.sign_in_title,
    description: t.auth.login.subtitle,
    onBack: () => context.go('/welcome'),
    child: _form(context),
  );

  Widget _form(BuildContext context) => AutofillGroup(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppTextField(
          controller: _emailController,
          enabled: !_isSigningIn,
          autofillHints: const [AutofillHints.username],
          textDirection: TextDirection.ltr,
          focusNode: _emailFocus,
          label: t.auth.login.email,
          prefixIcon: const Icon(Icons.alternate_email),
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
          onChanged: (value) =>
              setState(() => _showUniversityDomain = !value.contains('@')),
          suffixText: _showUniversityDomain
              ? t.auth.experience.email_domain
              : null,
        ),
        const SizedBox(height: AppSpacing.fieldSpacing),
        AppTextField(
          controller: _passwordController,
          enabled: !_isSigningIn,
          autofillHints: const [AutofillHints.password],
          focusNode: _passwordFocus,
          label: t.auth.login.password,
          prefixIcon: const Icon(Icons.lock_outline),
          obscureText: _obscurePassword,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) {
            if (!_isSigningIn) _handleSignIn();
          },
          suffixIcon: IconButton(
            tooltip: _obscurePassword
                ? t.glass_ui.show_password
                : t.glass_ui.hide_password,
            onPressed: () =>
                setState(() => _obscurePassword = !_obscurePassword),
            icon: Icon(
              _obscurePassword
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
            ),
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton(
            onPressed: _isSigningIn
                ? null
                : () => context.push('/forgot-password'),
            child: Text(t.auth.login.forgot_password),
          ),
        ),
        const SizedBox(height: AppSpacing.fieldSpacing),
        if (_error != null) ...[
          Semantics(
            liveRegion: true,
            child: Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
          const SizedBox(height: AppSpacing.fieldSpacing),
        ],
        AppButton(
          text: t.auth.login.submit,
          onPressed: _isSigningIn ? null : _handleSignIn,
          isLoading: _isSigningIn,
        ),
        const SizedBox(height: AppSpacing.fieldSpacing),
        TextButton(
          onPressed: _isSigningIn
              ? null
              : () => context.push('/guest-registration'),
          child: Text(t.auth.guest_registration.title),
        ),
      ],
    ),
  );
}
