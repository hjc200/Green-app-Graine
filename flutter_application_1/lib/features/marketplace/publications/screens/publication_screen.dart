import 'package:flutter/material.dart';

import '../widgets/publication_card.dart';
import 'publication_details_screen.dart';

class PublicationScreen extends StatefulWidget {
  const PublicationScreen({super.key});

  @override
  State<PublicationScreen> createState() =>
      _PublicationScreenState();
}

class _PublicationScreenState
    extends State<PublicationScreen> {
  final TextEditingController _searchController =
      TextEditingController();

  final Set<int> _favoriteIds = {};

  String _searchQuery = '';

  // Temporary data for independent testing.
  final List<Map<String, String>> _publications = [
    {
      'id': '1',
      'name': 'Tomates fraîches',
      'price': '1 500',
      'quantity': '10',
      'unit': 'kg',
      'city': 'Yaoundé',
      'region': 'Centre',
      'seller': 'Jean',
      'description':
          'Tomates fraîches cultivées localement. '
          'Idéales pour les sauces, les salades '
          'et les repas quotidiens.',
      'date': '28/12/2026',
    },
    {
      'id': '2',
      'name': 'Plantains',
      'price': '3 000',
      'quantity': '15',
      'unit': 'régime',
      'city': 'Douala',
      'region': 'Littoral',
      'seller': 'Marie',
      'description':
          'Plantains de bonne qualité disponibles '
          'en quantité. Parfaits pour les familles '
          'et les restaurants.',
      'date': '27/12/2026',
    },
    {
      'id': '3',
      'name': 'Gombo frais',
      'price': '1 000',
      'quantity': '20',
      'unit': 'kg',
      'city': 'Bafoussam',
      'region': 'Ouest',
      'seller': 'Paul',
      'description':
          'Gombo frais récolté localement. '
          'Disponible pour la préparation '
          'de vos sauces traditionnelles.',
      'date': '26/12/2026',
    },
    {
      'id': '4',
      'name': 'Manioc',
      'price': '500',
      'quantity': '30',
      'unit': 'kg',
      'city': 'Ebolowa',
      'region': 'Sud',
      'seller': 'Anne',
      'description':
          'Manioc de bonne qualité, disponible '
          'en grande quantité. Convient pour '
          'plusieurs préparations alimentaires.',
      'date': '25/12/2026',
    },
    {
      'id': '5',
      'name': 'Maïs',
      'price': '700',
      'quantity': '25',
      'unit': 'kg',
      'city': 'Garoua',
      'region': 'Nord',
      'seller': 'David',
      'description':
          'Maïs produit localement et disponible '
          'pour la consommation familiale '
          'ou la transformation alimentaire.',
      'date': '24/12/2026',
    },
    {
      'id': '6',
      'name': 'Avocats',
      'price': '2 000',
      'quantity': '12',
      'unit': 'kg',
      'city': 'Dschang',
      'region': 'Ouest',
      'seller': 'Sarah',
      'description':
          'Avocats frais et savoureux, idéals '
          'pour les salades, les sandwichs '
          'et les repas équilibrés.',
      'date': '23/12/2026',
    },
  ];

  List<Map<String, String>> get _filteredPublications {
    return _publications.where((publication) {
      final name =
          publication['name']!.toLowerCase();

      final city =
          publication['city']!.toLowerCase();

      final query = _searchQuery.toLowerCase();

      return name.contains(query) ||
          city.contains(query);
    }).toList();
  }

  void _toggleFavorite(int id) {
    setState(() {
      if (_favoriteIds.contains(id)) {
        _favoriteIds.remove(id);
      } else {
        _favoriteIds.add(id);
      }
    });
  }

  Future<void> _showPublication(
    Map<String, String> publication,
  ) async {
    final id = int.parse(publication['id']!);

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) {
          return PublicationDetailsScreen(
            publication: publication,
            isFavorite: _favoriteIds.contains(id),
            onFavoriteTap: () {
              _toggleFavorite(id);
            },
          );
        },
      ),
    );

    if (mounted) {
      setState(() {});
    }
  }

  void _showCreateMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Page de création : prochaine étape',
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF2E7D32);

    final filtered = _filteredPublications;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F5),

      appBar: AppBar(
        title: const Text(
          'Marketplace',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    '${_favoriteIds.length} favori(s)',
                  ),
                ),
              );
            },
            icon: const Icon(
              Icons.favorite_border,
            ),
          ),
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Messagerie'),
                ),
              );
            },
            icon: const Icon(
              Icons.chat_bubble_outline,
            ),
          ),
        ],
      ),

      floatingActionButton:
          FloatingActionButton.extended(
        onPressed: _showCreateMessage,
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Publier'),
      ),

      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final int columns;

            if (constraints.maxWidth >= 1000) {
              columns = 4;
            } else if (constraints.maxWidth >= 700) {
              columns = 3;
            } else if (constraints.maxWidth >= 500) {
              columns = 2;
            } else {
              columns = 1;
            }

            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverToBoxAdapter(
                    child: Center(
                      child: ConstrainedBox(
                        constraints:
                            const BoxConstraints(
                          maxWidth: 1000,
                        ),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            TextField(
                              controller:
                                  _searchController,
                              onChanged: (value) {
                                setState(() {
                                  _searchQuery = value;
                                });
                              },
                              decoration:
                                  InputDecoration(
                                hintText:
                                    'Rechercher un produit...',
                                prefixIcon:
                                    const Icon(
                                  Icons.search,
                                ),
                                suffixIcon:
                                    _searchQuery.isNotEmpty
                                        ? IconButton(
                                            onPressed: () {
                                              _searchController
                                                  .clear();

                                              setState(() {
                                                _searchQuery = '';
                                              });
                                            },
                                            icon: const Icon(
                                              Icons.close,
                                            ),
                                          )
                                        : null,
                                filled: true,
                                fillColor: Colors.white,
                                border:
                                    OutlineInputBorder(
                                  borderRadius:
                                      BorderRadius.circular(
                                    14,
                                  ),
                                  borderSide:
                                      BorderSide.none,
                                ),
                              ),
                            ),

                            const SizedBox(height: 20),

                            Text(
                              'Produits disponibles',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(
                                    fontWeight:
                                        FontWeight.bold,
                                  ),
                            ),

                            const SizedBox(height: 6),

                            Text(
                              '${filtered.length} annonce(s)',
                              style: const TextStyle(
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Empty search result.
                if (filtered.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Text(
                        'Aucun produit trouvé.',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding:
                        const EdgeInsets.fromLTRB(
                      16,
                      0,
                      16,
                      90,
                    ),
                    sliver: SliverGrid(
                      delegate:
                          SliverChildBuilderDelegate(
                        (context, index) {
                          final publication =
                              filtered[index];

                          final id = int.parse(
                            publication['id']!,
                          );

                          return PublicationCard(
                            productName:
                                publication['name']!,
                            price:
                                publication['price']!,
                            quantity:
                                publication['quantity']!,
                            unit:
                                publication['unit']!,
                            city:
                                publication['city']!,
                            region:
                                publication['region']!,
                            sellerName:
                                publication['seller']!,
                            isFavorite:
                                _favoriteIds.contains(id),
                            onTap: () {
                              _showPublication(
                                publication,
                              );
                            },
                            onFavoriteTap: () {
                              _toggleFavorite(id);
                            },
                          );
                        },
                        childCount: filtered.length,
                      ),
                      gridDelegate:
                          SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio:
                            columns == 1 ? 1.15 : 0.65,
                        mainAxisExtent: 320,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}