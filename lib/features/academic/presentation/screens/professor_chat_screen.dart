import 'package:flutter/material.dart';
import 'package:horus/features/messaging/presentation/widgets/chat_presentation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/features/academic/data/models/professor_profile_models.dart';
import 'package:horus/features/messaging/presentation/providers/conversation_provider.dart';
import 'package:horus/features/messaging/presentation/screens/conversation_thread_screen.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';

/// Legacy route adapter. It resolves the professor's existing team thread and
/// renders the same thread/composer as the primary Messages experience.
class ProfessorChatScreen extends ConsumerWidget {
  const ProfessorChatScreen({super.key, required ProfessorProfile profile})
    : _profile = profile,
      _professorId = null;

  const ProfessorChatScreen.byId({super.key, required String professorId})
    : _profile = null,
      _professorId = professorId;

  final ProfessorProfile? _profile;
  final String? _professorId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = _professorId ?? _profile!.id;
    final teamConversation = ref.watch(professorTeamConversationProvider(id));
    return teamConversation.when(
      skipLoadingOnRefresh: false,
      skipLoadingOnReload: false,
      loading: () => Scaffold(
        appBar: AppBar(
          leading: const ChatBackButton(),
          title: Text(t.messaging.title),
        ),
        body: const HorusLoadingState(),
      ),
      error: (_, _) => Scaffold(
        appBar: AppBar(leading: BackButton(onPressed: context.backToHorus)),
        body: HorusErrorState(
          message: t.shared.error,
          onRetry: () => ref.invalidate(professorTeamConversationProvider(id)),
        ),
      ),
      data: (conversation) {
        if (conversation == null) {
          return Scaffold(
            appBar: AppBar(leading: BackButton(onPressed: context.backToHorus)),
            body: HorusEmptyState(
              icon: Icons.groups_outlined,
              title: t.messaging.no_conversations,
            ),
          );
        }
        return ConversationThreadScreen(
          conversationId: conversation.id,
          initialConversation: conversation,
          legacyProfessorContext: true,
        );
      },
    );
  }
}
