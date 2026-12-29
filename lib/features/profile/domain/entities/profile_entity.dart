class ProfileEntity {
  final String id;
  final String email;
  final String displayName;
  final String role;
  const ProfileEntity({
    required this.id,
    required this.email,
    required this.displayName,
    this.role = 'user',
  });

  bool get isAdmin => role == 'admin';
}
