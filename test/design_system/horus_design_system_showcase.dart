import 'package:flutter/material.dart';
import 'package:horus/core/theme/app_theme.dart';
import 'package:horus/shared/layout/horus_app_shell.dart';
import 'package:horus/shared/layout/horus_destination.dart';
import 'package:horus/shared/widgets/app_button.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/app_text_field.dart';
import 'package:horus/shared/widgets/horus_dialog.dart';
import 'package:horus/shared/widgets/horus_bottom_sheet.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:horus/shared/widgets/horus_error_state.dart';
import 'package:horus/shared/widgets/horus_loading_state.dart';
import 'package:horus/shared/widgets/horus_offline_state.dart';
import 'package:horus/shared/widgets/horus_app_bar.dart';
import 'package:horus/shared/widgets/horus_icon_button.dart';
import 'package:horus/shared/widgets/horus_status_chip.dart';

/// Test-only visual lab. Deliberately lives under test/ and is not a route.
class HorusDesignSystemShowcase extends StatelessWidget {
  const HorusDesignSystemShowcase({
    super.key,
    required this.dark,
    this.rtl = false,
  });

  final bool dark;
  final bool rtl;

  static const destinations = [
    HorusDestination(
      route: '/feed',
      label: 'Feed',
      icon: Icons.dynamic_feed_outlined,
    ),
    HorusDestination(
      route: '/messages',
      label: 'Messages',
      icon: Icons.chat_bubble_outline,
    ),
    HorusDestination(
      route: '/courses',
      label: 'Courses',
      icon: Icons.menu_book_outlined,
    ),
    HorusDestination(
      route: '/university',
      label: 'University',
      icon: Icons.account_balance_outlined,
    ),
    HorusDestination(
      route: '/profile',
      label: 'Profile',
      icon: Icons.person_outline,
    ),
  ];

  @override
  Widget build(BuildContext context) => MaterialApp(
    theme: AppTheme.lightThemeFor(const Locale('en')),
    darkTheme: AppTheme.darkThemeFor(const Locale('en')),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    home: Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: HorusAppShell(
        navigationLabel: 'Horus',
        appBar: const HorusAppBar(title: Text('Horus DS Lab')),
        destinations: destinations,
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        workspace: const _ShowcaseContent(),
        detailPane: const Center(child: Text('Context panel')),
      ),
    ),
  );
}

class _ShowcaseContent extends StatelessWidget {
  const _ShowcaseContent();

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      Text(
        'Design system lab',
        style: Theme.of(context).textTheme.headlineMedium,
      ),
      const SizedBox(height: 16),
      const Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          HorusStatusChip(label: 'Available', kind: HorusStatusKind.available),
          HorusStatusChip(label: 'Selected', kind: HorusStatusKind.selected),
          HorusStatusChip(label: 'Full', kind: HorusStatusKind.full),
          HorusStatusChip(label: 'Locked', kind: HorusStatusKind.locked),
          HorusStatusChip(label: 'Conflict', kind: HorusStatusKind.conflict),
        ],
      ),
      const SizedBox(height: 16),
      AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Card and typography',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            const AppTextField(label: 'Search', hintText: 'Search courses'),
            const SizedBox(height: 12),
            const HorusIconButton(
              icon: Icons.bookmark_outline,
              label: 'Bookmark',
              onPressed: _labAction,
            ),
            const SizedBox(height: 12),
            AppButton(text: 'Primary action', onPressed: _labAction),
            const SizedBox(height: 8),
            AppButton(
              text: 'Secondary action',
              onPressed: _labAction,
              variant: AppButtonVariant.secondary,
            ),
            const SizedBox(height: 8),
            AppButton(
              text: 'Destructive action',
              onPressed: _labAction,
              variant: AppButtonVariant.destructive,
            ),
            const SizedBox(height: 8),
            const AppButton(
              text: 'Disabled action',
              onPressed: null,
              variant: AppButtonVariant.tertiary,
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      Wrap(
        spacing: 8,
        children: [
          TextButton(
            onPressed: () => showHorusDialog<void>(
              context: context,
              builder: (dialogContext) => HorusDialog(
                title: const Text('Dialog'),
                content: const Text('Short confirmation workflow.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('Close'),
                  ),
                ],
              ),
            ),
            child: const Text('Open dialog'),
          ),
          TextButton(
            onPressed: () => showHorusBottomSheet<void>(
              context: context,
              builder: (_) => const HorusBottomSheet(
                title: Text('Bottom sheet'),
                child: Text('Major contextual workflow content.'),
              ),
            ),
            child: const Text('Open sheet'),
          ),
        ],
      ),
      const SizedBox(height: 16),
      const HorusLoadingState(label: 'Loading example', inline: true),
      const SizedBox(height: 16),
      const SizedBox(
        height: 280,
        child: HorusEmptyState(
          icon: Icons.inbox_outlined,
          title: 'No items yet',
          subtitle: 'An example empty state with caller-owned copy.',
        ),
      ),
      const SizedBox(height: 16),
      const SizedBox(
        height: 190,
        child: HorusOfflineState(message: 'Example offline state.'),
      ),
      const SizedBox(height: 16),
      SizedBox(
        height: 220,
        child: HorusErrorState(
          message: 'Example recoverable error.',
          onRetry: _labAction,
        ),
      ),
      const SizedBox(height: 16),
      const Card(
        child: ListTile(
          title: Text('Material 3 surface'),
          leading: Icon(Icons.layers_outlined),
        ),
      ),
    ],
  );
}

void _labAction() {}
