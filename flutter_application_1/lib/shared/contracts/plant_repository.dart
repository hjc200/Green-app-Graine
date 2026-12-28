import '../models/category_model.dart';
import '../models/plant_model.dart';
import '../models/region_model.dart';
import '../models/seed_model.dart';
import 'app_exceptions.dart';

/// Catalogue agricole en LECTURE SEULE (le catalogue est rempli par l'équipe
/// depuis le tableau de bord Supabase).
///
/// Exceptions : [NetworkException], [UnknownException].
abstract class PlantRepository {
  /// Les 10 régions du Cameroun, triées par nom.
  Future<List<RegionModel>> getRegions();

  /// Les catégories de plantes, triées par nom.
  Future<List<CategoryModel>> getCategories();

  /// Recherche de plantes. Tous les filtres sont facultatifs et se cumulent.
  /// - [query] : texte contenu dans le nom (sans tenir compte des majuscules)
  /// - [regionId] : plantes adaptées à cette région
  /// - [categoryId] : plantes de cette catégorie
  Future<List<PlantModel>> searchPlants({
    String? query,
    String? regionId,
    String? categoryId,
  });

  /// Une fiche plante, ou null si elle n'existe pas.
  Future<PlantModel?> getPlantById(String id);

  /// Les semences d'une plante (peut être une liste vide).
  Future<List<SeedModel>> getSeedsForPlant(String plantId);
}
