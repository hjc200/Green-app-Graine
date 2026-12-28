import 'dart:io';

import '../../contracts/contracts.dart';
import '../../models/models.dart';
import 'fake_backend.dart';

// ---------------------------------------------------------------------------
// AuthService
// ---------------------------------------------------------------------------
class FakeAuthService implements AuthService {
  FakeAuthService(this.backend);
  final FakeBackend backend;

  @override
  String? get currentUserId => backend.currentUserId;

  @override
  bool get isSignedIn => backend.currentUserId != null;

  @override
  Stream<bool> get signedInChanges => backend.signedInEvents.stream;

  @override
  Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
    String? phone,
    UserRole role = UserRole.farmer,
    String? regionId,
  }) async {
    await backend.delay();
    final cleanEmail = email.trim().toLowerCase();
    if (!cleanEmail.contains('@')) {
      throw const ValidationException('Adresse e-mail invalide.');
    }
    if (password.length < 6) {
      throw const ValidationException(
        'Le mot de passe doit contenir au moins 6 caractères.',
      );
    }
    if (fullName.trim().isEmpty) {
      throw const ValidationException('Le nom est obligatoire.');
    }
    if (backend.userIdsByEmail.containsKey(cleanEmail)) {
      throw const ValidationException('Cette adresse e-mail est déjà utilisée.');
    }
    final id = backend.nextId('user');
    backend.addUser(
      UserModel(
        id: id,
        fullName: fullName.trim(),
        phone: phone,
        role: role,
        regionId: regionId,
        createdAt: DateTime.now(),
      ),
      cleanEmail,
      password,
    );
    backend.currentUserId = id;
    backend.signedInEvents.add(true);
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    await backend.delay();
    final cleanEmail = email.trim().toLowerCase();
    final expected = backend.passwordsByEmail[cleanEmail];
    if (expected == null || expected != password) {
      throw const AppAuthException('E-mail ou mot de passe incorrect.');
    }
    backend.currentUserId = backend.userIdsByEmail[cleanEmail];
    backend.signedInEvents.add(true);
  }

  @override
  Future<void> signOut() async {
    await backend.delay();
    backend.currentUserId = null;
    backend.signedInEvents.add(false);
  }
}

// ---------------------------------------------------------------------------
// UserService
// ---------------------------------------------------------------------------
class FakeUserService implements UserService {
  FakeUserService(this.backend);
  final FakeBackend backend;

  @override
  Future<UserModel> getCurrentUser() async {
    await backend.delay();
    final id = backend.requireUserId();
    final user = backend.users[id];
    if (user == null) throw const NotFoundException('Profil introuvable.');
    return user;
  }

  @override
  Future<UserModel?> getUserById(String id) async {
    await backend.delay();
    return backend.users[id];
  }

  @override
  Future<UserModel> updateProfile({
    String? fullName,
    String? phone,
    UserRole? role,
    String? regionId,
    String? avatarUrl,
  }) async {
    await backend.delay();
    final id = backend.requireUserId();
    final current = backend.users[id];
    if (current == null) throw const NotFoundException('Profil introuvable.');
    if (fullName != null && fullName.trim().isEmpty) {
      throw const ValidationException('Le nom ne peut pas être vide.');
    }
    final updated = current.copyWith(
      fullName: fullName?.trim(),
      phone: phone,
      role: role,
      regionId: regionId,
      avatarUrl: avatarUrl,
    );
    backend.users[id] = updated;
    return updated;
  }
}

// ---------------------------------------------------------------------------
// PlantRepository
// ---------------------------------------------------------------------------
class FakePlantRepository implements PlantRepository {
  FakePlantRepository(this.backend);
  final FakeBackend backend;

  @override
  Future<List<RegionModel>> getRegions() async {
    await backend.delay();
    return List.of(backend.regions)..sort((a, b) => a.name.compareTo(b.name));
  }

  @override
  Future<List<CategoryModel>> getCategories() async {
    await backend.delay();
    return List.of(backend.categories)
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  @override
  Future<List<PlantModel>> searchPlants({
    String? query,
    String? regionId,
    String? categoryId,
  }) async {
    await backend.delay();
    final q = query?.trim().toLowerCase();
    return backend.plants.where((p) {
      if (q != null && q.isNotEmpty && !p.name.toLowerCase().contains(q)) {
        return false;
      }
      if (regionId != null && !p.regionIds.contains(regionId)) return false;
      if (categoryId != null && p.categoryId != categoryId) return false;
      return true;
    }).toList();
  }

  @override
  Future<PlantModel?> getPlantById(String id) async {
    await backend.delay();
    for (final p in backend.plants) {
      if (p.id == id) return p;
    }
    return null;
  }

  @override
  Future<List<SeedModel>> getSeedsForPlant(String plantId) async {
    await backend.delay();
    return backend.seeds.where((s) => s.plantId == plantId).toList();
  }
}

// ---------------------------------------------------------------------------
// PublicationRepository
// ---------------------------------------------------------------------------
class FakePublicationRepository implements PublicationRepository {
  FakePublicationRepository(this.backend);
  final FakeBackend backend;

  PublicationModel _withSeller(PublicationModel p) {
    final seller = backend.users[p.userId];
    return p.copyWith(
      sellerName: seller?.fullName,
      sellerPhone: seller?.phone,
    );
  }

  int _newestFirst(PublicationModel a, PublicationModel b) =>
      (b.createdAt ?? DateTime(2000)).compareTo(a.createdAt ?? DateTime(2000));

  @override
  Future<List<PublicationModel>> getPublications({
    String? query,
    String? regionId,
    String? plantId,
    bool onlyAvailable = true,
  }) async {
    await backend.delay();
    final q = query?.trim().toLowerCase();
    final result = backend.publications.where((p) {
      if (onlyAvailable && p.status != PublicationStatus.available) {
        return false;
      }
      if (regionId != null && p.regionId != regionId) return false;
      if (plantId != null && p.plantId != plantId) return false;
      if (q != null && q.isNotEmpty) {
        final text = '${p.title} ${p.description ?? ''}'.toLowerCase();
        if (!text.contains(q)) return false;
      }
      return true;
    }).map(_withSeller).toList()
      ..sort(_newestFirst);
    return result;
  }

  @override
  Future<PublicationModel?> getPublicationById(String id) async {
    await backend.delay();
    for (final p in backend.publications) {
      if (p.id == id) return _withSeller(p);
    }
    return null;
  }

  @override
  Future<List<PublicationModel>> getMyPublications() async {
    await backend.delay();
    final uid = backend.requireUserId();
    return backend.publications
        .where((p) => p.userId == uid)
        .map(_withSeller)
        .toList()
      ..sort(_newestFirst);
  }

  @override
  Future<PublicationModel> createPublication(
    PublicationModel publication, {
    List<File> images = const [],
  }) async {
    await backend.delay();
    final uid = backend.requireUserId();
    if (publication.title.trim().length < 3) {
      throw const ValidationException(
        'Le titre doit contenir au moins 3 caractères.',
      );
    }
    final price = publication.price;
    if (price != null && price < 0) {
      throw const ValidationException('Le prix ne peut pas être négatif.');
    }
    final created = publication.copyWith(
      id: backend.nextId('pub'),
      userId: uid,
      title: publication.title.trim(),
      createdAt: DateTime.now(),
    );
    backend.publications.add(created);
    return _withSeller(created);
  }

  @override
  Future<PublicationModel> updatePublication(
    PublicationModel publication,
  ) async {
    await backend.delay();
    final uid = backend.requireUserId();
    final index = backend.publications.indexWhere(
      (p) => p.id == publication.id,
    );
    if (index < 0) throw const NotFoundException('Annonce introuvable.');
    final existing = backend.publications[index];
    if (existing.userId != uid) {
      throw const PermissionException(
        'Vous ne pouvez modifier que vos propres annonces.',
      );
    }
    final updated = publication.copyWith(
      userId: existing.userId,
      createdAt: existing.createdAt,
    );
    backend.publications[index] = updated;
    return _withSeller(updated);
  }

  @override
  Future<void> deletePublication(String id) async {
    await backend.delay();
    final uid = backend.requireUserId();
    final index = backend.publications.indexWhere((p) => p.id == id);
    if (index < 0) throw const NotFoundException('Annonce introuvable.');
    if (backend.publications[index].userId != uid) {
      throw const PermissionException(
        'Vous ne pouvez supprimer que vos propres annonces.',
      );
    }
    backend.publications.removeAt(index);
    // Comme la base : conversations et favoris liés disparaissent avec l'annonce.
    final removedConversations = backend.conversations
        .where((c) => c.publicationId == id)
        .map((c) => c.id)
        .toSet();
    backend.conversations.removeWhere((c) => c.publicationId == id);
    backend.messages
        .removeWhere((m) => removedConversations.contains(m.conversationId));
    backend.favoritePublicationKeys.removeWhere((k) => k.endsWith('|$id'));
  }
}

// ---------------------------------------------------------------------------
// MessageRepository
// ---------------------------------------------------------------------------
class FakeMessageRepository implements MessageRepository {
  FakeMessageRepository(this.backend);
  final FakeBackend backend;

  ConversationModel _requireParticipant(String conversationId, String uid) {
    final index = backend.conversations.indexWhere(
      (c) => c.id == conversationId,
    );
    if (index < 0) throw const NotFoundException('Conversation introuvable.');
    final conversation = backend.conversations[index];
    if (conversation.buyerId != uid && conversation.sellerId != uid) {
      throw const PermissionException(
        'Vous ne faites pas partie de cette conversation.',
      );
    }
    return conversation;
  }

  @override
  Future<List<ConversationModel>> getConversations() async {
    await backend.delay();
    final uid = backend.requireUserId();
    return backend.conversations
        .where((c) => c.buyerId == uid || c.sellerId == uid)
        .toList();
  }

  @override
  Future<ConversationModel> getOrCreateConversation({
    required String publicationId,
    required String sellerId,
  }) async {
    await backend.delay();
    final uid = backend.requireUserId();
    if (uid == sellerId) {
      throw const ValidationException(
        'Vous ne pouvez pas vous écrire à vous-même.',
      );
    }
    final publicationIndex = backend.publications.indexWhere(
      (p) => p.id == publicationId,
    );
    if (publicationIndex < 0) {
      throw const NotFoundException('Annonce introuvable.');
    }
    if (backend.publications[publicationIndex].userId != sellerId) {
      throw const ValidationException(
        'Ce vendeur n\'est pas le propriétaire de l\'annonce.',
      );
    }
    for (final c in backend.conversations) {
      if (c.publicationId == publicationId && c.buyerId == uid) return c;
    }
    final created = ConversationModel(
      id: backend.nextId('conv'),
      publicationId: publicationId,
      buyerId: uid,
      sellerId: sellerId,
      createdAt: DateTime.now(),
    );
    backend.conversations.add(created);
    return created;
  }

  @override
  Future<List<MessageModel>> getMessages(String conversationId) async {
    await backend.delay();
    final uid = backend.requireUserId();
    _requireParticipant(conversationId, uid);
    return backend.messages
        .where((m) => m.conversationId == conversationId)
        .toList();
  }

  @override
  Future<MessageModel> sendMessage({
    required String conversationId,
    required String content,
  }) async {
    await backend.delay();
    final uid = backend.requireUserId();
    _requireParticipant(conversationId, uid);
    final text = content.trim();
    if (text.isEmpty || text.length > 2000) {
      throw const ValidationException(
        'Le message doit contenir entre 1 et 2000 caractères.',
      );
    }
    final message = MessageModel(
      id: backend.nextId('msg'),
      conversationId: conversationId,
      senderId: uid,
      content: text,
      createdAt: DateTime.now(),
    );
    backend.messages.add(message);
    backend.messageEvents.add(conversationId);
    return message;
  }

  @override
  Stream<List<MessageModel>> watchMessages(String conversationId) async* {
    yield await getMessages(conversationId);
    await for (final id in backend.messageEvents.stream) {
      if (id == conversationId) {
        yield await getMessages(conversationId);
      }
    }
  }
}

// ---------------------------------------------------------------------------
// FavoriteRepository
// ---------------------------------------------------------------------------
class FakeFavoriteRepository implements FavoriteRepository {
  FakeFavoriteRepository(this.backend);
  final FakeBackend backend;

  @override
  Future<List<PlantModel>> getFavoritePlants() async {
    await backend.delay();
    final uid = backend.requireUserId();
    return backend.plants
        .where((p) => backend.favoritePlantKeys.contains('$uid|${p.id}'))
        .toList();
  }

  @override
  Future<List<PublicationModel>> getFavoritePublications() async {
    await backend.delay();
    final uid = backend.requireUserId();
    return backend.publications
        .where((p) => backend.favoritePublicationKeys.contains('$uid|${p.id}'))
        .toList();
  }

  @override
  Future<void> addFavoritePlant(String plantId) async {
    await backend.delay();
    final uid = backend.requireUserId();
    if (!backend.plants.any((p) => p.id == plantId)) {
      throw const NotFoundException('Plante introuvable.');
    }
    backend.favoritePlantKeys.add('$uid|$plantId');
  }

  @override
  Future<void> removeFavoritePlant(String plantId) async {
    await backend.delay();
    final uid = backend.requireUserId();
    backend.favoritePlantKeys.remove('$uid|$plantId');
  }

  @override
  Future<void> addFavoritePublication(String publicationId) async {
    await backend.delay();
    final uid = backend.requireUserId();
    if (!backend.publications.any((p) => p.id == publicationId)) {
      throw const NotFoundException('Annonce introuvable.');
    }
    backend.favoritePublicationKeys.add('$uid|$publicationId');
  }

  @override
  Future<void> removeFavoritePublication(String publicationId) async {
    await backend.delay();
    final uid = backend.requireUserId();
    backend.favoritePublicationKeys.remove('$uid|$publicationId');
  }
}
