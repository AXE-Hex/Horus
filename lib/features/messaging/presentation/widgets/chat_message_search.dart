import 'package:horus/core/theme/app_colors.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/features/messaging/data/repositories/conversation_repository.dart';
import 'package:horus/features/shared/data/models/shared_records.dart';

class ChatMessageSearch extends ConsumerStatefulWidget {
  const ChatMessageSearch({super.key, required this.conversationId});
  final String conversationId;

  @override
  ConsumerState<ChatMessageSearch> createState() => _ChatMessageSearchState();
}

class _ChatMessageSearchState extends ConsumerState<ChatMessageSearch> {
  final _query = TextEditingController();
  final _results = <MessageRecord>[];
  Timer? _debounce;
  int _generation = 0;
  bool _loading = false;
  bool _failed = false;
  bool _hasMore = false;
  AuthState? _identity;

  @override
  void dispose() {
    _generation++;
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  Future<void> _search({bool more = false}) async {
    final actor = ref.read(authControllerProvider);
    final query = _query.text.trim();
    final generation = ++_generation;
    if (query.isEmpty) {
      setState(() {
        _results.clear();
        _hasMore = false;
        _loading = false;
      });
      return;
    }
    if (!actor.isReady ||
        !actor.hasPermission(RolePermission.accessMessaging)) {
      return;
    }
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final page = await ref
          .read(conversationRepositoryProvider)
          .searchMessages(
            widget.conversationId,
            query,
            offset: more ? _results.length : 0,
          );
      if (!mounted ||
          generation != _generation ||
          !identical(ref.read(authControllerProvider), actor)) {
        return;
      }
      setState(() {
        if (!more) _results.clear();
        final known = _results.map((m) => '${m.id}:${m.createdAt}').toSet();
        _results.addAll(page.where((m) => known.add('${m.id}:${m.createdAt}')));
        _hasMore = page.length == 30;
      });
    } catch (_) {
      if (mounted &&
          generation == _generation &&
          identical(ref.read(authControllerProvider), actor)) {
        setState(() => _failed = true);
      }
    } finally {
      if (mounted &&
          generation == _generation &&
          identical(ref.read(authControllerProvider), actor)) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final actor = ref.watch(authControllerProvider);
    if (!identical(_identity, actor)) {
      _identity = actor;
      _generation++;
      _debounce?.cancel();
      _results.clear();
      _query.clear();
      _loading = false;
      _hasMore = false;
      _failed = false;
    }
    return AlertDialog(
      title: Text(t.messaging.search_messages),
      content: SizedBox(
        width: 520,
        height: MediaQuery.sizeOf(context).height * .6,
        child: Column(
          children: [
            TextField(
              controller: _query,
              autofocus: true,
              maxLength: 120,
              decoration: InputDecoration(
                labelText: t.messaging.search_hint,
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: (_) {
                _generation++;
                _debounce?.cancel();
                setState(() {
                  _results.clear();
                  _hasMore = false;
                  _failed = false;
                  _loading = _query.text.trim().isNotEmpty;
                });
                _debounce = Timer(const Duration(milliseconds: 300), _search);
              },
              onSubmitted: (_) {
                _debounce?.cancel();
                _search();
              },
            ),
            if (_loading) const LinearProgressIndicator(),
            if (_failed)
              TextButton.icon(
                onPressed: () => _search(),
                icon: const Icon(Icons.refresh),
                label: Text(t.shared.retry),
              ),
            Expanded(
              child: _results.isEmpty
                  ? Center(
                      child: Text(
                        _query.text.trim().isEmpty
                            ? t.messaging.search_hint
                            : _failed
                            ? t.shared.error
                            : _loading
                            ? t.shared.loading
                            : t.messaging.search_empty,
                      ),
                    )
                  : ListView.builder(
                      itemCount: _results.length + (_hasMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == _results.length) {
                          return TextButton(
                            onPressed: _loading
                                ? null
                                : () => _search(more: true),
                            child: Text(t.messaging.search_next),
                          );
                        }
                        final result = _results[index];
                        return ListTile(
                          title: ChatSearchHighlight(
                            content: result.content,
                            query: _query.text.trim(),
                          ),
                          subtitle: Text(
                            MaterialLocalizations.of(
                              context,
                            ).formatShortDate(result.createdAt.toLocal()),
                          ),
                          onTap: () => Navigator.pop(context, result),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(t.shared.close),
        ),
      ],
    );
  }
}

/// Plain-text spans preserve semantics and never interpret message content as HTML.
class ChatSearchHighlight extends StatelessWidget {
  const ChatSearchHighlight({
    super.key,
    required this.content,
    required this.query,
  });
  final String content;
  final String query;
  @override
  Widget build(BuildContext context) {
    final spans = <TextSpan>[];
    var offset = 0;
    if (query.isNotEmpty) {
      for (final match in RegExp(
        RegExp.escape(query),
        caseSensitive: false,
      ).allMatches(content)) {
        spans.add(TextSpan(text: content.substring(offset, match.start)));
        spans.add(
          TextSpan(
            text: content.substring(match.start, match.end),
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              decoration: TextDecoration.underline,
              decorationColor: AppColors.gold500,
            ),
          ),
        );
        offset = match.end;
      }
    }
    spans.add(TextSpan(text: content.substring(offset)));
    return Text.rich(
      TextSpan(children: spans),
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
    );
  }
}
