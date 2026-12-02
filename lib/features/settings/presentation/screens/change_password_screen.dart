import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/password_policy.dart';
import 'package:horus/core/error/app_error_mapper.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_button.dart';
import 'package:horus/shared/widgets/app_text_field.dart';
import 'package:horus/shared/widgets/horus_app_bar.dart';

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  int _ownerRevision = 0;
  late final ProviderSubscription<String?> _identitySubscription;

  @override
  void initState() {
    super.initState();
    _identitySubscription = ref.listenManual(
      authControllerProvider.select((actor) => actor.user?.id),
      (previous, next) {
        if (previous == next) return;
        _ownerRevision++;
        setState(() {
          _newPasswordController.clear();
          _confirmPasswordController.clear();
          _isLoading = false;
          _obscureNew = true;
          _obscureConfirm = true;
        });
      },
    );
  }

  @override
  void dispose() {
    _identitySubscription.close();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _changePassword() async {
    if (_isLoading) return;
    final ownerId = ref.read(authControllerProvider).user?.id;
    if (ownerId == null) {
      _showMessage(t.auth.password_policy.sign_in_again, isError: true);
      return;
    }
    final ownerRevision = _ownerRevision;
    final ownerRoute = ModalRoute.of(context);
    final newPass = _newPasswordController.text;
    final confirmPass = _confirmPasswordController.text;

    if (newPass.isEmpty || confirmPass.isEmpty) {
      _showMessage(t.settings.please_fill_all_fields, isError: true);
      return;
    }
    if (!PasswordPolicy.accepts(newPass)) {
      _showMessage(t.auth.password_policy.requirements, isError: true);
      return;
    }
    if (newPass != confirmPass) {
      _showMessage(t.settings.passwords_do_not_match, isError: true);
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ref.read(authControllerProvider.notifier).updatePassword(newPass);
      if (!mounted) return;
      if (!_ownsOperation(ownerId, ownerRevision) ||
          ownerRoute?.isCurrent != true) {
        return;
      }
      _showMessage(t.settings.password_changed_successfully);
      context.backToHorus();
    } catch (error) {
      if (!_ownsOperation(ownerId, ownerRevision) ||
          ownerRoute?.isCurrent != true) {
        return;
      }
      _showMessage(_passwordFailureMessage(error), isError: true);
    } finally {
      if (_ownsOperation(ownerId, ownerRevision)) {
        setState(() => _isLoading = false);
      }
    }
  }

  bool _ownsOperation(String ownerId, int revision) =>
      mounted &&
      revision == _ownerRevision &&
      ref.read(authControllerProvider).user?.id == ownerId;

  String _passwordFailureMessage(Object error) {
    final failure = AppErrorMapper.map(error);
    final copy = t.auth.password_policy;
    if (failure.code == 'AUTH-WEAK-PASSWORD') return copy.rejected;
    return switch (failure.kind) {
      AppErrorKind.network => copy.network_error,
      AppErrorKind.rateLimited => copy.rate_limited,
      AppErrorKind.unauthorized => copy.sign_in_again,
      AppErrorKind.forbidden => copy.not_allowed,
      _ => copy.update_failed,
    };
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => HorusPageScaffold(
    appBar: HorusAppBar(
      title: Text(t.settings.change_password),
      leading: BackButton(onPressed: () => context.backToHorus()),
    ),
    body: ListView(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.xl),
      children: [
        const Icon(Icons.lock_outline, size: 48),
        const SizedBox(height: AppSpacing.fieldSpacing),
        Text(
          t.settings.enter_your_new_password,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.sectionSpacing),
        HorusTextField(
          label: t.settings.new_password,
          controller: _newPasswordController,
          obscureText: _obscureNew,
          prefixIcon: const Icon(Icons.lock_outline),
          suffixIcon: IconButton(
            tooltip: t.settings.new_password,
            icon: Icon(_obscureNew ? Icons.visibility : Icons.visibility_off),
            onPressed: () => setState(() => _obscureNew = !_obscureNew),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          t.auth.password_policy.requirements,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: AppSpacing.fieldSpacing),
        HorusTextField(
          label: t.settings.confirm_password,
          controller: _confirmPasswordController,
          obscureText: _obscureConfirm,
          prefixIcon: const Icon(Icons.lock_outline),
          suffixIcon: IconButton(
            tooltip: t.settings.confirm_password,
            icon: Icon(
              _obscureConfirm ? Icons.visibility : Icons.visibility_off,
            ),
            onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
          ),
        ),
        const SizedBox(height: AppSpacing.sectionSpacing),
        HorusButton(
          text: t.settings.change_password,
          icon: const Icon(Icons.lock_reset_outlined),
          isLoading: _isLoading,
          onPressed: _isLoading ? null : _changePassword,
        ),
      ],
    ),
  );
}
