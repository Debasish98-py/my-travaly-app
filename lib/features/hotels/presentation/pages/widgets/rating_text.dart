import 'package:flutter/material.dart';

class RatingText extends StatelessWidget {
  final double rating;
  const RatingText({super.key, required this.rating});

  @override
  Widget build(BuildContext context) {
    String label;
    Color color;

    if (rating > 4) {
      label = 'Excellent';
      color = Colors.blue;
    } else if (rating > 3.5) {
      label = 'Very Good';
      color = Colors.green;
    } else if (rating > 3) {
      label = 'Good';
      color = Colors.lightGreen;
    } else if (rating > 2) {
      label = 'Average';
      color = Colors.orange;
    } else if (rating > 0) {
      label = 'Poor';
      color = Colors.red;
    } else {
      label = 'No rating';
      color = Colors.grey;
    }

    return Text(
      label,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: color,
      ),
    );
  }
}


