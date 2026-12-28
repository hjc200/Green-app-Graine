import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../contracts/contracts.dart';
import 'fake/fake_backend.dart';
import 'fake/fake_services.dart';

/// Point d'entrée UNIQUE pour les autres collaborateurs :
///
///   final plants = ref.watch(plantRepositoryProvider);
///   final results = await plants.searchPlants(query: 'maïs');
///
/// Par défaut (AppConfig.useFakeBackend = true) ce sont les faux services en
/// mémoire. Quand les implémentations Supabase seront prêtes, elles seront
/// branchées ici, sans aucun changement dans les écrans.

final fakeBackendProvider = Provider<FakeBackend>((ref) => FakeBackend());

T _supabaseNotReady<T>(String name) => throw UnimplementedError(
      '$name Supabase pas encore branché. Lancez avec USE_FAKE_BACKEND=true.',
    );

final authServiceProvider = Provider<AuthService>((ref) {
  if (AppConfig.useFakeBackend) {
    return FakeAuthService(ref.watch(fakeBackendProvider));
  }
  return _supabaseNotReady<AuthService>('AuthService');
});

final userServiceProvider = Provider<UserService>((ref) {
  if (AppConfig.useFakeBackend) {
    return FakeUserService(ref.watch(fakeBackendProvider));
  }
  return _supabaseNotReady<UserService>('UserService');
});

final plantRepositoryProvider = Provider<PlantRepository>((ref) {
  if (AppConfig.useFakeBackend) {
    return FakePlantRepository(ref.watch(fakeBackendProvider));
  }
  return _supabaseNotReady<PlantRepository>('PlantRepository');
});

final publicationRepositoryProvider = Provider<PublicationRepository>((ref) {
  if (AppConfig.useFakeBackend) {
    return FakePublicationRepository(ref.watch(fakeBackendProvider));
  }
  return _supabaseNotReady<PublicationRepository>('PublicationRepository');
});

final messageRepositoryProvider = Provider<MessageRepository>((ref) {
  if (AppConfig.useFakeBackend) {
    return FakeMessageRepository(ref.watch(fakeBackendProvider));
  }
  return _supabaseNotReady<MessageRepository>('MessageRepository');
});

final favoriteRepositoryProvider = Provider<FavoriteRepository>((ref) {
  if (AppConfig.useFakeBackend) {
    return FakeFavoriteRepository(ref.watch(fakeBackendProvider));
  }
  return _supabaseNotReady<FavoriteRepository>('FavoriteRepository');
});
