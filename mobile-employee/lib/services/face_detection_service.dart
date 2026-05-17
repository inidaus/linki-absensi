import 'dart:io';

import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

class FaceCheckResult {
  const FaceCheckResult({
    required this.passed,
    required this.faceCount,
    this.leftEyeOpen,
    this.rightEyeOpen,
    this.headY,
    this.headZ,
  });

  final bool passed;
  final int faceCount;
  final double? leftEyeOpen;
  final double? rightEyeOpen;
  final double? headY;
  final double? headZ;

  Map<String, dynamic> toJson() => {
        'passed': passed,
        'face_count': faceCount,
        'left_eye_open_probability': leftEyeOpen,
        'right_eye_open_probability': rightEyeOpen,
        'head_euler_y': headY,
        'head_euler_z': headZ,
      };
}

class FaceDetectionService {
  final FaceDetector _detector = FaceDetector(
    options: FaceDetectorOptions(
      enableClassification: true,
      enableTracking: true,
      performanceMode: FaceDetectorMode.accurate,
    ),
  );

  Future<FaceCheckResult> validate(File image) async {
    final faces = await _detector.processImage(InputImage.fromFile(image));
    if (faces.length != 1) return FaceCheckResult(passed: false, faceCount: faces.length);
    final face = faces.first;
    final left = face.leftEyeOpenProbability ?? 0;
    final right = face.rightEyeOpenProbability ?? 0;
    final yaw = (face.headEulerAngleY ?? 0).abs();
    final roll = (face.headEulerAngleZ ?? 0).abs();
    final passed = left > 0.55 && right > 0.55 && yaw < 18 && roll < 18;
    return FaceCheckResult(
      passed: passed,
      faceCount: faces.length,
      leftEyeOpen: left,
      rightEyeOpen: right,
      headY: face.headEulerAngleY,
      headZ: face.headEulerAngleZ,
    );
  }

  Future<void> close() => _detector.close();
}
