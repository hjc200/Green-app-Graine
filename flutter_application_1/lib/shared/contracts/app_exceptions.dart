/// Exceptions communes : les écrans n'attrapent QUE ces types.
/// Les implémentations (faux backend, Supabase) traduisent leurs erreurs
/// internes en l'une de ces exceptions.
class AppException implements Exception {
  /// Message lisible par l'utilisateur (en français).
  final String message;
  const AppException(this.message);

  @override
  String toString() => '$runtimeType: $message';
}

/// Connexion refusée, session absente ou expirée.
class AppAuthException extends AppException {
  const AppAuthException(super.message);
}

/// Données invalides (champ vide, e-mail déjà utilisé, etc.).
class ValidationException extends AppException {
  const ValidationException(super.message);
}

/// Élément introuvable.
class NotFoundException extends AppException {
  const NotFoundException(super.message);
}

/// Action interdite (modifier l'annonce d'un autre, lire une conversation d'autrui).
class PermissionException extends AppException {
  const PermissionException(super.message);
}

/// Pas de connexion ou serveur injoignable.
class NetworkException extends AppException {
  const NetworkException(super.message);
}

/// Erreur imprévue.
class UnknownException extends AppException {
  const UnknownException(super.message);
}
