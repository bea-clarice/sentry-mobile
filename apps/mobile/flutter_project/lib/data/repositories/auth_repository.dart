import '../../core/network/token_storage.dart';
import '../models/user_model.dart';

class FirstLoginTicket {
  const FirstLoginTicket({
    required this.setupTicket,
    required this.expiresInSeconds,
    required this.nextStep,
  });

  final String setupTicket;
  final int expiresInSeconds;
  final String nextStep;

  factory FirstLoginTicket.fromJson(Map<String, dynamic> json) {
    return FirstLoginTicket(
      setupTicket: json['setup_ticket'] as String,
      expiresInSeconds: (json['expires_in'] as num?)?.toInt() ?? 600,
      nextStep: json['next'] as String? ?? 'POST /api/v1/auth/first-login/complete',
    );
  }
}

abstract class AuthRepository {
  Future<AuthTokens> login({
    required String identifier,
    required String password,
  });

  Future<AuthTokens> refreshTokens({required String refreshToken});

  Future<void> logout();

  Future<UserModel> getOwnProfile();

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<FirstLoginTicket> firstLogin({
    required String universityId,
    required String password,
  });

  Future<void> completeFirstLogin({
    required String setupTicket,
    required String newPassword,
    required String repeatPassword,
  });

  Future<FaceStatusModel> getFaceStatus();
}
