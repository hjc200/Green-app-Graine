import '../models/user_model.dart';
import 'app_exceptions.dart';

/// Inscription, connexion, déconnexion.
///
/// Règles :
/// - Après signUp réussi, l'utilisateur est connecté (le faux backend le fait
///   toujours ; avec Supabase, cela suppose que la confirmation par e-mail
///   est désactivée pour le prototype).
/// - Le profil (table users) est créé automatiquement par le serveur.
///
/// Exceptions : [ValidationException] (e-mail/mot de passe invalides, e-mail déjà
/// utilisé), [AppAuthException] (identifiants incorrects), [NetworkException].
abstract class AuthService {
  /// Identifiant de l'utilisateur connecté, ou null.
  String? get currentUserId;

  bool get isSignedIn;

  /// Émet true à la connexion et false à la déconnexion
  /// (utile pour la redirection de go_router).
  Stream<bool> get signedInChanges;

  Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
    String? phone,
    UserRole role = UserRole.farmer,
    String? regionId,
  });

  Future<void> signIn({required String email, required String password});

  Future<void> signOut();
}
