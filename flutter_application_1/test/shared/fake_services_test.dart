// Tests des faux services. Lancer avec : flutter test
// (adaptez "flutter_application_1" si le champ name: de votre pubspec.yaml est différent)
import 'package:flutter_application_1/shared/contracts/contracts.dart';
import 'package:flutter_application_1/shared/models/models.dart';
import 'package:flutter_application_1/shared/services/fake/fake_backend.dart';
import 'package:flutter_application_1/shared/services/fake/fake_services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakeBackend backend;
  late FakeAuthService auth;
  late FakePlantRepository plants;
  late FakePublicationRepository publications;
  late FakeMessageRepository messages;
  late FakeFavoriteRepository favorites;

  setUp(() {
    backend = FakeBackend(latency: Duration.zero);
    auth = FakeAuthService(backend);
    plants = FakePlantRepository(backend);
    publications = FakePublicationRepository(backend);
    messages = FakeMessageRepository(backend);
    favorites = FakeFavoriteRepository(backend);
  });

  group('Authentification', () {
    test('connexion refusée avec un mauvais mot de passe', () async {
      await expectLater(
        auth.signIn(email: 'test@greengraine.cm', password: 'faux'),
        throwsA(isA<AppAuthException>()),
      );
      expect(auth.isSignedIn, isFalse);
    });

    test('connexion réussie avec le compte de test', () async {
      await auth.signIn(email: 'test@greengraine.cm', password: '123456');
      expect(auth.isSignedIn, isTrue);
      expect(auth.currentUserId, 'user-test');
    });

    test('inscription refusée si l\'e-mail existe déjà', () async {
      await expectLater(
        auth.signUp(
          email: 'test@greengraine.cm',
          password: '123456',
          fullName: 'Doublon',
        ),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('Catalogue', () {
    test('il y a 10 régions', () async {
      expect((await plants.getRegions()).length, 10);
    });

    test('recherche par nom et par région', () async {
      final byName = await plants.searchPlants(query: 'maï');
      expect(byName.map((p) => p.id), contains('plant-mais'));

      final byRegion = await plants.searchPlants(regionId: 'region-sud');
      expect(byRegion.map((p) => p.id), contains('plant-cacao'));
      expect(byRegion.map((p) => p.id), isNot(contains('plant-tomate')));
    });
  });

  group('Annonces', () {
    test('créer une annonce demande d\'être connecté', () async {
      await expectLater(
        publications.createPublication(
          const PublicationModel(regionId: 'region-centre', title: 'Haricots'),
        ),
        throwsA(isA<AppAuthException>()),
      );
    });

    test('créer puis supprimer sa propre annonce', () async {
      await auth.signIn(email: 'test@greengraine.cm', password: '123456');
      final created = await publications.createPublication(
        const PublicationModel(regionId: 'region-centre', title: 'Haricots'),
      );
      expect(created.userId, 'user-test');
      expect((await publications.getMyPublications()).length, 1);

      await publications.deletePublication(created.id);
      expect(await publications.getMyPublications(), isEmpty);
    });

    test('on ne peut pas supprimer l\'annonce d\'un autre', () async {
      await auth.signIn(email: 'test@greengraine.cm', password: '123456');
      await expectLater(
        publications.deletePublication('pub-1'),
        throwsA(isA<PermissionException>()),
      );
    });
  });

  group('Messagerie', () {
    test('conversation entre acheteur et vendeur, fermée aux autres', () async {
      await auth.signIn(email: 'test@greengraine.cm', password: '123456');
      final conversation = await messages.getOrCreateConversation(
        publicationId: 'pub-1',
        sellerId: 'user-awa',
      );
      await messages.sendMessage(
        conversationId: conversation.id,
        content: 'Bonjour, est-ce toujours disponible ?',
      );
      expect((await messages.getMessages(conversation.id)).length, 1);

      // Un tiers ne peut pas lire la conversation.
      await auth.signIn(email: 'paul@greengraine.cm', password: '123456');
      await expectLater(
        messages.getMessages(conversation.id),
        throwsA(isA<PermissionException>()),
      );
    });

    test('un message vide est refusé', () async {
      await auth.signIn(email: 'test@greengraine.cm', password: '123456');
      final conversation = await messages.getOrCreateConversation(
        publicationId: 'pub-1',
        sellerId: 'user-awa',
      );
      await expectLater(
        messages.sendMessage(conversationId: conversation.id, content: '   '),
        throwsA(isA<ValidationException>()),
      );
    });
  });

  group('Favoris', () {
    test('ajouter et retirer une plante en favori', () async {
      await auth.signIn(email: 'test@greengraine.cm', password: '123456');
      await favorites.addFavoritePlant('plant-mais');
      expect((await favorites.getFavoritePlants()).single.id, 'plant-mais');

      await favorites.removeFavoritePlant('plant-mais');
      expect(await favorites.getFavoritePlants(), isEmpty);
    });
  });
}
