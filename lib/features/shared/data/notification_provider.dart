import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/data/db_row.dart';
import 'package:horus/core/error/app_error_mapper.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';
import 'package:horus/features/shared/data/repositories/shared_repository.dart';

part 'notification_provider.g.dart';

enum NotificationCategory { academic, finance, security, social, general }

class AppNotification {
  final String id;
  final String title;
  final String message;
  final DateTime timestamp;
  final NotificationCategory category;
  final bool isRead;
  final String? titleAr;
  final String? messageAr;
  final String? actionUrl;

  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    required this.category,
    this.isRead = false,
    this.titleAr,
    this.messageAr,
    this.actionUrl,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'message': message,
    'timestamp': timestamp.toIso8601String(),
    'category': category.name,
    'isRead': isRead,
    'titleAr': titleAr,
    'messageAr': messageAr,
    'actionUrl': actionUrl,
  };

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final row = DbRow(json, context: 'notification cache row');
    return AppNotification(
      id: row.requiredString('id'),
      title: row.requiredString('title'),
      message: row.requiredString('message'),
      timestamp: row.requiredDateTime('timestamp'),
      category: row.enumValue(
        'category',
        NotificationCategory.values,
        NotificationCategory.general,
      ),
      isRead: row.boolOr('isRead', false),
      titleAr: row.optionalString('titleAr'),
      messageAr: row.optionalString('messageAr'),
      actionUrl: row.optionalString('actionUrl'),
    );
  }

  factory AppNotification.fromRecord(NotificationRecord record) {
    final category = switch (record.type) {
      NotificationType.error ||
      NotificationType.warning => NotificationCategory.security,
      NotificationType.success => NotificationCategory.academic,
      _ => NotificationCategory.general,
    };
    return AppNotification(
      id: record.id,
      title: record.title,
      message: record.message,
      timestamp: record.createdAt,
      category: category,
      isRead: record.isRead,
      titleAr: record.titleAr,
      messageAr: record.messageAr,
      actionUrl: record.actionUrl,
    );
  }

  AppNotification copyWith({bool? isRead}) => AppNotification(
    id: id,
    title: title,
    message: message,
    timestamp: timestamp,
    category: category,
    isRead: isRead ?? this.isRead,
    titleAr: titleAr,
    messageAr: messageAr,
    actionUrl: actionUrl,
  );
}

const notificationPageSize = 30;

class NotificationPage {
  const NotificationPage({
    this.items = const [],
    this.nextOffset = 0,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.isUpdating = false,
    this.loadMoreFailed = false,
    this.updateFailed = false,
  });

  final List<AppNotification> items;
  final int nextOffset;
  final bool hasMore;
  final bool isLoadingMore;
  final bool isUpdating;
  final bool loadMoreFailed;
  final bool updateFailed;

  NotificationPage copyWith({
    List<AppNotification>? items,
    int? nextOffset,
    bool? hasMore,
    bool? isLoadingMore,
    bool? isUpdating,
    bool? loadMoreFailed,
    bool? updateFailed,
  }) => NotificationPage(
    items: items ?? this.items,
    nextOffset: nextOffset ?? this.nextOffset,
    hasMore: hasMore ?? this.hasMore,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    isUpdating: isUpdating ?? this.isUpdating,
    loadMoreFailed: loadMoreFailed ?? this.loadMoreFailed,
    updateFailed: updateFailed ?? this.updateFailed,
  );
}

// Fetch failures stay visible until the user explicitly retries.
Duration? notificationRetry(int retryCount, Object error) => null;

@Riverpod(keepAlive: true, retry: notificationRetry)
class NotificationController extends _$NotificationController {
  int _generation = 0;

  SharedRepository get _repository => ref.read(sharedRepositoryProvider);

  bool _isCurrent(int generation, String userId) {
    if (!ref.mounted || generation != _generation) return false;
    final auth = ref.read(authControllerProvider);
    return auth.user?.id == userId &&
        auth.isReady &&
        auth.hasPermission(RolePermission.viewNotifications);
  }

  @override
  Future<NotificationPage> build() async {
    final scope = ref.watch(
      authControllerProvider.select(
        (auth) => (
          auth.user?.id,
          auth.isReady && auth.hasPermission(RolePermission.viewNotifications),
        ),
      ),
    );
    final generation = ++_generation;
    if (scope.$1 == null || !scope.$2) return const NotificationPage();
    try {
      final rows = await _repository.getNotifications(
        scope.$1!,
        limit: notificationPageSize,
      );
      if (!_isCurrent(generation, scope.$1!)) return const NotificationPage();
      return NotificationPage(
        items: rows.map(AppNotification.fromRecord).toList(),
        nextOffset: rows.length,
        hasMore: rows.length == notificationPageSize,
      );
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(AppErrorMapper.map(error), stackTrace);
    }
  }

  Future<void> loadMore() async {
    final current = state.value;
    final userId = ref.read(authControllerProvider).user?.id;
    final generation = _generation;
    if (state.isLoading ||
        current == null ||
        userId == null ||
        !current.hasMore ||
        current.isLoadingMore ||
        current.isUpdating ||
        !_isCurrent(generation, userId)) {
      return;
    }
    state = AsyncData(
      current.copyWith(isLoadingMore: true, loadMoreFailed: false),
    );
    try {
      final rows = await _repository.getNotifications(
        userId,
        offset: current.nextOffset,
        limit: notificationPageSize,
      );
      if (!_isCurrent(generation, userId)) return;
      final ids = current.items.map((note) => note.id).toSet();
      state = AsyncData(
        current.copyWith(
          items: [
            ...current.items,
            ...rows
                .where((row) => ids.add(row.id))
                .map(AppNotification.fromRecord),
          ],
          nextOffset: current.nextOffset + rows.length,
          hasMore: rows.length == notificationPageSize,
          isLoadingMore: false,
          loadMoreFailed: false,
        ),
      );
    } catch (_) {
      if (_isCurrent(generation, userId)) {
        state = AsyncData(current.copyWith(loadMoreFailed: true));
      }
    }
  }

  Future<bool> markAsRead(String id) => _acknowledge(id: id);

  Future<bool> markAllAsRead() => _acknowledge();

  Future<bool> _acknowledge({String? id}) async {
    final current = state.value;
    final userId = ref.read(authControllerProvider).user?.id;
    final generation = _generation;
    if (state.isLoading ||
        current == null ||
        userId == null ||
        current.isUpdating ||
        current.isLoadingMore ||
        !_isCurrent(generation, userId)) {
      return false;
    }
    if (id != null && !current.items.any((note) => note.id == id)) return false;
    if (id != null &&
        current.items.any((note) => note.id == id && note.isRead)) {
      return true;
    }
    state = AsyncData(current.copyWith(isUpdating: true, updateFailed: false));
    try {
      final confirmed = id == null
          ? await _repository.markAllAsRead(userId)
          : await _repository.markAsRead(id, userId);
      if (!_isCurrent(generation, userId)) return false;
      final expected = current.items.where(
        (note) => !note.isRead && (id == null || note.id == id),
      );
      final success = expected.every((note) => confirmed.contains(note.id));
      state = AsyncData(
        current.copyWith(
          items: notificationsAfterMarkAllRead(
            current.items,
            confirmedIds: confirmed,
          ),
          isUpdating: false,
          updateFailed: !success,
        ),
      );
      return success;
    } catch (_) {
      if (_isCurrent(generation, userId)) {
        state = AsyncData(current.copyWith(updateFailed: true));
      }
      return false;
    }
  }
}

List<AppNotification> notificationsAfterMarkAllRead(
  List<AppNotification> notifications, {
  required Set<String> confirmedIds,
}) => notifications
    .map(
      (note) =>
          confirmedIds.contains(note.id) ? note.copyWith(isRead: true) : note,
    )
    .toList();
