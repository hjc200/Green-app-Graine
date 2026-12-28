# lib/shared : contrats communs (propriétaire : Collaborateur 3)

Ce dossier est la **frontière** entre le backend et les écrans.
Les écrans ne connaissent jamais Supabase : ils parlent uniquement aux *contrats*.

## Utiliser un service dans un écran

```dart
import '../../shared/shared.dart';

class SearchPage extends ConsumerWidget {
  ...
  final plants = ref.watch(plantRepositoryProvider);
  final results = await plants.searchPlants(query: 'maïs', regionId: id);
}
```

## Compte de test (faux backend)

`test@greengraine.cm` / `123456` (aussi `awa@…` et `paul@…`, même mot de passe).
Les données sont en mémoire et repartent de zéro à chaque lancement.

## Les 6 services

| Service | Pour qui | Contrat |
|---|---|---|
| `authServiceProvider` | Collab. 1 (login, inscription) | `contracts/auth_service.dart` |
| `userServiceProvider` | Collab. 1 (profil) | `contracts/user_service.dart` |
| `plantRepositoryProvider` | Collab. 2 (catalogue, régions) | `contracts/plant_repository.dart` |
| `favoriteRepositoryProvider` | Collab. 2 | `contracts/favorite_repository.dart` |
| `publicationRepositoryProvider` | Collab. 4 (annonces) | `contracts/publication_repository.dart` |
| `messageRepositoryProvider` | Collab. 4 (messagerie) | `contracts/message_repository.dart` |

## Gestion des erreurs

Les écrans n'attrapent que les types de `contracts/app_exceptions.dart`
(`ValidationException`, `AppAuthException`, `PermissionException`,
`NotFoundException`, `NetworkException`). Leur `message` est lisible par
l'utilisateur et peut être affiché tel quel.

## Règles

1. Ne pas modifier `lib/shared/` : demander au Collaborateur 3 (un besoin = une demande).
2. Un contrat **validé par les quatre** ne change plus sans accord de tous.
3. Ne jamais mettre de clé secrète dans le code ni sur GitHub (`env.json` est ignoré par Git).

## Passer au vrai backend (Supabase)

Quand les implémentations Supabase seront prêtes :
`flutter run --dart-define-from-file=env.json` avec `USE_FAKE_BACKEND` à `false`.
