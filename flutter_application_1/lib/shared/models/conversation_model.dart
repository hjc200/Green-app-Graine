import '../utils/json_utils.dart';

class ConversationModel {
  final String id;
  final String publicationId;
  final String buyerId;
  final String sellerId;
  final DateTime? createdAt;

  const ConversationModel({
    required this.id,
    required this.publicationId,
    required this.buyerId,
    required this.sellerId,
    this.createdAt,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) =>
      ConversationModel(
        id: json['id'] as String,
        publicationId: json['publication_id'] as String,
        buyerId: json['buyer_id'] as String,
        sellerId: json['seller_id'] as String,
        createdAt: parseDate(json['created_at']),
      );
}
