import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../features/attendance/presentation/attendance_page.dart';
import '../features/auth/presentation/login_page.dart';
import '../features/history/presentation/history_page.dart';
import '../features/profile/presentation/profile_page.dart';
import '../features/requests/presentation/requests_page.dart';
import '../shared/widgets/app_shell.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/home',
    redirect: (context, state) {
      final signedIn = Supabase.instance.client.auth.currentSession != null;
      final isLogin = state.matchedLocation == '/login';
      if (!signedIn && !isLogin) return '/login';
      if (signedIn && isLogin) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(path: '/home', builder: (_, __) => const AttendancePage()),
          GoRoute(path: '/history', builder: (_, __) => const HistoryPage()),
          GoRoute(path: '/requests', builder: (_, __) => const RequestsPage()),
          GoRoute(path: '/profile', builder: (_, __) => const ProfilePage()),
        ],
      ),
    ],
  );
});
