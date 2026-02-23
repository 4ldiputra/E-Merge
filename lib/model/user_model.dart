class User {
  final int? id;
  final String username;
  final String password;
  final String profesi;
  final String role;

  User({
    this.id,
    required this.username,
    required this.password,
    required this.profesi,
    required this.role,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'password': password,
      'profesi': profesi,
      'role': role,
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int?,
      username: json['username'] as String,
      password: json['password'] as String,
      profesi: json['profesi'] as String,
      role: json['role'] as String,
    );
  }

  User copyWith({
    int? id,
    String? username,
    String? password,
    String? profesi,
    String? role,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      password: password ?? this.password,
      profesi: profesi ?? this.profesi,
      role: role ?? this.role,
    );
  }
}