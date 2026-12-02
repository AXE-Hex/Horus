import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/password_policy.dart';
import 'package:horus/core/router/route_guard.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/shared/widgets/app_button.dart';
import 'package:horus/shared/layout/horus_auth_layout.dart';
import 'package:horus/shared/widgets/app_text_field.dart';

class GuestRegistrationScreen extends ConsumerStatefulWidget {
  const GuestRegistrationScreen({super.key});

  @override
  ConsumerState<GuestRegistrationScreen> createState() =>
      _GuestRegistrationScreenState();
}

class _GuestRegistrationScreenState
    extends ConsumerState<GuestRegistrationScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  bool _submitting = false;
  bool _obscure = true;
  bool _confirmationSent = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_submitting) return;
    final localized = t.auth.guest_registration;
    if (_name.text.trim().isEmpty || !isUniversityEmail(_email.text)) {
      _show(localized.validation);
      return;
    }
    if (!PasswordPolicy.accepts(_password.text)) {
      _show(t.auth.password_policy.requirements);
      return;
    }
    if (_password.text != _confirmation.text) {
      _show(localized.password_mismatch);
      return;
    }

    setState(() => _submitting = true);
    await ref
        .read(authControllerProvider.notifier)
        .signUp(
          email: _email.text,
          password: _password.text,
          fullName: _name.text.trim(),
        );
    if (!mounted) return;

    final auth = ref.read(authControllerProvider);
    if (auth.error == 'confirmation_required') {
      setState(() {
        _submitting = false;
        _confirmationSent = true;
      });
      return;
    }
    if (auth.error != null) {
      _show(
        auth.error == 'invalid_university_email'
            ? t.auth.login.invalid_email
            : localized.request_failed,
      );
      setState(() => _submitting = false);
      return;
    }
    if (auth.isAuthenticated) {
      context.go(resolveInitialDestination(auth));
    } else {
      context.go('/login');
    }
  }

  void _show(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final copy = t.auth.guest_registration;
    return HorusAuthLayout(
      title: _confirmationSent
          ? t.auth.experience.confirm_email_title
          : copy.title,
      description: _confirmationSent
          ? copy.confirmation_required
          : copy.subtitle,
      onBack: _submitting ? null : () => context.go('/login'),
      child: _confirmationSent
          ? AppButton(
              text: t.auth.login.submit,
              onPressed: () => context.go('/login'),
            )
          : AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppTextField(
                    label: copy.full_name,
                    controller: _name,
                    enabled: !_submitting,
                    autofillHints: const [AutofillHints.name],
                    prefixIcon: const Icon(Icons.person_outline),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: AppSpacing.fieldSpacing),
                  AppTextField(
                    label: copy.email,
                    controller: _email,
                    enabled: !_submitting,
                    autofillHints: const [AutofillHints.username],
                    prefixIcon: const Icon(Icons.alternate_email),
                    textDirection: TextDirection.ltr,
                    hintText: t.auth.login.email_hint,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: AppSpacing.fieldSpacing),
                  AppTextField(
                    label: copy.password,
                    controller: _password,
                    enabled: !_submitting,
                    autofillHints: const [AutofillHints.newPassword],
                    obscureText: _obscure,
                    prefixIcon: const Icon(Icons.lock_outline),
                    textInputAction: TextInputAction.next,
                    suffixIcon: IconButton(
                      tooltip: _obscure
                          ? t.glass_ui.show_password
                          : t.glass_ui.hide_password,
                      onPressed: () => setState(() => _obscure = !_obscure),
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    t.auth.password_policy.requirements,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.fieldSpacing),
                  AppTextField(
                    label: copy.confirm_password,
                    controller: _confirmation,
                    enabled: !_submitting,
                    obscureText: _obscure,
                    autofillHints: const [AutofillHints.newPassword],
                    prefixIcon: const Icon(Icons.lock_reset_outlined),
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _register(),
                  ),
                  const SizedBox(height: AppSpacing.sectionSpacing),
                  AppButton(
                    text: copy.submit,
                    isLoading: _submitting,
                    onPressed: _submitting ? null : _register,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextButton(
                    onPressed: _submitting ? null : () => context.go('/login'),
                    child: Text(copy.already_have_account),
                  ),
                ],
              ),
            ),
    );
  }
}
