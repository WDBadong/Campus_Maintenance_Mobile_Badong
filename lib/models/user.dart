class User {
  final String email;
  final String role;

  User({required this.email, required this.role});

  factory User.guest() {
    return User(email: 'guest@local', role: 'viewer');
  }
}
