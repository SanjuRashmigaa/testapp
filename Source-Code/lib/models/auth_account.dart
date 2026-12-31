class AuthAccount {
  const AuthAccount({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.neighborhood,
    required this.passwordHash,
    required this.salt,
    required this.createdAt,
  });

  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String neighborhood;
  final String passwordHash;
  final String salt;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'neighborhood': neighborhood,
        'passwordHash': passwordHash,
        'salt': salt,
        'createdAt': createdAt.toIso8601String(),
      };

  factory AuthAccount.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] as String?)?.trim();
    final email = (json['email'] as String?)?.trim().toLowerCase();
    final passwordHash = (json['passwordHash'] as String?)?.trim();
    final salt = (json['salt'] as String?)?.trim();

    if (id == null ||
        id.isEmpty ||
        email == null ||
        email.isEmpty ||
        passwordHash == null ||
        passwordHash.isEmpty ||
        salt == null ||
        salt.isEmpty) {
      throw const FormatException('Invalid AuthAccount record');
    }

    return AuthAccount(
      id: id,
      fullName: (json['fullName'] as String?)?.trim() ?? 'Neighbor',
      email: email,
      phone: (json['phone'] as String?)?.trim() ?? '',
      neighborhood: (json['neighborhood'] as String?)?.trim() ?? 'Local area',
      passwordHash: passwordHash,
      salt: salt,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class AuthResult {
  const AuthResult._({
    required this.success,
    this.errorMessage,
    this.account,
  });

  const AuthResult.ok(AuthAccount account)
      : this._(success: true, account: account);

  const AuthResult.fail(String message)
      : this._(success: false, errorMessage: message);

  final bool success;
  final String? errorMessage;
  final AuthAccount? account;
}
