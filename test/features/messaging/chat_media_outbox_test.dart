import 'package:horus/core/config/supabase_client.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:horus/features/messaging/data/models/chat_attachment.dart';
import 'package:horus/features/messaging/data/repositories/chat_media_repository.dart';
import 'package:horus/features/messaging/presentation/providers/chat_outbox_provider.dart';
import '../feed/support/feed_test_backend.dart';

class _MediaBackend extends FeedTestBackend {
  _MediaBackend() {
    grantMessaging = true;
  }
  int sends = 0;
  @override
  Future<http.Response> respond(http.Request request) async {
    if (request.url.path.endsWith('/rpc/chat_outbox_supported')) {
      return http.Response(
        'true',
        200,
        request: request,
        headers: {'content-type': 'application/json'},
      );
    }
    if (request.url.path.endsWith('/rpc/send_chat_media_message_once')) {
      sends++;
      return http.Response(
        jsonEncode({'unexpected': 'send'}),
        200,
        request: request,
        headers: {'content-type': 'application/json'},
      );
    }
    return super.respond(request);
  }
}

// Only the in-flight transport is controlled here; actual TUS/server contracts
// run separately in messaging_media_upload_contract_test.dart.
class _HeldMedia extends ChatMediaRepository {
  _HeldMedia(super.client);
  final entered = Completer<void>();
  bool aborted = false;
  @override
  Future<bool> supported() async => true;
  @override
  Future<ChatPendingAttachment> upload({
    required String owner,
    required String conversationId,
    required ChatPendingAttachment attachment,
    required Future<void> abort,
    required Future<void> Function(ChatPendingAttachment) onCheckpoint,
    required void Function(double) onProgress,
  }) async {
    await onCheckpoint(
      attachment.uploaded(
        location:
            'http://127.0.0.1:57321/storage/v1/upload/resumable/checkpoint',
      ),
    );
    onProgress(.5);
    entered.complete();
    await abort;
    aborted = true;
    throw http.RequestAbortedException();
  }
}

Future<void> _until(bool Function() predicate) async {
  final end = DateTime.now().add(const Duration(seconds: 5));
  while (!predicate()) {
    if (DateTime.now().isAfter(end)) fail('Outbox transition timed out');
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
}

ChatPendingAttachment _asset() => ChatPendingAttachment(
  id: 'asset',
  filename: 'private.txt',
  mimeType: 'text/plain',
  byteCount: 12,
  sourceDigest: 'a' * 64,
  sourcePath: '/synthetic/private.txt',
);
void main() {
  test(
    'cancelled media upload retains durable checkpoint and never sends or auto-retries',
    () async {
      final backend = _MediaBackend();
      final client = backend.createClient();
      final media = _HeldMedia(client);
      final container = ProviderContainer(
        overrides: [
          supabaseClientProvider.overrideWithValue(client),
          chatMediaRepositoryProvider.overrideWithValue(media),
        ],
      );
      await recoverFeedUser(client, firstFeedUser);
      await waitForFeedIdentity(container, firstFeedUser);
      final subscription = container.listen(chatOutboxProvider, (_, _) {});
      try {
        await container.read(chatOutboxProvider.future);
        final controller = container.read(chatOutboxProvider.notifier);
        await controller.enqueue(
          conversationId: 'conversation',
          content: 'Explicit attachment',
          attachments: [_asset()],
        );
        await media.entered.future;
        final entry = container
            .read(chatOutboxProvider)
            .requireValue
            .entries
            .single;
        expect(
          container.read(chatOutboxProvider).requireValue.phase,
          ChatOutboxPhase.uploading,
        );
        expect(
          container.read(chatOutboxProvider).requireValue.uploadProgress,
          .5,
        );
        controller.cancelUpload(entry);
        await _until(
          () =>
              container
                  .read(chatOutboxProvider)
                  .asData
                  ?.value
                  .sendingOperation ==
              null,
        );
        final retained = container
            .read(chatOutboxProvider)
            .requireValue
            .entries
            .single;
        expect(retained.needsRetry, isTrue);
        expect(retained.attachments.single.uploadUrl, endsWith('/checkpoint'));
        expect(retained.operationId, entry.operationId);
        expect(media.aborted, isTrue);
        expect(backend.sends, 0);
        await Future<void>.delayed(const Duration(milliseconds: 100));
        expect(backend.sends, 0);
      } finally {
        subscription.close();
        container.dispose();
        media.dispose();
        await client.dispose();
      }
    },
  );
  test(
    'account switch cancels an active media upload without showing its pending item to the next user',
    () async {
      final backend = _MediaBackend();
      final client = backend.createClient();
      final media = _HeldMedia(client);
      final container = ProviderContainer(
        overrides: [
          supabaseClientProvider.overrideWithValue(client),
          chatMediaRepositoryProvider.overrideWithValue(media),
        ],
      );
      await recoverFeedUser(client, firstFeedUser);
      await waitForFeedIdentity(container, firstFeedUser);
      final subscription = container.listen(chatOutboxProvider, (_, _) {});
      try {
        await container.read(chatOutboxProvider.future);
        await container
            .read(chatOutboxProvider.notifier)
            .enqueue(
              conversationId: 'conversation',
              content: 'Account-private attachment',
              attachments: [_asset()],
            );
        await media.entered.future;
        await recoverFeedUser(client, secondFeedUser);
        await waitForFeedIdentity(container, secondFeedUser);
        await container.read(chatOutboxProvider.future);
        await _until(() => media.aborted);
        expect(
          container.read(chatOutboxProvider).requireValue.entries,
          isEmpty,
        );
        expect(backend.sends, 0);
      } finally {
        subscription.close();
        container.dispose();
        media.dispose();
        await client.dispose();
      }
    },
  );
}
