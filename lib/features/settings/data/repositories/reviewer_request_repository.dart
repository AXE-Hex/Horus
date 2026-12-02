import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

typedef ReviewerRequestCursor = ({DateTime createdAt, String id});

enum ReviewerRequestState { submitted, withdrawn }

class ReviewerRequest {
  const ReviewerRequest({
    required this.id,
    required this.decisionCode,
    required this.state,
    required this.revision,
    required this.createdAt,
  });

  factory ReviewerRequest.fromJson(Map<String, dynamic> json) {
    return ReviewerRequest(
      id: json['id'] as String,
      decisionCode: json['decision_code'] as String,
      state: ReviewerRequestState.values.byName(json['state'] as String),
      revision: json['revision'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  final String id;
  final String decisionCode;
  final ReviewerRequestState state;
  final int revision;
  final DateTime createdAt;

  ReviewerRequestCursor get cursor => (createdAt: createdAt, id: id);
}

final reviewerRequestRepositoryProvider = Provider<ReviewerRequestRepository>(
  (ref) => ReviewerRequestRepository(ref.watch(supabaseClientProvider)),
);

class ReviewerRequestRepository {
  const ReviewerRequestRepository(this._client);

  static const pageSize = 25;
  final SupabaseClient _client;

  void _requireAccount(String userId) {
    if (_client.auth.currentUser?.id != userId) {
      throw StateError('Reviewer request account changed');
    }
  }

  Future<List<ReviewerRequest>?> listOwn(
    String userId, {
    ReviewerRequestCursor? before,
  }) async {
    _requireAccount(userId);
    try {
      final rows = await _client.rpc<List<dynamic>>(
        'h13_list_my_reviewer_requests',
        params: {
          'p_limit': pageSize,
          if (before != null) ...{
            'p_before_created_at': before.createdAt.toUtc().toIso8601String(),
            'p_before_id': before.id,
          },
        },
      );
      _requireAccount(userId);
      return List.unmodifiable(
        rows.map(
          (row) => ReviewerRequest.fromJson(row as Map<String, dynamic>),
        ),
      );
    } on PostgrestException catch (error) {
      _requireAccount(userId);
      if (error.code == 'PGRST202') return null;
      rethrow;
    }
  }

  Future<void> withdrawOwn(
    String userId,
    ReviewerRequest request,
    String operationId,
  ) async {
    _requireAccount(userId);
    final receipt = await _client.rpc<String>(
      'h13_withdraw_my_reviewer_request',
      params: {
        'p_request_id': request.id,
        'p_expected_revision': request.revision,
        'p_withdrawal_key': operationId,
      },
    );
    _requireAccount(userId);
    if (receipt != request.id) {
      throw StateError('Unexpected withdrawal receipt');
    }
  }
}
