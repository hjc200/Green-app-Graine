import 'package:flutter/material.dart';

class CreatePublicationScreen extends StatefulWidget {
  const CreatePublicationScreen({super.key, this.initialPublication});

  final Map<String, String>? initialPublication;

  @override
  State<CreatePublicationScreen> createState() =>
      _CreatePublicationScreenState();
}

class _CreatePublicationScreenState
    extends State<CreatePublicationScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _quantityController = TextEditingController();
  final _cityController = TextEditingController();
  final _regionController = TextEditingController();
  final _sellerController = TextEditingController();

  static const primaryGreen = Color(0xFF2E7D32);

  String _selectedUnit = 'kg';

  final List<String> _units = [
    'kg',
    'litre',
    'pièce',
    'régime',
    'sac',
    'tas',
  ];

  @override
  void initState() {
    super.initState();
    final data = widget.initialPublication;
    if (data == null) return;
    _nameController.text = data['name'] ?? '';
    _descriptionController.text = data['description'] ?? '';
    _priceController.text = (data['price'] ?? '').replaceAll(' ', '');
    _quantityController.text = data['quantity'] ?? '';
    _cityController.text = data['city'] ?? '';
    _regionController.text = data['region'] ?? '';
    _sellerController.text = data['seller'] ?? '';
    if (_units.contains(data['unit'])) _selectedUnit = data['unit']!;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    _cityController.dispose();
    _regionController.dispose();
    _sellerController.dispose();

    super.dispose();
  }

  void _publishProduct() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final publication = <String, String>{
      'name': _nameController.text.trim(),
      'description': _descriptionController.text.trim(),
      'price': _priceController.text.trim(),
      'quantity': _quantityController.text.trim(),
      'unit': _selectedUnit,
      'city': _cityController.text.trim(),
      'region': _regionController.text.trim(),
      'seller': _sellerController.text.trim(),
      'date': widget.initialPublication?['date'] ?? _formatDate(DateTime.now()),
      if (widget.initialPublication?['id'] != null) 'id': widget.initialPublication!['id']!,
    };

    Navigator.pop(context, publication);
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  String? _validateRequired(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Ce champ est obligatoire.';
    }

    return null;
  }

  String? _validateNumber(String? value) {
    final requiredError = _validateRequired(value);

    if (requiredError != null) {
      return requiredError;
    }

    final number = double.tryParse(
      value!.trim().replaceAll(',', '.'),
    );

    if (number == null || number <= 0) {
      return 'Entrez un nombre valide supérieur à 0.';
    }

    return null;
  }

  InputDecoration _decoration(
    String label,
    IconData icon,
    String hint,
  ) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(
        icon,
        color: primaryGreen,
      ),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: primaryGreen,
          width: 1.5,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: validator ?? _validateRequired,
        decoration: _decoration(
          label,
          icon,
          hint,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F5),

      appBar: AppBar(
        title: Text(
          widget.initialPublication == null ? 'Créer une publication' : 'Modifier la publication',
        ),
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
      ),

      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 650,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),

              child: Form(
                key: _formKey,

                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    Text(
                      widget.initialPublication == null ? 'Publiez votre produit' : 'Modifiez votre produit',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: primaryGreen,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Renseignez les informations '
                      'de votre produit agricole.',
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey,
                      ),
                    ),

                    const SizedBox(height: 25),

                    // Temporary image placeholder.
                    Container(
                      width: double.infinity,
                      height: 150,
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius:
                            BorderRadius.circular(14),
                        border: Border.all(
                          color: Colors.green.shade200,
                        ),
                      ),

                      child: const Column(
                        mainAxisAlignment:
                            MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_photo_alternate_outlined,
                            size: 45,
                            color: primaryGreen,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Image du produit',
                            style: TextStyle(
                              color: primaryGreen,
                            ),
                          ),
                          Text(
                            'Ajout d’image prochainement',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    _buildTextField(
                      controller: _nameController,
                      label: 'Nom du produit',
                      hint: 'Exemple : Tomates fraîches',
                      icon: Icons.eco_outlined,
                    ),

                    _buildTextField(
                      controller: _descriptionController,
                      label: 'Description',
                      hint: 'Décrivez votre produit',
                      icon: Icons.description_outlined,
                      maxLines: 4,
                    ),

                    _buildTextField(
                      controller: _priceController,
                      label: 'Prix (FCFA)',
                      hint: 'Exemple : 1500',
                      icon: Icons.payments_outlined,
                      keyboardType:
                          TextInputType.number,
                      validator: _validateNumber,
                    ),

                    _buildTextField(
                      controller: _quantityController,
                      label: 'Quantité disponible',
                      hint: 'Exemple : 10',
                      icon: Icons.inventory_2_outlined,
                      keyboardType:
                          const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: _validateNumber,
                    ),

                    Padding(
                      padding:
                          const EdgeInsets.only(bottom: 16),

                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedUnit,
                        decoration: _decoration(
                          'Unité',
                          Icons.scale_outlined,
                          'Choisissez une unité',
                        ),

                        items: _units.map((unit) {
                          return DropdownMenuItem<String>(
                            value: unit,
                            child: Text(unit),
                          );
                        }).toList(),

                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _selectedUnit = value;
                            });
                          }
                        },
                      ),
                    ),

                    _buildTextField(
                      controller: _cityController,
                      label: 'Ville',
                      hint: 'Exemple : Yaoundé',
                      icon: Icons.location_city_outlined,
                    ),

                    _buildTextField(
                      controller: _regionController,
                      label: 'Région',
                      hint: 'Exemple : Centre',
                      icon: Icons.map_outlined,
                    ),

                    _buildTextField(
                      controller: _sellerController,
                      label: 'Nom du vendeur',
                      hint: 'Entrez votre nom',
                      icon: Icons.person_outline,
                    ),

                    const SizedBox(height: 15),

                    SizedBox(
                      width: double.infinity,
                      height: 55,

                      child: ElevatedButton.icon(
                        onPressed: _publishProduct,

                        icon: const Icon(
                          Icons.publish,
                        ),

                        label: Text(
                          widget.initialPublication == null ? 'Publier' : 'Enregistrer',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryGreen,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}