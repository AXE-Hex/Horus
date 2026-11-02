import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final passwordRecoveryRepositoryProvider = Provider<PasswordRecoveryRepository>(
  (ref) => PasswordRecoveryRepository(ref.read(supabaseClientProvider)),
);

class RecoveryTicket {
  const RecoveryTicket(this.id, this.secret);
  final String id;
  final String secret;
}

class PasswordRecoveryRepository {
  const PasswordRecoveryRepository(this._client);
  final SupabaseClient _client;

  Future<Map<String, dynamic>> _call(Map<String, dynamic> body) async {
    final FunctionResponse response;
    try {
      response = await _client.functions.invoke(
        'password-recovery',
        body: body,
      );
    } on FunctionException catch (error) {
      final details = error.details;
      if (details is Map && details['error'] is String) {
        throw RecoveryException(details['error'] as String);
      }
      throw const RecoveryException('unavailable');
    }
    final data = response.data;
    if (data is! Map<String, dynamic>) {
      throw const RecoveryException('unavailable');
    }
    if (data['error'] is String) {
      throw RecoveryException(data['error'] as String);
    }
    return data;
  }

  Future<RecoveryTicket> start({
    required String email,
    required String phone,
    required String studentId,
  }) async {
    final data = await _call({
      'action': 'start',
      'email': email,
      'phone': phone,
      'studentId': studentId,
    });
    return RecoveryTicket(data['id'] as String, data['ticket'] as String);
  }

  Future<void> upload(
    RecoveryTicket ticket,
    Uint8List bytes,
    String mime,
  ) async {
    await _call({
      'action': 'upload',
      'id': ticket.id,
      'ticket': ticket.secret,
      'mime': mime,
      'image': base64Encode(bytes),
    });
  }

  Future<void> resend(RecoveryTicket ticket) async {
    await _call({'action': 'resend', 'id': ticket.id, 'ticket': ticket.secret});
  }

  Future<String> verify(RecoveryTicket ticket, String code) async {
    final data = await _call({
      'action': 'verify',
      'id': ticket.id,
      'ticket': ticket.secret,
      'code': code,
    });
    return data['resetTicket'] as String;
  }

  Future<void> reset(
    RecoveryTicket ticket,
    String resetTicket,
    String password,
  ) async {
    await _call({
      'action': 'reset',
      'id': ticket.id,
      'ticket': ticket.secret,
      'resetTicket': resetTicket,
      'password': password,
    });
  }
}

class RecoveryException implements Exception {
  const RecoveryException(this.code);
  final String code;
}
