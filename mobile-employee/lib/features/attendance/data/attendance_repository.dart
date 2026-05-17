import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/app_env.dart';
import '../domain/attendance_models.dart';

class AttendanceRepository {
  AttendanceRepository(this._client);

  final SupabaseClient _client;

  Future<Office> assignedOffice() async {
    final userId = _client.auth.currentUser!.id;
    final employee = await _client
        .from('employees')
        .select('office_id, offices(id,name,latitude,longitude,radius_meters)')
        .eq('user_id', userId)
        .single();
    return Office.fromJson(employee['offices'] as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>?> todayAttendance() async {
    final userId = _client.auth.currentUser!.id;
    final employee = await _client.from('employees').select('id').eq('user_id', userId).single();
    final rows = await _client
        .from('attendance')
        .select()
        .eq('employee_id', employee['id'])
        .eq('work_date', DateTime.now().toIso8601String().substring(0, 10))
        .maybeSingle();
    return rows;
  }

  Future<String> uploadSelfie(File file, String kind) async {
    final userId = _client.auth.currentUser!.id;
    final path = '$userId/${DateTime.now().toIso8601String()}_$kind.jpg';
    await _client.storage.from(AppEnv.selfieBucket).upload(path, file, fileOptions: const FileOptions(contentType: 'image/jpeg'));
    return path;
  }

  Future<void> submitLog({
    required AttendanceKind kind,
    required Office office,
    required double latitude,
    required double longitude,
    required double distanceMeters,
    required String selfiePath,
    required Map<String, dynamic> deviceInfo,
    required Map<String, dynamic> faceValidation,
  }) async {
    final userId = _client.auth.currentUser!.id;
    final employee = await _client.from('employees').select('id, shift_id').eq('user_id', userId).single();
    final employeeId = employee['id'] as String;
    final workDate = DateTime.now().toIso8601String().substring(0, 10);
    final attendance = await _client
        .from('attendance')
        .upsert({
          'employee_id': employeeId,
          'work_date': workDate,
          'office_id': office.id,
          'shift_id': employee['shift_id'],
          if (kind == AttendanceKind.checkIn) 'check_in_at': DateTime.now().toIso8601String(),
          if (kind == AttendanceKind.checkOut) 'check_out_at': DateTime.now().toIso8601String(),
          if (kind == AttendanceKind.checkIn) 'check_in_status': distanceMeters <= office.radiusMeters ? 'valid' : 'outside_radius',
          if (kind == AttendanceKind.checkOut) 'check_out_status': distanceMeters <= office.radiusMeters ? 'valid' : 'outside_radius',
        }, onConflict: 'employee_id,work_date')
        .select('id')
        .single();

    final status = distanceMeters <= office.radiusMeters && (faceValidation['passed'] == true) ? 'valid' : 'manual_review';
    final log = await _client.from('attendance_logs').insert({
      'attendance_id': attendance['id'],
      'employee_id': employeeId,
      'kind': kind == AttendanceKind.checkIn ? 'check_in' : 'check_out',
      'latitude': latitude,
      'longitude': longitude,
      'distance_meters': distanceMeters,
      'office_id': office.id,
      'device_info': deviceInfo,
      'selfie_path': selfiePath,
      'status': status,
      'validation': {'face': faceValidation, 'radius_meters': office.radiusMeters},
    }).select('id').single();

    await _client.from('face_logs').insert({
      'attendance_log_id': log['id'],
      'user_id': userId,
      'image_path': selfiePath,
      'face_count': faceValidation['face_count'] ?? 0,
      'left_eye_open_probability': faceValidation['left_eye_open_probability'],
      'right_eye_open_probability': faceValidation['right_eye_open_probability'],
      'head_euler_y': faceValidation['head_euler_y'],
      'head_euler_z': faceValidation['head_euler_z'],
      'liveness_passed': faceValidation['passed'] ?? false,
    });
  }
}
