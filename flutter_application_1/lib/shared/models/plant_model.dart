class PlantModel {
  final String id;
  final String name;
  final String? scientificName;
  final String? categoryId;
  final String? description;
  final String? plantingMethod;
  final String? climate;
  final String? plantingSeason;
  final String? imageUrl;

  /// Régions où la plante convient (table plant_regions).
  final List<String> regionIds;

  const PlantModel({
    required this.id,
    required this.name,
    this.scientificName,
    this.categoryId,
    this.description,
    this.plantingMethod,
    this.climate,
    this.plantingSeason,
    this.imageUrl,
    this.regionIds = const [],
  });

  /// Accepte une ligne de la table plants, éventuellement avec la jointure
  /// `plant_regions(region_id)` (select('*, plant_regions(region_id)')).
  factory PlantModel.fromJson(Map<String, dynamic> json) {
    final regions = json['plant_regions'];
    return PlantModel(
      id: json['id'] as String,
      name: json['name'] as String,
      scientificName: json['scientific_name'] as String?,
      categoryId: json['category_id'] as String?,
      description: json['description'] as String?,
      plantingMethod: json['planting_method'] as String?,
      climate: json['climate'] as String?,
      plantingSeason: json['planting_season'] as String?,
      imageUrl: json['image_url'] as String?,
      regionIds: regions is List
          ? regions
              .map((e) => (e as Map<String, dynamic>)['region_id'] as String)
              .toList()
          : const [],
    );
  }
}
