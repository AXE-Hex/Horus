part of 'profile_screen.dart';

extension _ProfileEditingSections on _ProfileScreenState {
  Future<void> _pickImage(BuildContext context) async {
    HapticFeedback.mediumImpact();

    showHorusBottomSheet<void>(
      context: context,
      builder: (ctx) => HorusBottomSheet(
        title: Text(t.extracted.change_profile_photo),
        child: Column(
          children: [
            _imagePickerOption(
              ctx,
              icon: LucideIcons.camera,
              label: t.extracted.take_photo,
              color: Theme.of(context).colorScheme.primary,
              onTap: () async {
                Navigator.pop(ctx);
                await _pickFromSource(ImageSource.camera);
              },
            ),
            SizedBox(height: 12),
            _imagePickerOption(
              ctx,
              icon: LucideIcons.image,
              label: t.extracted.choose_from_gallery,
              color: Theme.of(context).colorScheme.primary,
              onTap: () async {
                Navigator.pop(ctx);
                await _pickFromSource(ImageSource.gallery);
              },
            ),
            if (_selectedImage != null ||
                ref.read(authControllerProvider).profile?.avatarUrl !=
                    null) ...[
              const SizedBox(height: 12),
              _imagePickerOption(
                ctx,
                icon: LucideIcons.trash2,
                label: t.extracted.remove_photo,
                color: Colors.redAccent,
                onTap: () {
                  Navigator.pop(ctx);
                  _updateState(() => _selectedImage = null);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _imagePickerOption(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      minVerticalPadding: AppSpacing.sm,
      leading: Icon(icon, color: color),
      title: Text(label),
      onTap: onTap,
    );
  }

  Future<void> _pickFromSource(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 800,
        maxHeight: 800,
      );
      if (picked != null && mounted) {
        _updateState(() => _selectedImage = File(picked.path));
        await _uploadAvatar();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(AppErrorMapper.safeMessage(e))));
      }
    }
  }

  Future<void> _uploadAvatar() async {
    if (_selectedImage == null) return;
    final auth = ref.read(authControllerProvider);
    if (auth.user == null) return;

    _updateState(() => _isUploadingAvatar = true);
    try {
      final supabase = ref.read(supabaseClientProvider);
      final bytes = await _selectedImage!.readAsBytes();
      final ext = _selectedImage!.path.split('.').last;
      final filePath =
          '${auth.user!.id}/${DateTime.now().millisecondsSinceEpoch}.$ext';

      await supabase.storage.from('avatars').uploadBinary(filePath, bytes);

      final publicUrl = supabase.storage.from('avatars').getPublicUrl(filePath);

      await supabase.rpc(
        'update_my_profile',
        params: {
          'p_full_name': auth.profile?.fullName ?? '',
          'p_phone': auth.profile?.phone ?? '',
          'p_bio': auth.profile?.bio ?? '',
          'p_avatar_url': publicUrl,
        },
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(t.extracted.profile_photo_updated),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppErrorMapper.safeMessage(e)),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) _updateState(() => _isUploadingAvatar = false);
    }
  }

  Future<void> _saveProfile() async {
    if (!(_formKey.currentState?.validate() ?? true)) return;
    _updateState(() => _isSaving = true);
    HapticFeedback.mediumImpact();

    try {
      final auth = ref.read(authControllerProvider);
      if (auth.user == null) return;

      final supabase = ref.read(supabaseClientProvider);
      await supabase.rpc(
        'update_my_profile',
        params: {
          'p_full_name': _nameController.text.trim(),
          'p_phone': _phoneController.text.trim(),
          'p_bio': _bioController.text.trim(),
        },
      );

      HapticFeedback.heavyImpact();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(
                  LucideIcons.checkCircle2,
                  color: Theme.of(context).colorScheme.onSurface,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Text(t.extracted.profile_saved_successfully),
              ],
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppErrorMapper.safeMessage(e)),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) _updateState(() => _isSaving = false);
    }
  }
}
