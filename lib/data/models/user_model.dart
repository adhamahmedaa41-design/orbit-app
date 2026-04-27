class UserModel {
  final String id;
  final String email;
  final String name;
  final String username;
  final String role;
  final bool isVerified;
  final String braceletCode;
  final String profilePic;
  final String bio;

  UserModel({
    required this.id,
    required this.email,
    required this.name,
    this.username = '',
    this.role = 'user',
    this.isVerified = false,
    this.braceletCode = '',
    this.profilePic = '',
    this.bio = '',
  });

  bool get isGuest => role == 'guest';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final email = (json['email'] ?? '').toString();
    final apiName = (json['name'] ?? '').toString().trim();
    final firstName = (json['firstName'] ?? '').toString().trim();
    final lastName = (json['lastName'] ?? '').toString().trim();
    final apiUsername = (json['username'] ?? '').toString().trim();

    final composedName = [firstName, lastName].where((part) => part.isNotEmpty).join(' ').trim();
    final resolvedName = apiName.isNotEmpty
        ? apiName
        : (composedName.isNotEmpty
            ? composedName
        : (apiUsername.isNotEmpty ? apiUsername : ''));
    final resolvedUsername = apiUsername.isNotEmpty
        ? apiUsername
      : (resolvedName.isNotEmpty ? resolvedName : '');

    return UserModel(
      id: json['id'] ?? json['_id'] ?? '',
      email: email,
      name: resolvedName,
      username: resolvedUsername,
      role: json['role'] ?? 'user',
      isVerified: json['isVerified'] ?? false,
      braceletCode: json['braceletCode'] ?? '',
      profilePic: json['profilePic'] ?? '',
      bio: json['bio'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'name': name,
      'username': username,
        'role': role,
        'isVerified': isVerified,
        'braceletCode': braceletCode,
        'profilePic': profilePic,
        'bio': bio,
      };

  UserModel copyWith({
    String? name,
    String? username,
    String? profilePic,
    String? bio,
  }) {
    return UserModel(
      id: id,
      email: email,
      name: name ?? this.name,
      username: username ?? this.username,
      role: role,
      isVerified: isVerified,
      braceletCode: braceletCode,
      profilePic: profilePic ?? this.profilePic,
      bio: bio ?? this.bio,
    );
  }
}
