part of 'settings_screen.dart';

extension _SettingsScreenDialogs on _SettingsScreenState {
  void _showFeedbackDialog(BuildContext context) {
    showHorusBottomSheet<void>(
      context: context,
      builder: (context) => HorusBottomSheet(
        title: Text(t.extracted.send_feedback),
        child: Text(t.shared.coming_soon),
      ),
    );
  }
}
