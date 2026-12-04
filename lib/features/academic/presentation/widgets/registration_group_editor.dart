import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/auth/authenticated_ui_scope_provider.dart';
import 'package:horus/core/error/app_exception.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:horus/core/utils/responsive_helper.dart';
import 'package:horus/features/enrollment/domain/registration_group_draft.dart';

class RegistrationGroupEditor extends ConsumerStatefulWidget {
  const RegistrationGroupEditor({
    super.key,
    required this.identity,
    required this.onCreate,
    this.existing,
  });

  final AuthenticatedUiScope identity;
  final RegistrationGroupDraft? existing;
  final Future<String> Function(RegistrationGroupDraft draft) onCreate;

  @override
  ConsumerState<RegistrationGroupEditor> createState() =>
      _RegistrationGroupEditorState();
}

class _SectionInput {
  _SectionInput(this.id);

  final int id;
  final name = TextEditingController();
  final seats = TextEditingController();

  void dispose() {
    name.dispose();
    seats.dispose();
  }
}

class _RegistrationGroupEditorState
    extends ConsumerState<RegistrationGroupEditor> {
  final _name = TextEditingController();
  final _capacity = TextEditingController(text: '90');
  final _sections = [_SectionInput(0)];
  int _sequence = 0;
  bool _busy = false;
  bool _submitting = false;
  bool _showIssue = false;
  String? _failure;

  bool get _current =>
      mounted &&
      ref.read(authControllerProvider).isReady &&
      ref.read(authenticatedUiScopeProvider) == widget.identity;

  RegistrationGroupDraft get _draft => RegistrationGroupDraft(
    name: _name.text,
    capacity: _readSeats(_capacity.text),
    sections: _sections.map(
      (item) => RegistrationSectionDraft(
        name: item.name.text,
        capacity: _readSeats(item.seats.text),
      ),
    ),
  );

  bool get _editing => widget.existing != null;
  String get _title => _editing
      ? t.registration_group_editor.edit_allocations
      : t.ui.schedule_builder.create_main_group;

  @override
  void initState() {
    super.initState();
    final draft = widget.existing;
    if (draft == null) return;
    _name.text = draft.name;
    _capacity.text = draft.capacity.toString();
    _sections.removeLast().dispose();
    for (final section in draft.sections) {
      final input = _SectionInput(++_sequence);
      input.name.text = section.name;
      input.seats.text = section.capacity.toString();
      _sections.add(input);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _capacity.dispose();
    for (final input in _sections) {
      input.dispose();
    }
    super.dispose();
  }

  String _issue(RegistrationGroupIssue issue) =>
      t['registration_group_editor.issue_${issue.name}'] as String;

  int? _readSeats(String value) => int.tryParse(
    String.fromCharCodes(
      value.runes.map((digit) {
        if (digit >= 0x0660 && digit <= 0x0669) return digit - 0x0660 + 0x30;
        if (digit >= 0x06F0 && digit <= 0x06F9) return digit - 0x06F0 + 0x30;
        return digit;
      }),
    ),
  );

  void _edit() => setState(() => _failure = null);

  void _split() {
    final split = RegistrationGroupDraft.evenAllocation(
      _readSeats(_capacity.text),
      _sections.length,
    );
    if (split == null) return;
    setState(() {
      for (var i = 0; i < _sections.length; i++) {
        _sections[i].seats.text = split[i].toString();
      }
      _failure = null;
    });
  }

  void _remove(_SectionInput input) {
    setState(() {
      _sections.remove(input);
      _failure = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => input.dispose());
  }

  Future<void> _create() async {
    if (_busy || !_current) return;
    final draft = _draft;
    if (draft.issue != null) {
      setState(() => _showIssue = true);
      return;
    }
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        useRootNavigator: false,
        builder: (context) => AlertDialog(
          title: Text(_title),
          content: Text(
            _editing
                ? t.registration_group_editor.confirm_allocations
                : t.registration_group_editor.confirm,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(t.common.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(t.common.confirm),
            ),
          ],
        ),
      );
      if (!_current || confirmed != true) return;
      setState(() => _submitting = true);
      final group = await widget.onCreate(draft);
      if (mounted && _current) Navigator.pop(context, group);
    } catch (error) {
      if (!_current) return;
      setState(() {
        _failure = error is AppException
            ? error.message
            : _editing
            ? t.registration_group_editor.allocations_unavailable
            : t.ui.schedule_builder.the_main_group_could_not_be_created;
      });
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _submitting = false;
        });
      }
    }
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool numeric = false,
    bool readOnly = false,
  }) => TextField(
    controller: controller,
    enabled: !_busy,
    readOnly: readOnly,
    decoration: InputDecoration(labelText: label),
    keyboardType: numeric ? TextInputType.number : TextInputType.text,
    inputFormatters: numeric
        ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩۰-۹]'))]
        : null,
    onChanged: (_) => _edit(),
  );

  Widget _section(_SectionInput item, int index) {
    final theme = Theme.of(context);
    final number = MaterialLocalizations.of(context).formatDecimal(index + 1);
    return Card(
      key: ValueKey(item.id),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.fieldSpacing,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    t.registration_group_editor.section(number: number),
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                if (!_editing)
                  IconButton(
                    tooltip: t.registration_group_editor.remove_section(
                      number: number,
                    ),
                    onPressed: _busy || _sections.length == 1
                        ? null
                        : () => _remove(item),
                    icon: const Icon(Icons.delete_outline),
                  ),
              ],
            ),
            _field(
              item.name,
              t.registration_group_editor.section_name,
              readOnly: _editing,
            ),
            _field(
              item.seats,
              t.registration_group_editor.section_capacity,
              numeric: true,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final identity = ref.watch(authenticatedUiScopeProvider);
    final actor = ref.watch(authControllerProvider);
    if (identity != widget.identity || !actor.isReady) {
      return AlertDialog(
        content: Text(t.resource_errors.forbidden),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t.common.close),
          ),
        ],
      );
    }
    final draft = _draft;
    final theme = Theme.of(context);
    final number = MaterialLocalizations.of(context).formatDecimal;
    final invalid = draft.issue;
    final message =
        _failure ?? (_showIssue && invalid != null ? _issue(invalid) : null);
    Widget body({required bool compact}) => PopScope<String>(
      canPop: !_busy,
      child: Column(
        mainAxisSize: compact ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.panelPadding),
            child: Semantics(
              header: true,
              child: Text(_title, style: theme.textTheme.titleLarge),
            ),
          ),
          Flexible(
            fit: compact ? FlexFit.tight : FlexFit.loose,
            child: ListView(
              shrinkWrap: !compact,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.panelPadding,
                AppSpacing.fieldSpacing,
                AppSpacing.panelPadding,
                0,
              ),
              children: [
                _field(
                  _name,
                  t.ui.schedule_builder.group_name,
                  readOnly: _editing,
                ),
                const SizedBox(height: AppSpacing.fieldSpacing),
                _field(
                  _capacity,
                  t.ui.schedule_builder.group_capacity,
                  numeric: true,
                ),
                const SizedBox(height: AppSpacing.sectionSpacing),
                Text(
                  t.registration_group_editor.sections,
                  style: theme.textTheme.titleMedium,
                ),
                Text(
                  _editing
                      ? t.registration_group_editor.edit_seats_help
                      : t.registration_group_editor.section_help,
                ),
                const SizedBox(height: AppSpacing.fieldSpacing),
                for (var i = 0; i < _sections.length; i++) ...[
                  _section(_sections[i], i),
                  const SizedBox(height: AppSpacing.itemSpacing),
                ],
                Wrap(
                  spacing: AppSpacing.itemSpacing,
                  runSpacing: AppSpacing.itemSpacing,
                  children: [
                    if (!_editing)
                      OutlinedButton.icon(
                        onPressed:
                            _busy ||
                                _sections.length >=
                                    RegistrationGroupDraft.maxSections
                            ? null
                            : () => setState(
                                () => _sections.add(_SectionInput(++_sequence)),
                              ),
                        icon: const Icon(Icons.add),
                        label: Text(t.registration_group_editor.add_section),
                      ),
                    TextButton(
                      onPressed:
                          _busy ||
                              RegistrationGroupDraft.evenAllocation(
                                    draft.capacity,
                                    _sections.length,
                                  ) ==
                                  null
                          ? null
                          : _split,
                      child: Text(t.registration_group_editor.split_evenly),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.fieldSpacing),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    t.registration_group_editor.allocation(
                      allocated: number(draft.allocatedSeats),
                      total: number(draft.capacity ?? 0),
                    ),
                  ),
                ),
                if (message != null) ...[
                  const SizedBox(height: AppSpacing.fieldSpacing),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      message,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (_submitting) const LinearProgressIndicator(),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.panelPadding),
            child: OverflowBar(
              spacing: AppSpacing.itemSpacing,
              overflowSpacing: AppSpacing.itemSpacing,
              children: [
                TextButton(
                  onPressed: _busy ? null : () => Navigator.pop(context),
                  child: Text(t.common.cancel),
                ),
                FilledButton(
                  onPressed: _busy ? null : _create,
                  child: Text(_editing ? t.common.save : _title),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < ResponsiveHelper.compactBreakpoint) {
          return Dialog.fullscreen(child: SafeArea(child: body(compact: true)));
        }
        return Dialog(
          child: SizedBox(
            width: 620,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 720),
              child: body(compact: false),
            ),
          ),
        );
      },
    );
  }
}
