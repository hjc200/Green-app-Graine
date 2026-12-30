import 'package:flutter/material.dart';
import 'create_publication_screen.dart';

class MyPublicationsScreen extends StatefulWidget {
  const MyPublicationsScreen({
    super.key,
    required this.publications,
    required this.onDelete,
    required this.onEdit,
  });

  final List<Map<String, String>> publications;
  final void Function(String id) onDelete;
  final void Function(String id, Map<String, String> updated) onEdit;

  @override
  State<MyPublicationsScreen> createState() => _MyPublicationsScreenState();
}

class _MyPublicationsScreenState extends State<MyPublicationsScreen> {
  static const primaryGreen = Color(0xFF2E7D32);

  Future<void> _edit(Map<String, String> publication) async {
    final updated = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(
        builder: (_) => CreatePublicationScreen(
          initialPublication: publication,
        ),
      ),
    );
    if (!mounted || updated == null) return;
    widget.onEdit(publication['id']!, updated);
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Publication modifiée avec succès.')),
    );
  }

  Future<void> _delete(Map<String, String> publication) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer la publication ?'),
        content: Text('Voulez-vous supprimer ${publication['name']} ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    widget.onDelete(publication['id']!);
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Publication supprimée.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F5),
      appBar: AppBar(
        title: const Text('Mes publications'),
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: widget.publications.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Vous n’avez pas encore de publication.\n'
                  'Retournez au Marketplace pour publier un produit.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: widget.publications.length,
                  itemBuilder: (context, index) {
                    final publication = widget.publications[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFFE8F5E9),
                          child: Icon(Icons.eco, color: primaryGreen),
                        ),
                        title: Text(publication['name'] ?? ''),
                        subtitle: Text(
                          '${publication['price']} FCFA / ${publication['unit']}\n'
                          '${publication['city']}, ${publication['region']}',
                        ),
                        isThreeLine: true,
                        onTap: () => _edit(publication),
                        trailing: Wrap(
                          spacing: 0,
                          children: [
                            IconButton(
                              tooltip: 'Modifier',
                              onPressed: () => _edit(publication),
                              icon: const Icon(Icons.edit_outlined),
                            ),
                            IconButton(
                              tooltip: 'Supprimer',
                              onPressed: () => _delete(publication),
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
    );
  }
}
