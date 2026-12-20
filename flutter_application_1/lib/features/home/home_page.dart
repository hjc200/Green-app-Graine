import 'package:flutter/material.dart';

class GreenBoxItem {
  final String imageAsset;
  final String title;
  final String description;

  const GreenBoxItem({
    required this.imageAsset,
    required this.title,
    required this.description,
  });
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  // Replace these asset paths with your own images under assets/images/
  static const List<GreenBoxItem> _items = [
    GreenBoxItem(
      imageAsset: 'assets/images/graine_1.png',
      title: 'Semences bio',
      description: 'Ajoutez votre description ici.',
    ),
    GreenBoxItem(
      imageAsset: 'assets/images/graine_2.png',
      title: 'Outils verts',
      description: 'Ajoutez votre description ici.',
    ),
    GreenBoxItem(
      imageAsset: 'assets/images/graine_3.png',
      title: 'Récolte fraîche',
      description: 'Ajoutez votre description ici.',
    ),
    GreenBoxItem(
      imageAsset: 'assets/images/graine_4.png',
      title: 'Engrais naturel',
      description: 'Ajoutez votre description ici.',
    ),
    GreenBoxItem(
      imageAsset: 'assets/images/graine_5.png',
      title: 'Semences bio',
      description: 'Ajoutez votre description ici.',
    ),
    GreenBoxItem(
      imageAsset: 'assets/images/graine_6.png',
      title: 'Outils verts',
      description: 'Ajoutez votre description ici.',
    ),
    GreenBoxItem(
      imageAsset: 'assets/images/graine_7.png',
      title: 'Récolte fraîche',
      description: 'Ajoutez votre description ici.',
    ),
    GreenBoxItem(
      imageAsset: 'assets/images/graine_8.png',
      title: 'Engrais naturel',
      description: 'Ajoutez votre description ici.',
    ),
    GreenBoxItem(
      imageAsset: 'assets/images/graine_9.png',
      title: 'Semences bio',
      description: 'Ajoutez votre description ici.',
    ),
    GreenBoxItem(
      imageAsset: 'assets/images/graine_10.png',
      title: 'Outils verts',
      description: 'Ajoutez votre description ici.',
    ),
    GreenBoxItem(
      imageAsset: 'assets/images/graine_11.png',
      title: 'Récolte fraîche',
      description: 'Ajoutez votre description ici.',
    ),
    GreenBoxItem(
      imageAsset: 'assets/images/graine_12.png',
      title: 'Engrais naturel',
      description: 'Ajoutez votre description ici.',
    ),
    GreenBoxItem(
      imageAsset: 'assets/images/graine_13.png',
      title: 'Semences bio',
      description: 'Ajoutez votre description ici.',
    ),
    GreenBoxItem(
      imageAsset: 'assets/images/graine_14.png',
      title: 'Outils verts',
      description: 'Ajoutez votre description ici.',
    ),
    GreenBoxItem(
      imageAsset: 'assets/images/graine_15.png',
      title: 'Récolte fraîche',
      description: 'Ajoutez votre description ici.',
    ),
    GreenBoxItem(
      imageAsset: 'assets/images/graine_16.png',
      title: 'Engrais naturel',
      description: 'Ajoutez votre description ici.',
    ),
  ];

  static const Color _primaryGreen = Color(0xFF1B5E20);
  static const Color _surfaceGreen = Color(0xFFF1F8E9);
  static const Color _borderGreen = Color(0xFFA5D6A7);
  static const Color _accentGreen = Color(0xFF2E7D32);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _surfaceGreen,
      appBar: AppBar(
        backgroundColor: _primaryGreen,
        foregroundColor: Colors.white,
        title: const Text('Accueil'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bienvenue sur Green Graine',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: _primaryGreen,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: GridView.builder(
                itemCount: _items.length,
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 280,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.8,
                ),
                itemBuilder: (context, index) =>
                    _GreenBoxCard(item: _items[index]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GreenBoxCard extends StatelessWidget {
  final GreenBoxItem item;

  const _GreenBoxCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: HomePage._borderGreen),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 3,
            child: Image.asset(
              item.imageAsset,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: const Color(0xFFE8F5E9),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.eco_outlined,
                    size: 42,
                    color: HomePage._accentGreen,
                  ),
                );
              },
            ),
          ),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: HomePage._primaryGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.description,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: const Color(0xFF33691E),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
