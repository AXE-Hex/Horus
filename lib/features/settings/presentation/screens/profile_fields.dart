part of 'profile_screen.dart';

extension _ProfileFields on _ProfileScreenState {
  Widget _buildProfileField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    bool readOnly = false,
    int maxLines = 1,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    String? Function(String?)? validator,
  }) => HorusTextField(
    label: label,
    controller: controller,
    prefixIcon: Icon(icon),
    readOnly: readOnly,
    maxLines: maxLines,
    keyboardType: keyboardType,
    textInputAction: textInputAction,
    validator: validator,
  );
}
