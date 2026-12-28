import '../models/conversation_model.dart';
import '../models/message_model.dart';
import 'app_exceptions.dart';

/// Messagerie simple (texte seulement, pas de notifications push).
///
/// Règles :
/// - Une conversation naît toujours d'une annonce, entre un acheteur
///   (l'utilisateur connecté) et le vendeur (propriétaire de l'annonce).
/// - Seuls les deux participants peuvent lire et écrire.
/// - Un message fait de 1 à 2000 caractères.
///
/// Exceptions : [AppAuthException], [ValidationException],
/// [PermissionException], [NotFoundException], [NetworkException].
abstract class MessageRepository {
  /// Conversations de l'utilisateur connecté.
  Future<List<ConversationModel>> getConversations();

  /// Renvoie la conversation existante pour cette annonce, ou la crée.
  Future<ConversationModel> getOrCreateConversation({
    required String publicationId,
    required String sellerId,
  });

  /// Messages d'une conversation, du plus ancien au plus récent.
  Future<List<MessageModel>> getMessages(String conversationId);

  /// Envoie un message (l'expéditeur est l'utilisateur connecté).
  Future<MessageModel> sendMessage({
    required String conversationId,
    required String content,
  });

  /// Flux en direct : émet la liste complète à l'ouverture, puis à chaque
  /// nouveau message.
  Stream<List<MessageModel>> watchMessages(String conversationId);
}
