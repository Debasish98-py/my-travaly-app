import 'package:flutter/material.dart';

class TripSummaryBar extends StatelessWidget {
  final String checkIn;
  final String checkOut;
  final int rooms;
  final int adults;

  const TripSummaryBar({super.key, required this.checkIn, required this.checkOut, required this.rooms, required this.adults});

  @override
  Widget build(BuildContext context) {
    final List<Widget> chips = [];
    if (checkIn.isNotEmpty && checkOut.isNotEmpty) {
      chips.add(Row(children: const [Icon(Icons.calendar_month, size: 16, color: Colors.black54), SizedBox(width: 6)]));
      chips.add(Text('$checkIn → $checkOut', style: const TextStyle(fontSize: 12)));
    }
    chips.add(Row(children: const [Icon(Icons.group_outlined, size: 16, color: Colors.black54), SizedBox(width: 6)]));
    chips.add(Text('$adults Adults · $rooms Room', style: const TextStyle(fontSize: 12)));

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 10, 12, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 8,
        children: chips,
      ),
    );
  }
}


