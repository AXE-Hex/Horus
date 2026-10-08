// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(NotificationController)
final notificationControllerProvider = NotificationControllerProvider._();

final class NotificationControllerProvider
    extends $AsyncNotifierProvider<NotificationController, NotificationPage> {
  NotificationControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: notificationRetry,
        name: r'notificationControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationControllerHash();

  @$internal
  @override
  NotificationController create() => NotificationController();
}

String _$notificationControllerHash() =>
    r'd09ce7edf976cb71529ce762fea6c5477194637c';

abstract class _$NotificationController
    extends $AsyncNotifier<NotificationPage> {
  FutureOr<NotificationPage> build();
  @$mustCallSuper
  @override
  void runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<NotificationPage>, NotificationPage>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<NotificationPage>, NotificationPage>,
              AsyncValue<NotificationPage>,
              Object?,
              Object?
            >;
    element.handleCreate(ref, build);
  }
}
