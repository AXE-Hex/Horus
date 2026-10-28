class ProfileChanges {
  const ProfileChanges({
    required this.fullName,
    required this.phone,
    required this.bio,
    this.avatarUrl,
  });

  final String fullName;
  final String phone;
  final String bio;
  final String? avatarUrl;
}
