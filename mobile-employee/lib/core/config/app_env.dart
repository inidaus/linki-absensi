import 'package:flutter_dotenv/flutter_dotenv.dart';

final class AppEnv {
  const AppEnv._();

  static String get supabaseUrl => dotenv.env['SUPABASE_URL'] ?? '';
  static String get supabaseAnonKey => dotenv.env['SUPABASE_ANON_KEY'] ?? '';
  static String get selfieBucket => dotenv.env['ATTENDANCE_SELFIE_BUCKET'] ?? 'attendance-selfies';
}
