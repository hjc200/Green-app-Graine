import 'package:flutter/material.dart';

class PublicationDetailsScreen
    extends StatefulWidget {
  final Map<String, String> publication;
  final bool isFavorite;
  final VoidCallback onFavoriteTap;

  const PublicationDetailsScreen({
    super.key,
    required this.publication,
    required this.isFavorite,
    required this.onFavoriteTap,
  });

  @override
  State<PublicationDetailsScreen> createState() =>
      _PublicationDetailsScreenState();
}

class _PublicationDetailsScreenState
    extends State<PublicationDetailsScreen> {
  static const primaryGreen = Color(0xFF2E7D32);

  void _contactSeller() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Contacter ${widget.publication['seller']}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final publication = widget.publication;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F5),

      appBar: AppBar(
        title: const Text('Détails du produit'),
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: widget.onFavoriteTap,
            icon: Icon(
              widget.isFavorite
                  ? Icons.favorite
                  : Icons.favorite_border,
            ),
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 650,
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                // Temporary product image
                Container(
                  height: 250,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9),
                    borderRadius:
                        BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.eco,
                    size: 110,
                    color: primaryGreen,
                  ),
                ),

                const SizedBox(height: 20),

                // Product name
                Text(
                  publication['name']!,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                // Price
                Text(
                  '${publication['price']} FCFA / '
                  '${publication['unit']}',
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: primaryGreen,
                  ),
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: primaryGreen,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${publication['city']}, '
                      '${publication['region']}',
                      style: const TextStyle(
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),

                const Divider(height: 35),

                const Text(
                  'Description',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  publication['description'] ??
                      'Produit agricole disponible '
                          'à la vente.',
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.5,
                  ),
                ),

                const Divider(height: 35),

                const Text(
                  'Informations du produit',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 16),

                _informationRow(
                  Icons.inventory_2_outlined,
                  'Quantité disponible',
                  '${publication['quantity']} '
                      '${publication['unit']}',
                ),

                const SizedBox(height: 16),

                _informationRow(
                  Icons.person_outline,
                  'Vendeur',
                  publication['seller']!,
                ),

                const SizedBox(height: 16),

                _informationRow(
                  Icons.calendar_today_outlined,
                  'Date de publication',
                  publication['date'] ??
                      'Non renseignée',
                ),

                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton.icon(
                    onPressed: _contactSeller,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(
                      Icons.chat_bubble_outline,
                    ),
                    label: const Text(
                      'Contacter le vendeur',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _informationRow(
    IconData icon,
    String label,
    String value,
  ) {
    return Row(
      children: [
        Icon(
          icon,
          color: primaryGreen,
          size: 22,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 15,
            ),
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}