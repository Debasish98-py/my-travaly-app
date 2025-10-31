import 'package:flutter/material.dart';

class LocationRow extends StatelessWidget {
  final String city;
  final String state;
  final String country;
  const LocationRow({super.key, required this.city, required this.state, required this.country});

  @override
  Widget build(BuildContext context) {
    final parts = [city, state, country].where((e) => e.isNotEmpty).toList();
    final text = parts.isEmpty ? '' : parts.join(', ');
    if (text.isEmpty) return const SizedBox.shrink();
    return Row(
      children: [
        const Icon(Icons.location_on_outlined, size: 16, color: Colors.black45),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ),
      ],
    );
  }
}


