import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/models/profile_model.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';
import 'package:horus/features/shared/data/notification_action.dart';
import 'package:horus/features/shared/presentation/providers/notification_provider.dart';
import 'package:horus/features/shared/data/repositories/shared_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show SupabaseClient, AuthClientOptions, User;

AuthState identity(String id, {bool permitted = true}) => AuthState(
  user: User(
    id: id,
    appMetadata: const {},
    userMetadata: const {},
    aud: 'authenticated',
    createdAt: '2026-10-04T00:00:00Z',
  ),
  profile: ProfileModel(
    id: id,
    email: '$id@example.invalid',
    fullName: id,
    roles: const [UserRole.student],
    isActive: true,
    createdAt: DateTime.utc(2026),
    updatedAt: DateTime.utc(2026),
  ),
  permissionCodes: permitted
      ? {RolePermission.viewNotifications.code, RolePermission.viewProfile.code}
      : {},
);

class IdentityController extends AuthController {
  @override
  AuthState build() => identity('first');
  void replace(AuthState value) => state = value;
}

NotificationRecord notice(String id, String user) => NotificationRecord(
  id: id,
  userId: user,
  title: id,
  titleAr: 'إشعار $id',
  message: 'Body',
  messageAr: 'نص الإشعار',
  actionUrl: '/feed',
  type: NotificationType.info,
  isRead: false,
  createdAt: DateTime.utc(2026),
);

class Notifications extends SharedRepository {
  Notifications(super.client);
  Future<List<NotificationRecord>> Function(String, int)? fetch;
  Future<Set<String>> Function(String)? acknowledge;
  int fetches = 0;

  @override
  Future<List<NotificationRecord>> getNotifications(
    String userId, {
    int offset = 0,
    int limit = 50,
  }) async {
    expect(limit, notificationPageSize);
    fetches++;
    return fetch == null ? [notice('notice', userId)] : fetch!(userId, offset);
  }

  @override
  Future<Set<String>> markAsRead(String id, String userId) async =>
      acknowledge == null ? {} : acknowledge!(id);

  @override
  Future<Set<String>> markAllAsRead(String userId) async =>
      acknowledge == null ? {} : acknowledge!('all');
}

(ProviderContainer, Notifications) fixture() {
  final client = SupabaseClient(
    'http://localhost:54321',
    'test-public-key',
    authOptions: const AuthClientOptions(autoRefreshToken: false),
  );
  final repository = Notifications(client);
  final container = ProviderContainer(
    overrides: [
      authControllerProvider.overrideWith(IdentityController.new),
      sharedRepositoryProvider.overrideWithValue(repository),
    ],
  );
  addTearDown(() async {
    container.dispose();
    await client.dispose();
  });
  return (container, repository);
}

void main() {
  test('initial backend failure is error, never an empty success', () async {
    final (container, repository) = fixture();
    repository.fetch = (_, _) async =>
        throw StateError('private database detail');
    await expectLater(
      container.read(notificationControllerProvider.future),
      throwsException,
    );
    expect(container.read(notificationControllerProvider).hasError, isTrue);
  });

  test(
    'paging deduplicates overlap and retry keeps the same bounded offset',
    () async {
      final (container, repository) = fixture();
      final offsets = <int>[];
      var failMore = true;
      repository.fetch = (user, offset) async {
        offsets.add(offset);
        if (offset == 0) {
          return List.generate(notificationPageSize, (i) => notice('$i', user));
        }
        if (failMore) throw StateError('Network unavailable');
        return [notice('29', user), notice('30', user)];
      };
      await container.read(notificationControllerProvider.future);
      final controller = container.read(
        notificationControllerProvider.notifier,
      );
      await controller.loadMore();
      expect(
        container.read(notificationControllerProvider).value!.items.length,
        30,
      );
      expect(
        container.read(notificationControllerProvider).value!.loadMoreFailed,
        isTrue,
      );
      failMore = false;
      await controller.loadMore();
      final page = container.read(notificationControllerProvider).value!;
      expect(page.items.length, 31);
      expect(page.hasMore, isFalse);
      expect(page.nextOffset, 32);
      expect(offsets, [0, 30, 30]);
    },
  );

  test('read state waits for confirmation and zero rows stay unread', () async {
    final (container, repository) = fixture();
    await container.read(notificationControllerProvider.future);
    final controller = container.read(notificationControllerProvider.notifier);
    final pending = Completer<Set<String>>();
    repository.acknowledge = (_) => pending.future;
    final operation = controller.markAsRead('notice');
    expect(
      container.read(notificationControllerProvider).value!.items.single.isRead,
      isFalse,
    );
    pending.complete({});
    expect(await operation, isFalse);
    expect(
      container.read(notificationControllerProvider).value!.updateFailed,
      isTrue,
    );
    expect(
      container.read(notificationControllerProvider).value!.items.single.isRead,
      isFalse,
    );
    repository.acknowledge = (_) async => {'notice'};
    expect(await controller.markAsRead('notice'), isTrue);
    expect(
      container.read(notificationControllerProvider).value!.items.single.isRead,
      isTrue,
    );
  });

  test('bulk confirmation updates only returned notification IDs', () async {
    final (container, repository) = fixture();
    repository.fetch = (user, _) async => [
      notice('a', user),
      notice('b', user),
    ];
    repository.acknowledge = (_) async => {'a', 'unloaded-row'};
    await container.read(notificationControllerProvider.future);
    expect(
      await container
          .read(notificationControllerProvider.notifier)
          .markAllAsRead(),
      isFalse,
    );
    final notes = container.read(notificationControllerProvider).value!.items;
    expect(notes[0].isRead, isTrue);
    expect(notes[1].isRead, isFalse);
  });

  test(
    'permission loss clears data and late read confirmation is discarded',
    () async {
      final (container, repository) = fixture();
      final pending = Completer<Set<String>>();
      repository.acknowledge = (_) => pending.future;
      await container.read(notificationControllerProvider.future);
      final operation = container
          .read(notificationControllerProvider.notifier)
          .markAsRead('notice');
      (container.read(authControllerProvider.notifier) as IdentityController)
          .replace(identity('first', permitted: false));
      expect(
        (await container.read(notificationControllerProvider.future)).items,
        isEmpty,
      );
      pending.complete({'notice'});
      expect(await operation, isFalse);
      expect(
        container.read(notificationControllerProvider).value!.items,
        isEmpty,
      );
      expect(repository.fetches, 1);
    },
  );

  test(
    'account switch discards a previous identity next-page response',
    () async {
      final (container, repository) = fixture();
      final pending = Completer<List<NotificationRecord>>();
      repository.fetch = (user, offset) async => offset > 0
          ? pending.future
          : List.generate(
              notificationPageSize,
              (i) => notice('$user-$i', user),
            );
      await container.read(notificationControllerProvider.future);
      final operation = container
          .read(notificationControllerProvider.notifier)
          .loadMore();
      (container.read(authControllerProvider.notifier) as IdentityController)
          .replace(identity('second'));
      final current = await container.read(
        notificationControllerProvider.future,
      );
      expect(current.items.first.id, 'second-0');
      pending.complete([notice('first-secret', 'first')]);
      await operation;
      expect(
        container
            .read(notificationControllerProvider)
            .value!
            .items
            .any((note) => note.id == 'first-secret'),
        isFalse,
      );
    },
  );

  test(
    'Arabic content survives mapping and actions remain permission guarded',
    () {
      final mapped = AppNotification.fromRecord(notice('1', 'first'));
      expect(mapped.titleAr, 'إشعار 1');
      expect(mapped.messageAr, 'نص الإشعار');
      expect(mapped.copyWith(isRead: true).actionUrl, '/feed');
      expect(permittedNotificationAction('/feed', identity('first')), '/feed');
      for (final invalid in [
        'https://example.com',
        '//evil.com/feed',
        '/feed?token=secret',
        '/feed#fragment',
        '/professor-profile',
        '/unknown',
        '/dean-assignment',
      ]) {
        expect(permittedNotificationAction(invalid, identity('first')), isNull);
      }
      expect(permittedNotificationAction('/feed', const AuthState()), isNull);
    },
  );
}
