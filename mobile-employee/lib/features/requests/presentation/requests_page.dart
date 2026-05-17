import 'package:flutter/material.dart';

class RequestsPage extends StatelessWidget {
  const RequestsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Pengajuan', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 16),
        FilledButton.icon(onPressed: () {}, icon: const Icon(Icons.add), label: const Text('Ajukan izin, sakit, atau cuti')),
        const SizedBox(height: 12),
        const Card(child: ListTile(title: Text('Belum ada pengajuan'), subtitle: Text('Status approval akan muncul di sini.'))),
      ],
    );
  }
}
