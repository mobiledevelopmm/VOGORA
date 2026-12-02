enum AuthStatus {
  initial,
  loading,
  authenticated,
  needsGenderSelection,
  needsStyleProfile,
  unauthenticated,
  error,
}

class AuthState {
  final AuthStatus status;
  final String? errorMessage;
  final String? userName;
  final String? userEmail;
  final String? userGender;
  final int? userAge;

  const AuthState({
    this.status = AuthStatus.initial,
    this.errorMessage,
    this.userName,
    this.userEmail,
    this.userGender,
    this.userAge,
  });

  AuthState copyWith({
    AuthStatus? status,
    String? errorMessage,
    String? userName,
    String? userEmail,
    String? userGender,
    int? userAge,
    bool clearError = false,
    bool clearAge = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      userGender: userGender ?? this.userGender,
      userAge: clearAge ? null : userAge ?? this.userAge,
    );
  }
}