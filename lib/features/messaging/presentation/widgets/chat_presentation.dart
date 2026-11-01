import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:horus/core/theme/app_text_styles.dart';

/// A visible exit even when a conversation was opened from a deep link.
class ChatBackButton extends StatelessWidget {
  const ChatBackButton({super.key, this.fallback = '/conversations'});
  final String fallback;

  @override
  Widget build(BuildContext context) => BackButton(
    onPressed: () {
      final router = GoRouter.maybeOf(context);
      if (router != null) {
        if (router.canPop()) {
          router.pop();
        } else {
          router.go(fallback);
        }
      } else {
        Navigator.of(context).maybePop();
      }
    },
  );
}

/// Shared by the inbox and thread; broken photos retain a useful identity.
class ChatAvatar extends StatelessWidget {
  const ChatAvatar({
    super.key,
    required this.name,
    this.url,
    this.isGroup = false,
    this.size = 44,
  });
  final String name;
  final String? url;
  final bool isGroup;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final fallback = Center(
      child: isGroup
          ? Icon(Icons.groups_rounded, color: colors.onPrimaryContainer)
          : Text(
              name.trim().isEmpty
                  ? ''
                  : name.trim().characters.first.toUpperCase(),
              style: chatTextStyle(Theme.of(context).textTheme.titleMedium)
                  ?.copyWith(
                    color: colors.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
            ),
    );
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: colors.primaryContainer,
          borderRadius: BorderRadius.circular(size / 2),
        ),
        child: url == null || url!.isEmpty || isGroup
            ? fallback
            : Image.network(
                url!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => fallback,
              ),
      ),
    );
  }
}

// Messages and participant names may contain Arabic even in an English UI.
TextStyle? chatTextStyle(TextStyle? base) =>
    base?.copyWith(fontFamilyFallback: [AppTextStyles.bodyMedium.fontFamily!]);
