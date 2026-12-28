import '../utils/json_utils.dart';

enum PublicationStatus {
  available,
  sold;

  /// Valeur stockée dans la base : 'available' ou 'sold'.
  String get value => name;

  static PublicationStatus fromValue(String? value) =>
      PublicationStatus.values.firstWhere(
        (s) => s.name == value,
        orElse: () => PublicationStatus.available,
      );
}

/// Une annonce agricole.
///
/// Pour CRÉER une annonce, remplissez seulement regionId et title (et les
/// champs optionnels voulus) : id, userId et createdAt sont ignorés, c'est le
/// repository qui utilise l'utilisateur connecté et le serveur qui génère le reste.
class PublicationModel {
  final String id;
  final String userId;
  final String? plantId;
  final String regionId;
  final String title;
  final String? description;
  final double? price;
  final double? quantity;
  final String? unit;
  final PublicationStatus status;
  final List<String> imageUrls;
  final DateTime? createdAt;

  /// Infos du vendeur, remplies en lecture pour afficher « Appeler / WhatsApp ».
  final String? sellerName;
  final String? sellerPhone;

  const PublicationModel({
    this.id = '',
    this.userId = '',
    this.plantId,
    required this.regionId,
    required this.title,
    this.description,
    this.price,
    this.quantity,
    this.unit,
    this.status = PublicationStatus.available,
    this.imageUrls = const [],
    this.createdAt,
    this.sellerName,
    this.sellerPhone,
  });

  /// Accepte une ligne de publications avec les jointures optionnelles
  /// `publication_images(image_url, position)` et `users(full_name, phone)`.
  factory PublicationModel.fromJson(Map<String, dynamic> json) {
    final images = json['publication_images'];
    final seller = json['users'];
    return PublicationModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      plantId: json['plant_id'] as String?,
      regionId: json['region_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      price: parseDouble(json['price']),
      quantity: parseDouble(json['quantity']),
      unit: json['unit'] as String?,
      status: PublicationStatus.fromValue(json['status'] as String?),
      imageUrls: images is List ? _sortedUrls(images) : const [],
      createdAt: parseDate(json['created_at']),
      sellerName:
          seller is Map<String, dynamic> ? seller['full_name'] as String? : null,
      sellerPhone:
          seller is Map<String, dynamic> ? seller['phone'] as String? : null,
    );
  }

  static List<String> _sortedUrls(List<dynamic> images) {
    final rows = images.cast<Map<String, dynamic>>().toList()
      ..sort((a, b) => ((a['position'] as int?) ?? 0)
          .compareTo((b['position'] as int?) ?? 0));
    return rows.map((r) => r['image_url'] as String).toList();
  }

  /// Colonnes envoyées à la base à la création (user_id est ajouté par le repository).
  Map<String, dynamic> toInsertJson() => {
        'plant_id': plantId,
        'region_id': regionId,
        'title': title,
        'description': description,
        'price': price,
        'quantity': quantity,
        'unit': unit,
        'status': status.value,
      };

  PublicationModel copyWith({
    String? id,
    String? userId,
    String? plantId,
    String? regionId,
    String? title,
    String? description,
    double? price,
    double? quantity,
    String? unit,
    PublicationStatus? status,
    List<String>? imageUrls,
    DateTime? createdAt,
    String? sellerName,
    String? sellerPhone,
  }) =>
      PublicationModel(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        plantId: plantId ?? this.plantId,
        regionId: regionId ?? this.regionId,
        title: title ?? this.title,
        description: description ?? this.description,
        price: price ?? this.price,
        quantity: quantity ?? this.quantity,
        unit: unit ?? this.unit,
        status: status ?? this.status,
        imageUrls: imageUrls ?? this.imageUrls,
        createdAt: createdAt ?? this.createdAt,
        sellerName: sellerName ?? this.sellerName,
        sellerPhone: sellerPhone ?? this.sellerPhone,
      );
}
