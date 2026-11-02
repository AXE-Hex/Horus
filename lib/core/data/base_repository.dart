import 'package:horus/core/i18n/strings.g.dart';
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:horus/core/error/app_error_mapper.dart';
import 'package:horus/core/error/app_exception.dart';

class BaseRepository {
  final SupabaseClient client;

  BaseRepository(this.client);

  static final RegExp _identifier = RegExp(r'^[a-z_][a-z0-9_]*$');

  String _safeIdentifier(String value, String label) {
    if (!_identifier.hasMatch(value)) {
      throw ValidationException(
        code: 'REPOSITORY-IDENTIFIER',
        message: t.resource_errors.invalid_repository(
          label: switch (label) {
            'table' => t.resource_errors.identifier_table,
            'filter column' => t.resource_errors.identifier_filter_column,
            'order column' => t.resource_errors.identifier_order_column,
            'storage bucket' => t.resource_errors.identifier_storage_bucket,
            _ => label,
          },
        ),
      );
    }
    return value;
  }

  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on AppException {
      rethrow;
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<List<Map<String, dynamic>>> fetchAll(
    String table, {
    String? orderBy,
    bool ascending = true,
    Map<String, dynamic>? filters,
    int? limit,
  }) => _guard(() async {
    var query = client.from(_safeIdentifier(table, 'table')).select();

    if (filters != null) {
      for (final entry in filters.entries) {
        query = query.eq(
          _safeIdentifier(entry.key, 'filter column'),
          entry.value,
        );
      }
    }

    final safeOrder = orderBy == null
        ? null
        : _safeIdentifier(orderBy, 'order column');
    if (limit != null && (limit < 1 || limit > 1000)) {
      throw ValidationException(
        code: 'REPOSITORY-LIMIT',
        message: t.resource_errors.invalid_limit,
      );
    }
    final List<dynamic> rows;
    if (safeOrder != null && limit != null) {
      rows = await query.order(safeOrder, ascending: ascending).limit(limit);
    } else if (safeOrder != null) {
      rows = await query.order(safeOrder, ascending: ascending);
    } else if (limit != null) {
      rows = await query.limit(limit);
    } else {
      rows = await query;
    }
    return _rows(rows);
  });

  Future<List<Map<String, dynamic>>> fetchPage(
    String table, {
    required int offset,
    int limit = 50,
    String? orderBy,
    bool ascending = true,
  }) => _guard(() async {
    if (offset < 0 || limit < 1 || limit > 1000) {
      throw ValidationException(
        code: 'REPOSITORY-PAGE',
        message: t.resource_errors.invalid_page,
      );
    }
    final query = client.from(_safeIdentifier(table, 'table')).select();
    final rows = orderBy == null
        ? await query.range(offset, offset + limit - 1)
        : await query
              .order(
                _safeIdentifier(orderBy, 'order column'),
                ascending: ascending,
              )
              .range(offset, offset + limit - 1);
    return _rows(rows);
  });

  Future<Map<String, dynamic>> fetchById(String table, String id) =>
      _guard(() async {
        final result = await client
            .from(_safeIdentifier(table, 'table'))
            .select()
            .eq('id', id)
            .single();
        return Map<String, dynamic>.from(result);
      });

  Future<List<Map<String, dynamic>>> fetchWhere(
    String table,
    String column,
    Object value, {
    String? orderBy,
    bool ascending = true,
  }) => _guard(() async {
    final query = client
        .from(_safeIdentifier(table, 'table'))
        .select()
        .eq(_safeIdentifier(column, 'filter column'), value);
    final List<dynamic> rows = orderBy == null
        ? await query
        : await query.order(
            _safeIdentifier(orderBy, 'order column'),
            ascending: ascending,
          );
    return _rows(rows);
  });

  Future<Map<String, dynamic>> insert(
    String table,
    Map<String, dynamic> data,
  ) => _guard(() async {
    final result = await client
        .from(_safeIdentifier(table, 'table'))
        .insert(data)
        .select()
        .single();
    return Map<String, dynamic>.from(result);
  });

  Future<List<Map<String, dynamic>>> insertMany(
    String table,
    List<Map<String, dynamic>> rows,
  ) => _guard(() async {
    final result = await client
        .from(_safeIdentifier(table, 'table'))
        .insert(rows)
        .select();
    return _rows(result);
  });

  Future<Map<String, dynamic>> update(
    String table,
    String id,
    Map<String, dynamic> data,
  ) => _guard(() async {
    final result = await client
        .from(_safeIdentifier(table, 'table'))
        .update(data)
        .eq('id', id)
        .select()
        .single();
    return Map<String, dynamic>.from(result);
  });

  Future<Map<String, dynamic>> upsert(
    String table,
    Map<String, dynamic> data,
  ) => _guard(() async {
    final result = await client
        .from(_safeIdentifier(table, 'table'))
        .upsert(data)
        .select()
        .single();
    return Map<String, dynamic>.from(result);
  });

  Future<void> softDelete(String table, String id) => _guard(() async {
    final rows = await client
        .from(_safeIdentifier(table, 'table'))
        .update({'deleted_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', id)
        .select('id');
    if (rows.isEmpty) {
      throw MappedAppException(
        kind: AppErrorKind.notFound,
        code: 'REPOSITORY-NOT-FOUND',
        message: t.resource_errors.record_missing,
      );
    }
  });

  Future<void> hardDelete(String table, String id) => _guard(() async {
    final rows = await client
        .from(_safeIdentifier(table, 'table'))
        .delete()
        .eq('id', id)
        .select('id');
    if (rows.isEmpty) {
      throw MappedAppException(
        kind: AppErrorKind.notFound,
        code: 'REPOSITORY-NOT-FOUND',
        message: t.resource_errors.record_missing,
      );
    }
  });

  RealtimeChannel subscribe(
    String table, {
    required void Function(PostgresChangePayload payload) onInsert,
    void Function(PostgresChangePayload payload)? onUpdate,
    void Function(PostgresChangePayload payload)? onDelete,
  }) {
    final safeTable = _safeIdentifier(table, 'table');
    final channel = client
        .channel('${safeTable}_changes')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: safeTable,
          callback: onInsert,
        );

    if (onUpdate != null) {
      channel.onPostgresChanges(
        event: PostgresChangeEvent.update,
        schema: 'public',
        table: safeTable,
        callback: onUpdate,
      );
    }

    if (onDelete != null) {
      channel.onPostgresChanges(
        event: PostgresChangeEvent.delete,
        schema: 'public',
        table: safeTable,
        callback: onDelete,
      );
    }

    channel.subscribe();
    return channel;
  }

  Future<String> uploadFile(
    String bucket,
    String path,
    List<int> bytes, {
    String? contentType,
  }) => _guard(() async {
    final safeBucket = _safeIdentifier(bucket, 'storage bucket');
    await client.storage
        .from(safeBucket)
        .uploadBinary(
          path,
          Uint8List.fromList(bytes),
          fileOptions: FileOptions(contentType: contentType),
        );
    if (safeBucket == 'avatars') {
      return client.storage.from(safeBucket).getPublicUrl(path);
    }
    return client.storage.from(safeBucket).createSignedUrl(path, 3600);
  });

  Future<String> getSignedUrl(
    String bucket,
    String path, {
    int expiresIn = 3600,
  }) => _guard(() async {
    if (expiresIn < 1 || expiresIn > 604800) {
      throw ValidationException(
        code: 'REPOSITORY-URL-EXPIRY',
        message: t.resource_errors.invalid_link_duration,
      );
    }
    return client.storage
        .from(_safeIdentifier(bucket, 'storage bucket'))
        .createSignedUrl(path, expiresIn);
  });

  List<Map<String, dynamic>> _rows(List<dynamic> rows) => [
    for (final row in rows)
      if (row is Map)
        Map<String, dynamic>.from(row)
      else
        throw const FormatException(
          'Repository response row is not an object.',
        ),
  ];
}
