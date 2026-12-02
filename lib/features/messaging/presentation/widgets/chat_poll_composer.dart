import 'package:horus/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/shared/widgets/horus_coming_soon.dart';

class ChatPollComposer extends StatefulWidget {
  const ChatPollComposer({super.key});
  @override
  State<ChatPollComposer> createState() => _ChatPollComposerState();
}

class _ChatPollComposerState extends State<ChatPollComposer> {
  final _question = TextEditingController();
  final List<TextEditingController> _options = [
    TextEditingController(),
    TextEditingController(),
  ];
  bool _invalid = false;
  int? _selected;
  String _state = 'open';
  @override
  void dispose() {
    _question.dispose();
    for (final option in _options) {
      option.dispose();
    }
    super.dispose();
  }

  bool get _valid =>
      _question.text.trim().isNotEmpty &&
      _options.every((o) => o.text.trim().isNotEmpty) &&
      _options.map((o) => o.text.trim().toLowerCase()).toSet().length ==
          _options.length;
  @override
  Widget build(BuildContext context) {
    final labels = t.messaging.workspace;
    return Scaffold(
      appBar: AppBar(title: Text(labels.create_poll)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            children: [
              Text(
                labels.preview,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              TextField(
                controller: _question,
                maxLength: 300,
                maxLines: 3,
                minLines: 1,
                decoration: InputDecoration(labelText: labels.question),
                onChanged: (_) => setState(() {}),
              ),
              for (var i = 0; i < _options.length; i++)
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _options[i],
                        maxLength: 100,
                        decoration: InputDecoration(
                          labelText: '${labels.option} ${i + 1}',
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    IconButton(
                      tooltip: t.messaging.media.discard,
                      onPressed: _options.length <= 2
                          ? null
                          : () => setState(() {
                              _options.removeAt(i).dispose();
                              _selected = null;
                            }),
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                  ],
                ),
              TextButton.icon(
                onPressed: _options.length >= 10
                    ? null
                    : () =>
                          setState(() => _options.add(TextEditingController())),
                icon: const Icon(Icons.add),
                label: Text(labels.add_option),
              ),
              if (_invalid && !_valid)
                Text(
                  labels.poll_validation,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              const Divider(),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _state,
                decoration: InputDecoration(labelText: labels.preview),
                items: [
                  for (final option in [
                    ('open', labels.poll_open),
                    ('closed', labels.poll_closed),
                    ('expired', labels.poll_expired),
                    ('error', t.shared.error),
                  ])
                    DropdownMenuItem(value: option.$1, child: Text(option.$2)),
                ],
                onChanged: (state) => setState(() => _state = state!),
              ),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _question.text.trim().isEmpty
                            ? labels.question
                            : _question.text.trim(),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(labels.preview),
                      if (_state == 'error')
                        TextButton(
                          onPressed: () => setState(() => _state = 'open'),
                          child: Text(t.shared.retry),
                        )
                      else ...[
                        for (var i = 0; i < _options.length; i++)
                          CheckboxListTile(
                            controlAffinity: ListTileControlAffinity.leading,
                            title: Text(
                              _options[i].text.trim().isEmpty
                                  ? '${labels.option} ${i + 1}'
                                  : _options[i].text.trim(),
                            ),
                            value: _selected == i,
                            onChanged: _state != 'open'
                                ? null
                                : (_) => setState(() => _selected = i),
                          ),
                        if (_state == 'open')
                          TextButton(
                            onPressed: _selected == null
                                ? null
                                : () => showHorusComingSoon(
                                    context,
                                    feature: labels.vote,
                                  ),
                            child: Text(labels.vote),
                          )
                        else
                          Text(
                            _state == 'closed'
                                ? labels.poll_closed
                                : labels.poll_expired,
                          ),
                      ],
                    ],
                  ),
                ),
              ),
              FilledButton(
                onPressed: () {
                  setState(() => _invalid = !_valid);
                  if (_valid) {
                    showHorusComingSoon(context, feature: labels.publish);
                  }
                },
                child: Text(labels.publish),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
