/// Exception thrown by [AuthService] for expected authentication failures.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Authenticated user profile stored in local session storage.
class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String email;
  final DateTime createdAt;

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'T';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'email': email,
        'createdAt': createdAt.toIso8601String(),
      };

  factory AuthUser.fromJson(Map<String, dynamic> json) => AuthUser(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}

/// Active login session with expiration tracking and guest-mode flag.
class AuthSession {
  const AuthSession({
    required this.user,
    required this.token,
    required this.signedInAt,
    required this.expiresAt,
    this.isGuest = false,
  });

  final AuthUser user;
  final String token;
  final DateTime signedInAt;
  final DateTime expiresAt;
  final bool isGuest;

  bool isExpired({DateTime? now}) =>
      (now ?? DateTime.now()).isAfter(expiresAt);

  Map<String, dynamic> toJson() => <String, dynamic>{
        'user': user.toJson(),
        'token': token,
        'signedInAt': signedInAt.toIso8601String(),
        'expiresAt': expiresAt.toIso8601String(),
        'isGuest': isGuest,
      };

  factory AuthSession.fromJson(Map<String, dynamic> json) => AuthSession(
        user: AuthUser.fromJson(json['user'] as Map<String, dynamic>),
        token: json['token'] as String,
        signedInAt: DateTime.parse(json['signedInAt'] as String),
        expiresAt: DateTime.parse(json['expiresAt'] as String),
        isGuest: json['isGuest'] as bool? ?? false,
      );
}
