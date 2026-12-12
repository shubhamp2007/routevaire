class AuthTokens {
  final String accessToken;

  const AuthTokens({required this.accessToken});

  factory AuthTokens.fromJson(Map<String, dynamic> json) {
    return AuthTokens(accessToken: json['access_token'] as String);
  }
}
