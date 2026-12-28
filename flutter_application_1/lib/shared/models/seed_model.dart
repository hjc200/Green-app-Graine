class SeedModel {
  final String id;
  final String plantId;
  final String name;
  final String? description;
  final String? imageUrl;
  final int? germinationDays;

  const SeedModel({
    required this.id,
    required this.plantId,
    required this.name,
    this.description,
    this.imageUrl,
    this.germinationDays,
  });

  factory SeedModel.fromJson(Map<String, dynamic> json) => SeedModel(
        id: json['id'] as String,
        plantId: json['plant_id'] as String,
        name: json['name'] as String,
        description: json['description'] as String?,
        imageUrl: json['image_url'] as String?,
        germinationDays: json['germination_days'] as int?,
      );
}
