class User {
  final String id;
  final String name;
  final String email;
  final String token;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.token,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    if (json.containsKey('user')) {
      final userData = json['user'] as Map<String, dynamic>;

      return User(
        id: userData['id'].toString(),
        name: userData['name'],
        email: userData['email'],
        token: json['token'],
      );
    }

    return User(
      id: json['id'].toString(),
      name: json['name'],
      email: json['email'],
      token: json['token'],
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'email': email, 'token': token};
  }
}
