import 'package:flutter/material.dart';

import 'features/marketplace/publications/screens/publication_screen.dart';

void main() {
  runApp(const MarketplaceTestApp());
}

class MarketplaceTestApp extends StatelessWidget {
  const MarketplaceTestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Green Graine Marketplace',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2E7D32),
        ),
      ),
      home: const PublicationScreen(),
    );
  }
}