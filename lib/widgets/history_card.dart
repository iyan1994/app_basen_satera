import 'package:flutter/material.dart';

class HistoryCard extends StatelessWidget {
  final String date;
  final List<dynamic> items;

  const HistoryCard({super.key, required this.date, required this.items});

  @override
  Widget build(BuildContext context) {
    final checkInItem = items.lastWhere((e) => e['check_in'] != null, orElse: () => null);
    final checkOutItem = items.lastWhere((e) => e['check_out'] != null, orElse: () => null);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(date,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _buildCheckColumn('Check In', checkInItem, true)),
                const SizedBox(width: 12),
                Expanded(child: _buildCheckColumn('Check Out', checkOutItem, false)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckColumn(String label, dynamic item, bool isCheckIn) {
    return Column(
      children: [
        Text(label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isCheckIn ? Colors.green : Colors.red,
            )),
        const SizedBox(height: 6),
        item != null
            ? Column(
                children: [
                  item[isCheckIn ? 'check_in_photo' : 'check_out_photo'] != null
                      ? Image.network(
                          'https://attendance.satera.id${item[isCheckIn ? 'check_in_photo' : 'check_out_photo']}',
                          height: 80,
                          width: 80,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          height: 80,
                          width: 80,
                          color: Colors.grey[300],
                          child: const Icon(Icons.camera_alt),
                        ),
                  const SizedBox(height: 4),
                  Text(item[isCheckIn ? 'check_in' : 'check_out'] ?? '-'),
                ],
              )
            : const Text('-'),
      ],
    );
  }
}
