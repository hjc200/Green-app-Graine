import 'dart:async';

import '../../contracts/contracts.dart';
import '../../models/models.dart';

/// Faux « serveur » en mémoire : permet à toute l'équipe de développer et de
/// tester SANS Supabase. Les données sont perdues à la fermeture de l'application.
///
/// Compte de test : test@greengraine.cm / 123456
class FakeBackend {
  FakeBackend({this.latency = const Duration(milliseconds: 250)}) {
    _seed();
  }

  /// Délai simulé (pour voir les indicateurs de chargement). Mettre Duration.zero en test.
  final Duration latency;

  int _counter = 100;

  String? currentUserId;

  final StreamController<bool> signedInEvents =
      StreamController<bool>.broadcast();
  final StreamController<String> messageEvents =
      StreamController<String>.broadcast();

  final Map<String, String> passwordsByEmail = {};
  final Map<String, String> userIdsByEmail = {};
  final Map<String, UserModel> users = {};
  final List<RegionModel> regions = [];
  final List<CategoryModel> categories = [];
  final List<PlantModel> plants = [];
  final List<SeedModel> seeds = [];
  final List<PublicationModel> publications = [];
  final List<ConversationModel> conversations = [];
  final List<MessageModel> messages = [];

  /// Favoris sous la forme "userId|elementId".
  final Set<String> favoritePlantKeys = {};
  final Set<String> favoritePublicationKeys = {};

  Future<void> delay() => Future<void>.delayed(latency);

  String nextId(String prefix) => '$prefix-${_counter++}';

  String requireUserId() {
    final id = currentUserId;
    if (id == null) {
      throw const AppAuthException('Vous devez être connecté.');
    }
    return id;
  }

  void addUser(UserModel user, String email, String password) {
    users[user.id] = user;
    userIdsByEmail[email.toLowerCase()] = user.id;
    passwordsByEmail[email.toLowerCase()] = password;
  }

  void _seed() {
    const regionData = <String, String>{
      'region-adamaoua': 'Adamaoua',
      'region-centre': 'Centre',
      'region-est': 'Est',
      'region-extreme-nord': 'Extrême-Nord',
      'region-littoral': 'Littoral',
      'region-nord': 'Nord',
      'region-nord-ouest': 'Nord-Ouest',
      'region-ouest': 'Ouest',
      'region-sud': 'Sud',
      'region-sud-ouest': 'Sud-Ouest',
    };
    regionData.forEach(
      (id, name) => regions.add(RegionModel(id: id, name: name)),
    );

    const categoryData = <String, String>{
      'cat-cereales': 'Céréales',
      'cat-tubercules': 'Tubercules et racines',
      'cat-legumes': 'Légumes',
      'cat-fruits': 'Fruits',
      'cat-legumineuses': 'Légumineuses',
      'cat-rente': 'Cultures de rente',
    };
    categoryData.forEach(
      (id, name) => categories.add(CategoryModel(id: id, name: name)),
    );

    final allRegionIds = regions.map((r) => r.id).toList();
    const testText = 'DONNÉE DE TEST - à remplacer par la vraie fiche.';

    plants.addAll([
      PlantModel(
        id: 'plant-mais',
        name: 'Maïs',
        categoryId: 'cat-cereales',
        description: testText,
        plantingMethod: 'DONNÉE DE TEST',
        climate: 'DONNÉE DE TEST',
        plantingSeason: 'DONNÉE DE TEST',
        regionIds: allRegionIds,
      ),
      PlantModel(
        id: 'plant-manioc',
        name: 'Manioc',
        categoryId: 'cat-tubercules',
        description: testText,
        regionIds: allRegionIds,
      ),
      PlantModel(
        id: 'plant-tomate',
        name: 'Tomate',
        categoryId: 'cat-legumes',
        description: testText,
        regionIds: const ['region-ouest', 'region-nord-ouest', 'region-centre'],
      ),
      PlantModel(
        id: 'plant-cacao',
        name: 'Cacao',
        categoryId: 'cat-rente',
        description: testText,
        regionIds: const [
          'region-centre',
          'region-sud',
          'region-sud-ouest',
          'region-littoral',
          'region-est',
        ],
      ),
    ]);

    seeds.addAll(const [
      SeedModel(
        id: 'seed-1',
        plantId: 'plant-mais',
        name: 'Semence de maïs (test)',
        description: testText,
        germinationDays: 7,
      ),
      SeedModel(
        id: 'seed-2',
        plantId: 'plant-tomate',
        name: 'Semence de tomate (test)',
        description: testText,
        germinationDays: 10,
      ),
    ]);

    addUser(
      const UserModel(
        id: 'user-test',
        fullName: 'Utilisateur Test',
        phone: '690000000',
        role: UserRole.farmer,
        regionId: 'region-centre',
      ),
      'test@greengraine.cm',
      '123456',
    );
    addUser(
      const UserModel(
        id: 'user-awa',
        fullName: 'Awa (vendeuse test)',
        phone: '691111111',
        role: UserRole.farmer,
        regionId: 'region-ouest',
      ),
      'awa@greengraine.cm',
      '123456',
    );
    addUser(
      const UserModel(
        id: 'user-paul',
        fullName: 'Paul (acheteur test)',
        phone: '692222222',
        role: UserRole.buyer,
        regionId: 'region-littoral',
      ),
      'paul@greengraine.cm',
      '123456',
    );

    final now = DateTime.now();
    publications.addAll([
      PublicationModel(
        id: 'pub-1',
        userId: 'user-awa',
        plantId: 'plant-mais',
        regionId: 'region-ouest',
        title: 'Maïs en sacs de 50 kg',
        description: 'ANNONCE DE TEST',
        price: 18000,
        quantity: 20,
        unit: 'sac',
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      PublicationModel(
        id: 'pub-2',
        userId: 'user-awa',
        plantId: 'plant-tomate',
        regionId: 'region-ouest',
        title: 'Tomates fraîches',
        description: 'ANNONCE DE TEST',
        price: 500,
        quantity: 100,
        unit: 'kg',
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      PublicationModel(
        id: 'pub-3',
        userId: 'user-paul',
        plantId: 'plant-cacao',
        regionId: 'region-littoral',
        title: 'Recherche cacao en gros',
        description: 'ANNONCE DE TEST',
        createdAt: now.subtract(const Duration(hours: 5)),
      ),
    ]);
  }
}
