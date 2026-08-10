class User {
  final int? id;
  final String fullName;
  final String cpf;
  final String password;
  final int isAdmin;

  User({this.id, required this.fullName, required this.cpf, required this.password, this.isAdmin = 0});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'full_name': fullName,
      'cpf': cpf,
      'password': password,
      'is_admin': isAdmin,
    };
  }

  factory User.fromMap(Map<String, dynamic> m) => User(
        id: m['id'] as int?,
        fullName: m['full_name'],
        cpf: m['cpf'],
        password: m['password'],
        isAdmin: m['is_admin'] ?? 0,
      );
}
