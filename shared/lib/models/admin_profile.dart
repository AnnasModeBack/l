class AdminProfile {
  final String username;
  final String bio;
  final String avatarColor;
  final String? avatarUrl;

  const AdminProfile({
    this.username = '@admin',
    this.bio = 'Admin Support Resmi Key Room',
    this.avatarColor = '#4A9EFF',
    this.avatarUrl,
  });

  factory AdminProfile.fromJson(Map<String, dynamic> json) {
    return AdminProfile(
      username: (json['username'] ?? '@admin').toString(),
      bio: (json['bio'] ?? 'Admin Support Resmi Key Room').toString(),
      avatarColor: (json['avatar_color'] ?? '#4A9EFF').toString(),
      avatarUrl: json['avatar_url']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'username': username,
        'bio': bio,
        'avatar_color': avatarColor,
        if (avatarUrl != null) 'avatar_url': avatarUrl,
      };
}
