import 'package:horus/features/messaging/presentation/widgets/chat_presence_controls.dart';
import 'package:horus/core/theme/horus_theme_extensions.dart';
import 'package:flutter/material.dart';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:horus/core/auth/auth_provider.dart';
import 'package:horus/core/error/app_error_mapper.dart';
import 'package:horus/features/profiles/profiles.dart';
import 'package:horus/core/i18n/strings.g.dart';
import 'package:horus/core/theme/app_colors.dart';
import 'package:horus/core/theme/app_spacing.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:horus/shared/layout/horus_page_scaffold.dart';
import 'package:horus/shared/widgets/app_card.dart';
import 'package:horus/shared/widgets/app_text_field.dart';
import 'package:horus/shared/widgets/horus_app_bar.dart';
import 'package:horus/shared/widgets/app_button.dart';
import 'package:horus/shared/widgets/app_section_header.dart';
import 'package:horus/shared/widgets/horus_icon_button.dart';
import 'package:horus/shared/widgets/horus_bottom_sheet.dart';

part 'profile_editing_sections.dart';
part 'profile_display_sections.dart';
part 'profile_fields.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _bioController = TextEditingController();
  final _nationalIdController = TextEditingController();
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isSaving = false;
  bool _isUploadingAvatar = false;
  String? _loadedUserId;

  XFile? _selectedImage;
  Uint8List? _selectedImageBytes;

  void _updateState(VoidCallback callback) => setState(callback);

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _bioController.dispose();
    _nationalIdController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _syncProfile(AuthState auth) {
    final userId = auth.hasPermission(RolePermission.editOwnProfile)
        ? auth.user!.id
        : null;
    if (_loadedUserId == userId) return;
    _loadedUserId = userId;
    _selectedImage = null;
    _selectedImageBytes = null;
    _isSaving = false;
    _isUploadingAvatar = false;
    final profile = auth.profile;
    _nameController.text = userId == null ? '' : profile?.fullName ?? '';
    _phoneController.text = userId == null ? '' : profile?.phone ?? '';
    _bioController.text = userId == null ? '' : profile?.bio ?? '';
    _nationalIdController.text = userId == null
        ? ''
        : profile?.nationalId ?? '';
    _emailController.text = userId == null ? '' : auth.user?.email ?? '';
  }

  bool _ownsCurrentProfile(String userId) {
    final auth = ref.read(authControllerProvider);
    return mounted &&
        auth.hasPermission(RolePermission.editOwnProfile) &&
        auth.user?.id == userId &&
        _loadedUserId == userId;
  }

  @override
  Widget build(BuildContext context) => _buildProfileScreen(context);
}
