class UserProfile {
  final String login;
  final String email;
  final String birthday;
  final String address;
  final String postalCode;
  final String city;

  const UserProfile({
    required this.login,
    required this.email,
    required this.birthday,
    required this.address,
    required this.postalCode,
    required this.city,
  });

  factory UserProfile.fromMap(Map<String, dynamic> data) {
    return UserProfile(
      login: data['login'] as String? ?? '',
      email: data['email'] as String? ?? '',
      birthday: data['birthday'] as String? ?? '',
      address: data['address'] as String? ?? '',
      postalCode: data['postalCode'] as String? ?? '',
      city: data['city'] as String? ?? '',
    );
  }
}
