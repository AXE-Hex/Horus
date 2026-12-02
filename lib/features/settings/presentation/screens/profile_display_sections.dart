part of 'profile_screen.dart';

extension _ProfileDisplaySections on _ProfileScreenState {
  Widget _buildProfileScreen(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    _syncProfile(auth);
    if (!auth.hasPermission(RolePermission.editOwnProfile)) {
      return HorusPageScaffold(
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
    final avatarProvider = _selectedImageBytes != null
        ? MemoryImage(_selectedImageBytes!) as ImageProvider
        : profile?.avatarUrl?.isNotEmpty == true
        ? NetworkImage(profile!.avatarUrl!)
        : null;

    return HorusPageScaffold(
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
            _profileIdentityHeader(context, auth, avatarProvider),
            const SizedBox(height: AppSpacing.sectionSpacing),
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
            const SizedBox(height: AppSpacing.sectionSpacing),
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
            const SizedBox(height: AppSpacing.sectionSpacing),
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

  Widget _profileIdentityHeader(
    BuildContext context,
    AuthState auth,
    ImageProvider? avatarProvider,
  ) {
    final theme = Theme.of(context);
    final name = auth.profile?.fullName.trim() ?? '';
    final studentId = auth.profile?.studentId;
    return HorusCard(
      padding: EdgeInsets.zero,
      child: Stack(
        children: [
          PositionedDirectional(
            top: 0,
            start: 0,
            end: 0,
            child: Container(
              height: 76,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: [
                    AppColors.gold500.withValues(alpha: .22),
                    AppColors.gold900.withValues(alpha: .08),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (auth.hasPermission(RolePermission.accessMessaging))
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: const ChatPresenceSettingsButton(),
                  ),
                Center(
                  child: SizedBox(
                    width: 112,
                    height: 100,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircleAvatar(
                          key: const ValueKey('profile-reference-avatar'),
                          radius: 42,
                          backgroundColor: AppColors.gold500,
                          foregroundColor: AppColors.navy900,
                          foregroundImage: avatarProvider,
                          child: avatarProvider == null
                              ? name.isEmpty
                                    ? const Icon(Icons.person_outline, size: 38)
                                    : Text(
                                        name.characters.first.toUpperCase(),
                                        style: theme.textTheme.titleLarge
                                            ?.copyWith(
                                              color: AppColors.navy900,
                                              fontSize: 32,
                                              fontWeight: FontWeight.w500,
                                            ),
                                      )
                              : null,
                        ),
                        if (_isUploadingAvatar)
                          const Positioned.fill(
                            child: Center(child: CircularProgressIndicator()),
                          ),
                        PositionedDirectional(
                          bottom: 0,
                          end: 0,
                          child: Material(
                            color: theme.colorScheme.surface,
                            shape: CircleBorder(
                              side: BorderSide(
                                color: theme.colorScheme.outlineVariant,
                              ),
                            ),
                            child: HorusIconButton(
                              icon: Icons.photo_camera_outlined,
                              label: t.extracted.change_profile_photo,
                              onPressed: _isUploadingAvatar
                                  ? null
                                  : () => _pickImage(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.fieldSpacing),
                Text(
                  name.isEmpty ? t.extracted.user : name,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (auth.hasPermission(RolePermission.accessMessaging))
                  Center(child: ChatPresenceLabel(userId: auth.user!.id)),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  auth.role.displayName(),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (studentId?.trim().isNotEmpty == true) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    t.ui.formats.student_identifier(value: studentId!),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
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
