import '../models/user_model.dart';
import 'app_exceptions.dart';

/// Profil des utilisateurs.
///
/// Exceptions : [AppAuthException] si personne n'est connecté,
/// [NotFoundException], [ValidationException], [NetworkException].
abstract class UserService {
  /// Profil de l'utilisateur connecté.
  Future<UserModel> getCurrentUser();

  /// Profil d'un autre utilisateur (ex. le vendeur d'une annonce), ou null.
  Future<UserModel?> getUserById(String id);

  /// Modifie UNIQUEMENT le profil de l'utilisateur connecté.
  /// Seuls les paramètres non nuls sont modifiés.
  Future<UserModel> updateProfile({
    String? fullName,
    String? phone,
    UserRole? role,
    String? regionId,
    String? avatarUrl,
  });
}
