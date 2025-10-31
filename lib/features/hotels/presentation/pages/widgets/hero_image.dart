import 'package:flutter/material.dart';

class HeroImage extends StatelessWidget {
  final String url;
  const HeroImage({super.key, required this.url});

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      height: 170,
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: const Icon(Icons.hotel, color: Colors.blue, size: 36),
    );
    if (url.isEmpty) return placeholder;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.network(
        url,
        height: 170,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => placeholder,
      ),
    );
  }
}


