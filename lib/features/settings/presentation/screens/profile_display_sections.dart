part of 'profile_screen.dart';

extension _ProfileDisplaySections on _ProfileScreenState {
  Widget _buildProfileScreen(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    _syncProfile(auth);
    if (!auth.hasPermission(RolePermission.editOwnProfile)) {
      return HorusPageScaffold(
        maxContentWidth: AppLayout.readingWidth,
        appBar: HorusAppBar(title: Text(t.navigation.view_profile)),
        body: Center(
          child: Text(
            auth.isLoading
                ? t.extracted.loading_profile
                : t.auth.access_pending.body,
          ),
        ),
      );
    }
    final profile = auth.profile;
    final avatarProvider = _selectedImage != null
        ? FileImage(_selectedImage!) as ImageProvider
        : profile?.avatarUrl?.isNotEmpty == true
        ? NetworkImage(profile!.avatarUrl!)
        : null;

    return HorusPageScaffold(
      maxContentWidth: AppLayout.readingWidth,
      appBar: HorusAppBar(
        title: Text(t.navigation.view_profile),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _saveProfile,
            child: _isSaving
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(t.extracted.save),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.xxxl),
          children: [
            HorusCard(
              variant: AppCardVariant.academic,
              child: Row(
                children: [
                  Stack(
                    alignment: AlignmentDirectional.bottomEnd,
                    children: [
                      CircleAvatar(
                        radius: 40,
                        foregroundImage: avatarProvider,
                        child: avatarProvider == null
                            ? const Icon(Icons.person_outline, size: 38)
                            : null,
                      ),
                      if (_isUploadingAvatar)
                        const Positioned.fill(
                          child: Center(child: CircularProgressIndicator()),
                        ),
                    ],
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile?.fullName ?? t.extracted.user,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          auth.role.displayName(),
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                  HorusIconButton(
                    icon: Icons.photo_camera_outlined,
                    label: t.extracted.change_profile_photo,
                    onPressed: _isUploadingAvatar
                        ? null
                        : () => _pickImage(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            HorusSectionHeader(title: t.extracted.personal_info),
            const SizedBox(height: AppSpacing.sm),
            HorusCard(
              child: Column(
                children: [
                  _buildProfileField(
                    label: t.extracted.full_name,
                    controller: _nameController,
                    icon: Icons.person_outline,
                    textInputAction: TextInputAction.next,
                    validator: (value) => value == null || value.trim().isEmpty
                        ? t.extracted.required
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _buildProfileField(
                    label: t.extracted.email,
                    controller: _emailController,
                    icon: Icons.alternate_email,
                    readOnly: true,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _buildProfileField(
                    label: t.extracted.phone_number,
                    controller: _phoneController,
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                  ),
                  if (_nationalIdController.text.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    _buildProfileField(
                      label: t.extracted.national_id,
                      controller: _nationalIdController,
                      icon: Icons.badge_outlined,
                      readOnly: true,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  _buildProfileField(
                    label: t.extracted.write_something_about_yourself,
                    controller: _bioController,
                    icon: Icons.edit_note_outlined,
                    maxLines: 4,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            HorusSectionHeader(title: t.extracted.account_info),
            const SizedBox(height: AppSpacing.sm),
            HorusCard(
              child: Column(
                children: [
                  _accountInfoRow(
                    context,
                    Icons.shield_outlined,
                    t.extracted.role,
                    auth.role.displayName(),
                  ),
                  const Divider(height: AppSpacing.xxl),
                  _accountInfoRow(
                    context,
                    Icons.verified_user_outlined,
                    t.extracted.account_status,
                    t.extracted.active,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            HorusButton(
              text: t.extracted.save_changes,
              onPressed: _isSaving ? null : _saveProfile,
              isLoading: _isSaving,
              icon: const Icon(Icons.save_outlined),
            ),
          ],
        ),
      ),
    );
  }

  Widget _accountInfoRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, color: Theme.of(context).colorScheme.primary),
      const SizedBox(width: AppSpacing.md),
      Expanded(
        child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
      ),
      const SizedBox(width: AppSpacing.md),
      Flexible(
        child: Text(
          value,
          textAlign: TextAlign.end,
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ),
    ],
  );
}
