class UserProfile {
  final int id;
  final String username;
  final String email;
  final String? profileImage;
  final String firstName;
  final String lastName;

  UserProfile({
    required this.id,
    required this.username,
    required this.email,
    this.profileImage,
    required this.firstName,
    required this.lastName,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] ?? 0,
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      profileImage: json['profile_image'],
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
    );
  }

  String get fullName => [firstName, lastName].where((part) => part.isNotEmpty).join(' ');
}