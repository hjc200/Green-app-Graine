import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/shared.dart';

void main() {
  runApp(const ProviderScope(child: BackendDebugApp()));
}

class BackendDebugApp extends StatelessWidget {
  const BackendDebugApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: BackendDebugPage(),
    );
  }
}

class BackendDebugPage extends ConsumerStatefulWidget {
  const BackendDebugPage({super.key});

  @override
  ConsumerState<BackendDebugPage> createState() => _BackendDebugPageState();
}

class _BackendDebugPageState extends ConsumerState<BackendDebugPage> {
  final List<String> _logs = [];

  void _add(String text) {
    if (!mounted) return;
    setState(() => _logs.insert(0, text));
  }

  Future<void> _run(String title, Future<String> Function() action) async {
    try {
      final result = await action();
      _add('✅ $title\n$result');
    } on AppException catch (e) {
      _add('⚠️ $title\nRefusé : ${e.message}');
    } catch (e) {
      _add('❌ $title\nErreur : $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.read(authServiceProvider);
    final plants = ref.read(plantRepositoryProvider);
    final publications = ref.read(publicationRepositoryProvider);
    final messages = ref.read(messageRepositoryProvider);
    final favorites = ref.read(favoriteRepositoryProvider);

    final actions = <String, Future<String> Function()>{
      'Se connecter (compte test)': () async {
        await auth.signIn(email: 'test@greengraine.cm', password: '123456');
        return 'Connecté : ${auth.currentUserId}';
      },
      'Mauvais mot de passe': () async {
        await auth.signIn(email: 'test@greengraine.cm', password: 'faux');
        return 'Connecté (anormal)';
      },
      'Régions': () async {
        final list = await plants.getRegions();
        return '${list.length} régions : ${list.map((r) => r.name).join(', ')}';
      },
      'Chercher « maïs »': () async {
        final list = await plants.searchPlants(query: 'maïs');
        return list.map((p) => p.name).join(', ');
      },
      'Plantes de la région Sud': () async {
        final list = await plants.searchPlants(regionId: 'region-sud');
        return list.map((p) => p.name).join(', ');
      },
      'Annonces': () async {
        final list = await publications.getPublications();
        return list
            .map((p) => '${p.title} (${p.sellerName}, ${p.sellerPhone})')
            .join('\n');
      },
      'Créer une annonce': () async {
        final created = await publications.createPublication(
          const PublicationModel(
            regionId: 'region-centre',
            title: 'Haricots secs',
            price: 1200,
            quantity: 30,
            unit: 'kg',
          ),
        );
        return 'Créée : ${created.id} (propriétaire ${created.userId})';
      },
      'Supprimer l\'annonce d\'Awa (interdit)': () async {
        await publications.deletePublication('pub-1');
        return 'Supprimée (anormal)';
      },
      'Écrire au vendeur': () async {
        final conversation = await messages.getOrCreateConversation(
          publicationId: 'pub-1',
          sellerId: 'user-awa',
        );
        await messages.sendMessage(
          conversationId: conversation.id,
          content: 'Bonjour, est-ce toujours disponible ?',
        );
        final all = await messages.getMessages(conversation.id);
        return '${all.length} message(s) dans ${conversation.id}';
      },
      'Mettre le maïs en favori': () async {
        await favorites.addFavoritePlant('plant-mais');
        final list = await favorites.getFavoritePlants();
        return 'Favoris : ${list.map((p) => p.name).join(', ')}';
      },
      'Se déconnecter': () async {
        await auth.signOut();
        return 'Déconnecté';
      },
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Test du backend (faux services)')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final entry in actions.entries)
                  FilledButton.tonal(
                    onPressed: () => _run(entry.key, entry.value),
                    child: Text(entry.key),
                  ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: _logs.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (_, i) => SelectableText(_logs[i]),
            ),
          ),
        ],
      ),
    );
  }
}