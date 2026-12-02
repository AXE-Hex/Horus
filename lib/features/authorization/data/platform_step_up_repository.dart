import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/config/env_config.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/features/authorization/domain/authorization_repository.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

final platformStepUpRepositoryProvider =
    Provider.autoDispose<PlatformStepUpRepository>((ref) {
      final transport = http.Client();
      ref.onDispose(transport.close);
      return PlatformStepUpRepository(
        ref.watch(supabaseClientProvider),
        transport,
        Uri.parse(EnvConfig.supabaseUrl),
      );
    });

final class PlatformStepUpRepository {
  const PlatformStepUpRepository(this._client, this._transport, this._origin);

  final SupabaseClient _client;
  final http.Client _transport;
  final Uri _origin;

  static final _factorId = RegExp(
    r'^[a-f0-9]{8}(-[a-f0-9]{4}){3}-[a-f0-9]{12}$',
  );
  static final _verificationCode = RegExp(r'^[0-9]{6}$');
  static const _requestTimeout = Duration(seconds: 20);

  Future<List<AuthenticatorFactor>> verifiedFactors(
    String userId, {
    required bool Function() isCurrent,
  }) async {
    final session = _requireSession(userId);
    _requireSameSession(session, isCurrent);
    final result = await _client.auth
        .getUser(session.accessToken)
        .timeout(_requestTimeout);
    _requireSameSession(session, isCurrent);
    final user = result.user;
    if (user == null || user.id != userId) {
      throw StateError('Authenticator account unavailable');
    }
    return List<AuthenticatorFactor>.unmodifiable([
      for (final factor in user.factors ?? const <Factor>[])
        if (factor.factorType == FactorType.totp &&
            factor.status == FactorStatus.verified)
          (id: factor.id, displayName: factor.friendlyName),
    ]);
  }

  Future<void> verify(
    String userId, {
    required String factorId,
    required String code,
    required bool Function() isCurrent,
  }) async {
    if (!_factorId.hasMatch(factorId) || !_verificationCode.hasMatch(code)) {
      throw const FormatException('Invalid authenticator input');
    }
    final original = _requireSession(userId);
    _requireSameSession(original, isCurrent);
    final challenge = await _client.auth.mfa
        .challenge(factorId: factorId)
        .timeout(_requestTimeout);
    _requireSameSession(original, isCurrent);

    // The SDK's verify method installs its response before the caller can
    // check account identity. Keep the response inert until the scope check.
    final response = await _transport
        .post(
          _origin.resolve('/auth/v1/factors/$factorId/verify'),
          headers: {
            for (final entry in _client.auth.headers.entries)
              if (entry.key.toLowerCase() != 'authorization' &&
                  entry.key.toLowerCase() != 'content-type')
                entry.key: entry.value,
            'Authorization': 'Bearer ${original.accessToken}',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({'challenge_id': challenge.id, 'code': code}),
        )
        .timeout(_requestTimeout);
    _requireSameSession(original, isCurrent);
    if (response.statusCode != 200) {
      throw StateError('Authenticator verification failed');
    }
    final elevated = _decodeSession(response.body);
    if (elevated.user.id != userId) {
      throw StateError('Authenticator account changed');
    }
    _requireSameSession(original, isCurrent);
    // setInitialSession installs synchronously before notifying listeners.
    // There is no asynchronous gap between this fence and installation.
    await _client.auth.setInitialSession(jsonEncode(elevated.toJson()));
  }

  Session _requireSession(String userId) {
    final session = _client.auth.currentSession;
    if (session == null || session.user.id != userId) {
      throw StateError('Authenticator session unavailable');
    }
    return session;
  }

  void _requireSameSession(Session original, bool Function() isCurrent) {
    if (!isCurrent() ||
        _client.auth.currentSession?.accessToken != original.accessToken ||
        _client.auth.currentUser?.id != original.user.id) {
      throw StateError('Authenticator session changed');
    }
  }

  Session _decodeSession(String body) {
    try {
      final payload = jsonDecode(body);
      if (payload is Map<String, dynamic>) {
        final response = AuthMFAVerifyResponse.fromJson(payload);
        if (response.expiresIn > Duration.zero &&
            response.accessToken.isNotEmpty &&
            response.refreshToken.isNotEmpty) {
          return Session(
            accessToken: response.accessToken,
            tokenType: response.tokenType,
            user: response.user,
            expiresIn: response.expiresIn.inSeconds,
            refreshToken: response.refreshToken,
          );
        }
      }
    } catch (_) {
      // SDK parse errors may include the raw response. Do not propagate it.
    }
    throw const FormatException('Invalid authenticator session response');
  }
}
