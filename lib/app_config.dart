/// Fitur dinas luar bisa dimatikan saat build:
/// `flutter build apk --release --dart-define=FIELD_DUTY=false`
const bool fieldDutyEnabled = bool.fromEnvironment(
  'FIELD_DUTY',
  defaultValue: true,
);

/// Kamera belakang hanya untuk varian manager. Kalau tidak diatur,
/// otomatis mengikuti [fieldDutyEnabled].
/// `flutter build apk --release --dart-define=BACK_CAMERA=false`
const bool backCameraEnabled = bool.fromEnvironment(
  'BACK_CAMERA',
  defaultValue: fieldDutyEnabled,
);
