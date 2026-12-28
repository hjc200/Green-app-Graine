import 'dart:io';

import '../models/publication_model.dart';
import 'app_exceptions.dart';

/// Annonces agricoles.
///
/// Règles :
/// - Lecture : tout le monde. Écriture : uniquement le propriétaire.
/// - Le propriétaire est TOUJOURS l'utilisateur connecté : le champ userId du
///   modèle envoyé est ignoré.
///
/// Exceptions : [AppAuthException] (non connecté), [ValidationException]
/// (titre trop court...), [PermissionException] (annonce d'un autre),
/// [NotFoundException], [NetworkException].
abstract class PublicationRepository {
  /// Annonces, les plus récentes d'abord.
  /// - [query] : texte dans le titre ou la description
  /// - [regionId], [plantId] : filtres
  /// - [onlyAvailable] : true = masque les annonces vendues
  Future<List<PublicationModel>> getPublications({
    String? query,
    String? regionId,
    String? plantId,
    bool onlyAvailable = true,
  });

  Future<PublicationModel?> getPublicationById(String id);

  /// Annonces de l'utilisateur connecté (vendues comprises).
  Future<List<PublicationModel>> getMyPublications();

  /// Crée une annonce et renvoie l'annonce créée (avec son id).
  /// [images] : photos à envoyer (le support complet arrive avec le stockage).
  Future<PublicationModel> createPublication(
    PublicationModel publication, {
    List<File> images = const [],
  });

  /// Modifie une de ses annonces (le champ id du modèle désigne l'annonce).
  Future<PublicationModel> updatePublication(PublicationModel publication);

  Future<void> deletePublication(String id);
}
