import 'package:horus/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/shared/widgets/horus_coming_soon.dart';

/// No event-sharing persistence contract exists. Never imply publication.
class ChatEventPreview extends StatefulWidget {
  const ChatEventPreview({super.key});
  @override
  State<ChatEventPreview> createState() => _ChatEventPreviewState();
}

class _ChatEventPreviewState extends State<ChatEventPreview> {
  final _title = TextEditingController();
  DateTime _day = DateTime.now();
  TimeOfDay _time = TimeOfDay.now();
  bool _invalid = false;
  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(t.messaging.media.event)),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Text(t.messaging.workspace.preview),
            TextField(
              controller: _title,
              decoration: InputDecoration(
                labelText: t.messaging.workspace.name,
                errorText: _invalid ? t.shared.error : null,
              ),
              onChanged: (_) => setState(() => _invalid = false),
            ),
            ListTile(
              leading: const Icon(Icons.calendar_today_outlined),
              title: Text(
                MaterialLocalizations.of(context).formatFullDate(_day),
              ),
              onTap: () async {
                final day = await showDatePicker(
                  context: context,
                  initialDate: _day,
                  firstDate: DateTime.now().subtract(const Duration(days: 1)),
                  lastDate: DateTime.now().add(const Duration(days: 3650)),
                );
                if (mounted && day != null) setState(() => _day = day);
              },
            ),
            ListTile(
              leading: const Icon(Icons.schedule),
              title: Text(_time.format(context)),
              onTap: () async {
                final time = await showTimePicker(
                  context: context,
                  initialTime: _time,
                );
                if (mounted && time != null) setState(() => _time = time);
              },
            ),
            Text(t.messaging.media.attachment_unavailable),
            FilledButton(
              onPressed: () async {
                if (_title.text.trim().isEmpty) {
                  setState(() => _invalid = true);
                  return;
                }
                await showHorusComingSoon(
                  context,
                  feature: t.messaging.media.event,
                );
              },
              child: Text(t.shared.confirm),
            ),
          ],
        ),
      ),
    ),
  );
}
