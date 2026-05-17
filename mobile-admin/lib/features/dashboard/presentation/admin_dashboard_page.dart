import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final adminStatsProvider = FutureProvider((ref) async {
  final supabase = Supabase.instance.client;
  final today = DateTime.now().toIso8601String().substring(0, 10);
  final total = await supabase.from('employees').select('id').eq('is_active', true);
  final present = await supabase.from('attendance').select('id').eq('work_date', today).not('check_in_at', 'is', null);
  final late = await supabase.from('attendance').select('id').eq('work_date', today).gt('late_minutes', 0);
  return {'total': total.length, 'present': present.length, 'late': late.length};
});

class AdminDashboardPage extends ConsumerWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(adminStatsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard')),
      body: stats.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (data) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text('Ringkasan Hari Ini', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            _Tile(title: 'Total pegawai', value: data['total'] ?? 0),
            _Tile(title: 'Hadir hari ini', value: data['present'] ?? 0),
            _Tile(title: 'Telat', value: data['late'] ?? 0),
          ],
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.title, required this.value});

  final String title;
  final int value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(title),
        trailing: Text(value.toString(), style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
      ),
    );
  }
}
