part of 'profile_screen.dart';

extension _ProfileEditingSections on _ProfileScreenState {
  Future<void> _pickImage(BuildContext context) async {
    HapticFeedback.mediumImpact();

    showHorusBottomSheet<void>(
      context: context,
      builder: (ctx) => HorusBottomSheet(
        title: Text(t.extracted.change_profile_photo),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
                  color: HorusSemanticColors.of(context).danger,
                  onTap: () {
                    Navigator.pop(ctx);
                    _updateState(() {
                      _selectedImage = null;
                      _selectedImageBytes = null;
                    });
                  },
                ),
              ],
            ],
          ),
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
    final userId = _loadedUserId;
    if (userId == null || !_ownsCurrentProfile(userId)) return;
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 800,
        maxHeight: 800,
      );
      if (picked != null && _ownsCurrentProfile(userId)) {
        final bytes = await picked.readAsBytes();
        if (!_ownsCurrentProfile(userId)) return;
        _updateState(() {
          _selectedImage = picked;
          _selectedImageBytes = bytes;
        });
        await _uploadAvatar();
      }
    } catch (e) {
      if (mounted && _ownsCurrentProfile(userId)) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(AppErrorMapper.safeMessage(e))));
      }
    }
  }

  Future<void> _uploadAvatar() async {
    if (_selectedImage == null || _selectedImageBytes == null) return;
    final auth = ref.read(authControllerProvider);
    final userId = auth.user?.id;
    if (userId == null || !_ownsCurrentProfile(userId)) return;
    final selectedImage = _selectedImage!;
    final bytes = _selectedImageBytes!;

    _updateState(() => _isUploadingAvatar = true);
    try {
      final repository = ref.read(profileRepositoryProvider);
      final publicUrl = await repository.uploadAvatar(
        userId,
        bytes: bytes,
        fileName: selectedImage.name,
      );
      if (!_ownsCurrentProfile(userId)) return;

      await repository.updateOwnProfile(
        userId,
        ProfileChanges(
          fullName: auth.profile?.fullName ?? '',
          phone: auth.profile?.phone ?? '',
          bio: auth.profile?.bio ?? '',
          avatarUrl: publicUrl,
        ),
      );

      if (mounted && _ownsCurrentProfile(userId)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(t.extracted.profile_photo_updated),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted && _ownsCurrentProfile(userId)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppErrorMapper.safeMessage(e)),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (_ownsCurrentProfile(userId)) {
        _updateState(() => _isUploadingAvatar = false);
      }
    }
  }

  Future<void> _saveProfile() async {
    final auth = ref.read(authControllerProvider);
    final userId = auth.user?.id;
    if (userId == null || !_ownsCurrentProfile(userId)) return;
    if (!(_formKey.currentState?.validate() ?? true)) return;
    _updateState(() => _isSaving = true);
    HapticFeedback.mediumImpact();

    try {
      if (!_ownsCurrentProfile(userId)) return;

      await ref
          .read(profileRepositoryProvider)
          .updateOwnProfile(
            userId,
            ProfileChanges(
              fullName: _nameController.text.trim(),
              phone: _phoneController.text.trim(),
              bio: _bioController.text.trim(),
            ),
          );

      HapticFeedback.heavyImpact();
      if (mounted && _ownsCurrentProfile(userId)) {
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
      if (mounted && _ownsCurrentProfile(userId)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppErrorMapper.safeMessage(e)),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (_ownsCurrentProfile(userId)) _updateState(() => _isSaving = false);
    }
  }
}
