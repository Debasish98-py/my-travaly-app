import 'package:flutter/material.dart';

class OfferBox extends StatelessWidget {
  const OfferBox({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: const [
          Icon(Icons.local_offer_outlined, color: Colors.teal, size: 18),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Exclusive Offer: Save more on select cards',
              style: TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}


