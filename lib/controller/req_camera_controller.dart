import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:izin_izin_app/services/permission_service.dart';

class ReqCameraController extends GetxController with WidgetsBindingObserver {
  final PermissionService _permissionService = Get.find<PermissionService>();

  Rx<PermissionState> cameraPermissionStatus = PermissionState.uknown.obs;
  RxString feedbackMessage = ''.obs;

  @override
  void onInit()  {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    checkCameraPermission();
  }

  @override
  void onClose() {
    super.onClose();
    WidgetsBinding.instance.removeObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      checkCameraPermission();
    }
  }

  Future<void> checkCameraPermission() async {
    final status = await _permissionService.cameraPermissionStatus;
    _changeStatus(status);
    
  }

  Future<void> requestCameraPermission() async {
    final status = await _permissionService.requestCameraPermission();
    _changeStatus(status);
  }

  void _changeStatus(PermissionState status) {
    cameraPermissionStatus(status);

    if (status == PermissionState.granted) {
      feedbackMessage('Camera Access Granted');
    } else {
      feedbackMessage('You need to grant camera access to proceed.');
    }
  }

  void next(String nextRoute) async {
    if (cameraPermissionStatus.value == PermissionState.granted) {
      Get.offNamed(nextRoute);
    } else if
      (cameraPermissionStatus.value == PermissionState.permanentlyDenied) {
      await _permissionService.openSettings();
    } 
    else {
      await requestCameraPermission();
      feedbackMessage('Please grant camera permission first.');
    }
  }
}
