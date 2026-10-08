import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:horus/core/config/supabase_client.dart';
import 'package:horus/features/academic/data/models/s2_grade_workspace.dart';

final s2GradingRepositoryProvider = Provider<S2GradingRepository>(
  (ref) => S2GradingRepository(ref.watch(supabaseClientProvider)),
);

class S2GradingRepository {
  const S2GradingRepository(this._client);

  final SupabaseClient _client;

  Future<S2GradeWorkspace?> loadWorkspace({
    required String courseId,
    required String semesterId,
  }) async {
    final context = await _client
        .from('s2_grading_contexts')
        .select('id')
        .eq('course_id', courseId)
        .eq('semester_id', semesterId)
        .maybeSingle();
    if (context == null) return null;
    final response = await _client.rpc(
      'get_s2_grading_workspace',
      params: {'p_context_id': context['id']},
    );
    return S2GradeWorkspace.fromJson(
      Map<String, dynamic>.from(response as Map),
    );
  }

  Future<void> createComponent({
    required String contextId,
    required String key,
    required String labelEn,
    required String labelAr,
    required String kind,
    required int maximumCents,
    required int displayOrder,
  }) async {
    await _client.rpc(
      'create_s2_grade_component',
      params: {
        'p_context_id': contextId,
        'p_component_key': key,
        'p_label_en': labelEn,
        'p_label_ar': labelAr,
        'p_component_kind': kind,
        'p_maximum_marks': s2CentsText(maximumCents),
        'p_display_order': displayOrder,
      },
    );
  }

  Future<void> updateComponent({
    required String contextId,
    required S2GradeComponent component,
    required String key,
    required String labelEn,
    required String labelAr,
    required String kind,
    required int maximumCents,
    required int displayOrder,
  }) async {
    await _client.rpc(
      'update_s2_grade_component',
      params: {
        'p_context_id': contextId,
        'p_component_id': component.id,
        'p_component_key': key,
        'p_label_en': labelEn,
        'p_label_ar': labelAr,
        'p_component_kind': kind,
        'p_maximum_marks': s2CentsText(maximumCents),
        'p_display_order': displayOrder,
      },
    );
  }

  Future<void> deleteComponent(String contextId, String componentId) async {
    await _client.rpc(
      'delete_s2_grade_component',
      params: {'p_context_id': contextId, 'p_component_id': componentId},
    );
  }

  Future<void> setComponentTaGrants({
    required String contextId,
    required String componentId,
    required List<String> taIds,
  }) async {
    await _client.rpc(
      'set_s2_grade_component_ta_grants',
      params: {
        'p_context_id': contextId,
        'p_component_id': componentId,
        'p_ta_ids': taIds,
      },
    );
  }

  Future<void> saveMarkBatch({
    required String contextId,
    required List<S2GradeMarkInput> entries,
  }) async {
    final payload = <Map<String, Object?>>[];
    for (final entry in entries) {
      final input = entry.value?.trim();
      final cents = input == null || input.isEmpty ? null : s2ParseCents(input);
      if (input != null && input.isNotEmpty && cents == null) {
        throw const S2GradeInputException.precision();
      }
      payload.add({
        'attempt_id': entry.attemptId,
        'component_id': entry.componentId,
        'mark': cents == null ? null : s2CentsText(cents),
      });
    }
    if (payload.isEmpty || payload.length > 500) {
      throw const S2GradeInputException.batchSize();
    }
    await _client.rpc(
      'save_s2_grade_mark_batch',
      params: {'p_context_id': contextId, 'p_entries': payload},
    );
  }

  Future<void> recordAbsence({
    required String contextId,
    required String attemptId,
    required String componentId,
  }) async {
    await _client.rpc(
      'record_s2_final_exam_absence',
      params: {
        'p_context_id': contextId,
        'p_attempt_id': attemptId,
        'p_component_id': componentId,
      },
    );
  }

  Future<void> clearAbsence({
    required String contextId,
    required String attemptId,
    required String componentId,
  }) async {
    await _client.rpc(
      'clear_s2_final_exam_absence',
      params: {
        'p_context_id': contextId,
        'p_attempt_id': attemptId,
        'p_component_id': componentId,
      },
    );
  }

  Future<void> submit(String contextId) async {
    await _client.rpc(
      'submit_s2_grading_context',
      params: {'p_context_id': contextId},
    );
  }
}

class S2GradeInputException implements Exception {
  const S2GradeInputException.precision();
  const S2GradeInputException.batchSize();
}

class S2GradeMarkInput {
  const S2GradeMarkInput({
    required this.attemptId,
    required this.componentId,
    required this.value,
  });

  final String attemptId;
  final String componentId;
  final String? value;
}
