import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/core/theme/horus_theme_extensions.dart';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/password_policy.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/auth/data/password_recovery_repository.dart';
import 'package:horus/shared/layout/horus_auth_layout.dart';
import 'package:image_picker/image_picker.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _studentId = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _emailFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _studentIdFocus = FocusNode();
  final _codeFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();
  RecoveryTicket? _ticket;
  String? _resetTicket;
  Uint8List? _image;
  String? _mime;
  String? _error;
  bool _busy = false;
  int _step = 0;
  DateTime? _lastSend;

  @override
  void dispose() {
    for (final controller in [
      _email,
      _phone,
      _studentId,
      _code,
      _password,
      _confirm,
    ]) {
      controller.dispose();
    }
    for (final focus in [
      _emailFocus,
      _phoneFocus,
      _studentIdFocus,
      _codeFocus,
      _passwordFocus,
      _confirmFocus,
    ]) {
      focus.dispose();
    }
    _image = null;
    _ticket = null;
    _resetTicket = null;
    super.dispose();
  }

  String _errorText(Object error) {
    if (error is RecoveryException) {
      return switch (error.code) {
        'invalid_or_expired_code' ||
        'invalid_code' => t.auth.recovery.code_error,
        'rate_limited' => t.auth.recovery.rate_limited,
        'unauthorized_reset' ||
        'recovery_expired' => t.auth.recovery.reset_error,
        'invalid_image' => t.auth.recovery.invalid_image,
        _ => t.auth.recovery.service_error,
      };
    }
    return t.auth.recovery.service_error;
  }

  Future<void> _perform(Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } catch (error) {
      if (mounted) setState(() => _error = _errorText(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _start() async {
    final email = _email.text.trim();
    final phone = _phone.text.trim();
    final studentId = _studentId.text.trim();
    final invalidEmail = !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
    final invalidPhone = !RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(phone);
    if (invalidEmail || invalidPhone || studentId.isEmpty) {
      setState(() => _error = t.auth.recovery.invalid_identity);
      (invalidEmail
              ? _emailFocus
              : invalidPhone
              ? _phoneFocus
              : _studentIdFocus)
          .requestFocus();
      return;
    }
    await _perform(() async {
      _ticket = await ref
          .read(passwordRecoveryRepositoryProvider)
          .start(email: email, phone: phone, studentId: studentId);
      if (mounted) setState(() => _step = 1);
    });
  }

  Future<void> _pickImage() async {
    await _perform(() async {
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      final mime = switch (picked.name.toLowerCase()) {
        final name when name.endsWith('.jpg') || name.endsWith('.jpeg') =>
          'image/jpeg',
        final name when name.endsWith('.png') => 'image/png',
        final name when name.endsWith('.webp') => 'image/webp',
        _ => '',
      };
      if (bytes.length < 32 || bytes.length > 5 * 1024 * 1024 || mime.isEmpty) {
        if (mounted) setState(() => _error = t.auth.recovery.invalid_image);
        return;
      }
      if (mounted) {
        setState(() {
          _image = bytes;
          _mime = mime;
        });
      }
    });
  }

  Future<void> _upload() async {
    if (_image == null || _mime == null) {
      setState(() => _error = t.auth.recovery.missing_image);
      return;
    }
    await _perform(() async {
      await ref
          .read(passwordRecoveryRepositoryProvider)
          .upload(_ticket!, _image!, _mime!);
      if (mounted) {
        setState(() {
          _image = null;
          _mime = null;
          _lastSend = DateTime.now();
          _step = 2;
        });
      }
    });
  }

  Future<void> _resend() async {
    if (_lastSend != null &&
        DateTime.now().difference(_lastSend!) < const Duration(seconds: 60)) {
      return;
    }
    await _perform(() async {
      await ref.read(passwordRecoveryRepositoryProvider).resend(_ticket!);
      if (mounted) setState(() => _lastSend = DateTime.now());
    });
  }

  Future<void> _verify() async {
    if (!RegExp(r'^\d{6}$').hasMatch(_code.text.trim())) {
      setState(() => _error = t.auth.recovery.invalid_code);
      _codeFocus.requestFocus();
      return;
    }
    await _perform(() async {
      _resetTicket = await ref
          .read(passwordRecoveryRepositoryProvider)
          .verify(_ticket!, _code.text.trim());
      if (mounted) {
        setState(() {
          _code.clear();
          _step = 3;
        });
      }
    });
  }

  Future<void> _reset() async {
    if (!PasswordPolicy.accepts(_password.text)) {
      setState(() => _error = t.auth.password_policy.requirements);
      _passwordFocus.requestFocus();
      return;
    }
    if (_password.text != _confirm.text) {
      setState(() => _error = t.auth.recovery.password_mismatch);
      _confirmFocus.requestFocus();
      return;
    }
    final initiatingUserId = ref.read(authControllerProvider).user?.id;
    await _perform(() async {
      await ref
          .read(passwordRecoveryRepositoryProvider)
          .reset(_ticket!, _resetTicket!, _password.text);
      if (!mounted) return;
      if (initiatingUserId != null &&
          ref.read(authControllerProvider).user?.id == initiatingUserId) {
        await ref.read(authControllerProvider.notifier).signOut();
      }
      if (mounted) {
        setState(() {
          for (final controller in [
            _email,
            _phone,
            _studentId,
            _code,
            _password,
            _confirm,
          ]) {
            controller.clear();
          }
          _ticket = null;
          _resetTicket = null;
          _step = 4;
        });
      }
    });
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType? keyboard,
    bool obscure = false,
    FocusNode? focusNode,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: TextField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: keyboard,
      obscureText: obscure,
      autocorrect: false,
      enableSuggestions: false,
      textDirection: TextDirection.ltr,
      textInputAction: TextInputAction.next,
      enabled: !_busy,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    ),
  );

  Widget _button(String label, VoidCallback action) => SizedBox(
    width: double.infinity,
    child: FilledButton(
      onPressed: _busy ? null : action,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: _busy
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(label),
      ),
    ),
  );

  Widget _content() {
    final copy = t.auth.recovery;
    switch (_step) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(copy.identity, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.fieldSpacing),
            _field(
              _email,
              copy.email,
              keyboard: TextInputType.emailAddress,
              focusNode: _emailFocus,
            ),
            _field(
              _phone,
              copy.phone,
              keyboard: TextInputType.phone,
              focusNode: _phoneFocus,
            ),
            _field(_studentId, copy.student_id, focusNode: _studentIdFocus),
            _button(copy.kContinue, _start),
          ],
        );
      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(copy.image, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(copy.image_hint),
            const SizedBox(height: AppSpacing.fieldSpacing),
            if (_image != null)
              Image.memory(
                _image!,
                height: 180,
                fit: BoxFit.contain,
                semanticLabel: copy.image,
              ),
            OutlinedButton.icon(
              onPressed: _busy ? null : _pickImage,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: Text(
                _image == null ? copy.choose_image : copy.replace_image,
              ),
            ),
            const SizedBox(height: AppSpacing.fieldSpacing),
            _button(copy.send_code, _upload),
          ],
        );
      case 2:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(copy.code, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(copy.code_hint),
            const SizedBox(height: AppSpacing.fieldSpacing),
            _field(
              _code,
              copy.code,
              keyboard: TextInputType.number,
              focusNode: _codeFocus,
            ),
            _button(copy.verify, _verify),
            TextButton(
              onPressed: _busy ? null : _resend,
              child: Text(copy.resend),
            ),
          ],
        );
      case 3:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(copy.password, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(t.auth.password_policy.requirements),
            const SizedBox(height: AppSpacing.fieldSpacing),
            _field(
              _password,
              copy.password,
              obscure: true,
              focusNode: _passwordFocus,
            ),
            _field(
              _confirm,
              copy.confirm_password,
              obscure: true,
              focusNode: _confirmFocus,
            ),
            _button(copy.set_password, _reset),
          ],
        );
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              Icons.check_circle_outline,
              size: 64,
              color: HorusSemanticColors.of(context).success,
            ),
            const SizedBox(height: AppSpacing.fieldSpacing),
            Text(
              copy.success_title,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(copy.success_body, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.sectionSpacing),
            _button(copy.login, () => context.go('/login')),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final copy = t.auth.recovery;
    return HorusAuthLayout(
      title: copy.intro,
      description: t.auth.experience.recovery_body,
      onBack: _busy ? null : () => context.go('/login'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_step < 4) ...[
            Text(
              t.auth.experience.recovery_progress(
                current: (_step + 1).toString(),
                total: '4',
              ),
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: (_step + 1) / 4,
                minHeight: 6,
              ),
            ),
            const SizedBox(height: AppSpacing.sectionSpacing),
          ],
          _content(),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ),
          if (_step != 4) ...[
            const SizedBox(height: AppSpacing.sectionSpacing),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(
                copy.it_title,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(copy.it_body),
                ),
              ],
            ),
            TextButton(
              onPressed: _busy ? null : () => context.go('/login'),
              child: Text(copy.cancel),
            ),
          ],
        ],
      ),
    );
  }
}
