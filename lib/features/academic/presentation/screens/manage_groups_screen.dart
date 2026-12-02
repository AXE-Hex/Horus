import 'package:horus/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/router/back_navigation.dart';
import 'package:horus/features/academic/data/models/professor_profile_models.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/horus_empty_state.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ManageGroupsScreen extends ConsumerStatefulWidget {
  final ProfessorProfile profile;
  const ManageGroupsScreen({super.key, required this.profile});

  @override
  ConsumerState<ManageGroupsScreen> createState() => _ManageGroupsScreenState();
}

class _ManageGroupsScreenState extends ConsumerState<ManageGroupsScreen> {
  final Set<String> _selectedGroupIds = {};

  void _toggleGroupSelection(String groupId) {
    HapticFeedback.selectionClick();
    setState(() {
      if (!_selectedGroupIds.add(groupId)) _selectedGroupIds.remove(groupId);
    });
  }

  void _selectAllGroups() {
    HapticFeedback.mediumImpact();
    setState(() {
      if (_selectedGroupIds.length == widget.profile.groups.length) {
        _selectedGroupIds.clear();
      } else {
        _selectedGroupIds.addAll(
          widget.profile.groups.map((group) => group.id),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final groups = widget.profile.groups;
    final allSelected =
        groups.isNotEmpty && _selectedGroupIds.length == groups.length;
    final theme = Theme.of(context);
    return HorusPageScaffold(
      appBar: AppBar(
        title: Text(t.professor.stats.groups),
        leading: BackButton(onPressed: () => context.backToHorus()),
      ),
      body: groups.isEmpty
          ? HorusEmptyState(
              icon: LucideIcons.network,
              title: t.professor.no_groups,
            )
          : CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.gridSpacing,
                      children: [
                        Text(
                          t.glass_ui.selected_count(
                            count: _selectedGroupIds.length,
                          ),
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: _selectAllGroups,
                          icon: Icon(
                            allSelected
                                ? LucideIcons.checkSquare
                                : LucideIcons.square,
                          ),
                          label: Text(
                            allSelected
                                ? t.professor.deselect_all
                                : t.professor.select_all,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final group = groups[index];
                    final selected = _selectedGroupIds.contains(group.id);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: AppCard(
                        padding: EdgeInsets.zero,
                        child: ListTile(
                          onTap: () => _toggleGroupSelection(group.id),
                          leading: CircleAvatar(
                            backgroundColor: theme.colorScheme.primary
                                .withValues(alpha: .15),
                            child: Icon(
                              LucideIcons.users,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          title: Text(
                            group.name,
                            style: theme.textTheme.titleSmall,
                          ),
                          subtitle: Text(group.description),
                          trailing: Checkbox(
                            value: selected,
                            onChanged: (_) => _toggleGroupSelection(group.id),
                          ),
                        ),
                      ),
                    );
                  }, childCount: groups.length),
                ),
                if (_selectedGroupIds.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Semantics(
                        enabled: false,
                        child: Tooltip(
                          message: t.shared.coming_soon,
                          child: Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: AppSpacing.itemSpacing,
                            children: [
                              Icon(
                                LucideIcons.megaphone,
                                color: theme.colorScheme.primary,
                              ),
                              Text(
                                t.extracted.announcements,
                                style: theme.textTheme.titleSmall,
                              ),
                              Text(
                                t.shared.coming_soon,
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
