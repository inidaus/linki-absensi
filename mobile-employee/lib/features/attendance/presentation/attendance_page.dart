import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/stat_card.dart';
import '../domain/attendance_models.dart';
import 'attendance_controller.dart';

class AttendancePage extends ConsumerWidget {
  const AttendancePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayAttendanceProvider);
    final controller = ref.watch(attendanceControllerProvider);
    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(todayAttendanceProvider),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Hari ini', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          today.when(
            loading: () => const LinearProgressIndicator(),
            error: (error, _) => Text(error.toString()),
            data: (data) => GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.25,
              children: [
                StatCard(title: 'Check in', value: data?['check_in_at']?.toString().substring(11, 16) ?? '--:--', icon: Icons.login),
                StatCard(title: 'Check out', value: data?['check_out_at']?.toString().substring(11, 16) ?? '--:--', icon: Icons.logout),
                StatCard(title: 'Telat', value: '${data?['late_minutes'] ?? 0} mnt', icon: Icons.schedule),
                const StatCard(title: 'Kehadiran', value: '96%', icon: Icons.trending_up),
              ],
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: controller.isLoading ? null : () => ref.read(attendanceControllerProvider.notifier).submit(AttendanceKind.checkIn),
            icon: const Icon(Icons.camera_alt_outlined),
            label: const Text('Check In'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: controller.isLoading ? null : () => ref.read(attendanceControllerProvider.notifier).submit(AttendanceKind.checkOut),
            icon: const Icon(Icons.camera_front_outlined),
            label: const Text('Check Out'),
          ),
          if (controller.hasError) ...[
            const SizedBox(height: 12),
            Text(controller.error.toString(), style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
        ],
      ),
    );
  }
}
