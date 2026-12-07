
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
  final String? photoUrl;
  final bool isUploadingPhoto;

  const AuthState({
    this.status = AuthStatus.initial,
    this.errorMessage,
    this.userName,
    this.userEmail,
    this.userGender,
    this.userAge,
    this.photoUrl,
    this.isUploadingPhoto = false,
  });

  AuthState copyWith({
    AuthStatus? status,
    String? errorMessage,
    String? userName,
    String? userEmail,
    String? userGender,
    int? userAge,
    String? photoUrl,
    bool? isUploadingPhoto,
    bool clearError = false,
    bool clearAge = false,
    bool clearPhotoUrl = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      userGender: userGender ?? this.userGender,
      userAge: clearAge ? null : userAge ?? this.userAge,
      photoUrl: clearPhotoUrl ? null : photoUrl ?? this.photoUrl,
      isUploadingPhoto: isUploadingPhoto ?? this.isUploadingPhoto,
    );
  }
}
