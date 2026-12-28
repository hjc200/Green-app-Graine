import '../models/plant_model.dart';
import '../models/publication_model.dart';
import 'app_exceptions.dart';

/// Favoris de l'utilisateur connecté (plantes ET/OU annonces).
/// Ajouter un favori déjà présent ne fait rien (pas d'erreur).
///
/// Exceptions : [AppAuthException], [NotFoundException], [NetworkException].
abstract class FavoriteRepository {
  Future<List<PlantModel>> getFavoritePlants();
  Future<List<PublicationModel>> getFavoritePublications();

  Future<void> addFavoritePlant(String plantId);
  Future<void> removeFavoritePlant(String plantId);

  Future<void> addFavoritePublication(String publicationId);
  Future<void> removeFavoritePublication(String publicationId);
}
