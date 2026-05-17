import 'package:flutter/material.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Riwayat Absensi', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 16),
        const Card(child: ListTile(leading: Icon(Icons.event_available), title: Text('Filter tanggal dan detail lokasi'), subtitle: Text('Integrasikan query attendance_logs untuk data real-time.'))),
      ],
    );
  }
}
