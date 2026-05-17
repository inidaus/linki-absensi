import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../providers/supabase_provider.dart';
import '../../../services/device_service.dart';
import '../../../services/face_detection_service.dart';
import '../../../services/image_service.dart';
import '../../../services/location_service.dart';
import '../data/attendance_repository.dart';
import '../domain/attendance_models.dart';

final todayAttendanceProvider = FutureProvider.autoDispose((ref) {
  return AttendanceRepository(ref.watch(supabaseProvider)).todayAttendance();
});

final attendanceControllerProvider = AsyncNotifierProvider<AttendanceController, void>(AttendanceController.new);

class AttendanceController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> submit(AttendanceKind kind) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = AttendanceRepository(ref.read(supabaseProvider));
      final office = await repo.assignedOffice();
      final position = await LocationService().currentPosition();
      final distance = LocationService.haversineMeters(position.latitude, position.longitude, office.latitude, office.longitude);
      final image = await ImagePicker().pickImage(source: ImageSource.camera, preferredCameraDevice: CameraDevice.front, imageQuality: 85);
      if (image == null) throw StateError('Selfie wajib diambil.');
      final compressed = await ImageService().compress(File(image.path));
      final face = await FaceDetectionService().validate(compressed);
      if (!face.passed) throw StateError('Validasi wajah gagal. Pastikan hanya satu wajah, mata terbuka, dan kamera menghadap wajah.');
      final device = await DeviceService().snapshot();
      final selfiePath = await repo.uploadSelfie(compressed, kind.name);
      await repo.submitLog(
        kind: kind,
        office: office,
        latitude: position.latitude,
        longitude: position.longitude,
        distanceMeters: distance,
        selfiePath: selfiePath,
        deviceInfo: {'uid': device.uid, 'platform': device.platform, ...device.info},
        faceValidation: face.toJson(),
      );
      ref.invalidate(todayAttendanceProvider);
    });
  }
}
