import 'package:flutter/foundation.dart';

import 'api.dart';

String get currentMonth {
  final now = DateTime.now();
  return '${now.year}-${now.month.toString().padLeft(2, '0')}';
}

class AppStore extends ChangeNotifier {
  AppStore(this._api);

  final ApiClient _api;

  TodayInfo? info;
  HistoryResult? history;
  List<LeaveRecord> leaves = const [];
  List<LeaveTypeOption> leaveTypes = const [];
  String month = currentMonth;

  bool loading = false;
  bool submitting = false;
  String? error;

  AppUser? get user => info?.user;

  void markSubmitting(bool value) {
    submitting = value;
    notifyListeners();
  }

  Future<void> refresh() async {
    loading = true;
    notifyListeners();

    try {
      info = await _api.fetchToday();
    } on ApiException catch (exception) {
      loading = false;
      error = exception.message;
      notifyListeners();
      rethrow;
    }

    final results = await Future.wait([
      _run(() async => history = await _api.fetchHistory(month)),
      _run(() async => leaves = await _api.fetchLeaves()),
      _run(() async => leaveTypes = await _api.fetchLeaveTypes()),
    ]);

    loading = false;
    error = results.whereType<String>().firstOrNull;
    notifyListeners();
  }

  /// Dipakai tombol "Coba lagi" dan tarik untuk menyegarkan halaman.
  /// Error sudah disimpan di [error] sehingga tidak perlu dilempar ulang.
  Future<void> retry() async {
    try {
      await refresh();
    } on ApiException {
      // Pesan error sudah ditampilkan lewat [error].
    }
  }

  Future<void> loadMonth(String value) async {
    month = value;
    loading = true;
    error = null;
    notifyListeners();
    final failure = await _run(
      () async => history = await _api.fetchHistory(month),
    );
    loading = false;
    error = failure;
    notifyListeners();
  }

  Future<String> checkIn({
    required double latitude,
    required double longitude,
    required Uint8List photoBytes,
    String type = 'office',
    String? note,
  }) async {
    final result = await _api.checkIn(
      latitude: latitude,
      longitude: longitude,
      photoBytes: photoBytes,
      type: type,
      note: note,
    );

    // Absen sudah tersimpan di server. Kalau muat ulang data gagal karena
    // sinyal putus sesaat, tetap anggap absen berhasil (jangan muncul pesan
    // error yang membuat pengguna mengirim absen ulang).
    try {
      await refresh();
      if (info != null && error != null) {
        error = null;
        notifyListeners();
      }
    } on ApiException {
      loading = false;
      if (info != null) error = null;
      notifyListeners();
    }

    return result.message;
  }

  Future<String?> reverseGeocode(double latitude, double longitude) =>
      _api.reverseGeocode(latitude, longitude);

  Future<String> submitLeave({
    required int leaveTypeId,
    required String startDate,
    required String endDate,
    required String note,
  }) async {
    final message = await _api.submitLeave(
      leaveTypeId: leaveTypeId,
      startDate: startDate,
      endDate: endDate,
      note: note,
    );
    leaves = await _api.fetchLeaves();
    notifyListeners();
    return message;
  }

  Future<void> logout() => _api.logout();

  Future<String?> _run(Future<void> Function() action) async {
    try {
      await action();
      return null;
    } on ApiException catch (exception) {
      return exception.message;
    }
  }
}
