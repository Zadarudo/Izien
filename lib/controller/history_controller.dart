

import 'dart:developer';

import 'package:get/get.dart';
import 'package:izin_izin_app/models/attendance_model.dart';
import 'package:izin_izin_app/services/user.services.dart';

class HistoryController extends GetxController
    with StateMixin<List<AttendanceModel>> {
  final UserServices _userServices = Get.find<UserServices>();

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  Future<void> loadData() async {
    try {
      change(null, status: RxStatus.loading());
      final List<AttendanceModel> data = await _userServices.loadAttendance();
      log('Attendance data $data');
      if (data.isEmpty) {
        change(null, status: RxStatus.empty());
      } else {
        change(data, status: RxStatus.success());
      }
    } catch (e) {
      change(null, status: RxStatus.error(e.toString()));
    }
  }
}
