import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:izin_izin_app/pages/request_location_page.dart';
import 'package:izin_izin_app/services/permission_service.dart';

class ReqLocationController extends GetxController with WidgetsBindingObserver {
  final PermissionService _permissionService = Get.find<PermissionService>();

  Rx<PermissionState> locationPermissionStatus = PermissionState.uknown.obs;
  RxString feedbackMessage = ''.obs;

  @override
  void onInit() async  {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    await checkLocationPermission();
  }

  @override
  void onClose() {
    super.onClose();
    WidgetsBinding.instance.removeObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      checkLocationPermission();
    }
  }

  Future<void> checkLocationPermission() async {
    final status = await _permissionService.locationPermissionStatus;
    _changeStatus(status);
    
  }

  Future<void> requestLocationPermission() async {
    final status = await _permissionService.requestLocationPermission();
    _changeStatus(status);
  }

  void _changeStatus(PermissionState status) {
    locationPermissionStatus(status);

    if (status == PermissionState.granted) {
      feedbackMessage('Location Access Granted');
    } else {
      feedbackMessage('You need to grant location access to proceed.');
    }
  }

  void next(ReqLocationProps data) async {
    if (locationPermissionStatus.value == PermissionState.granted) {
      if (await _permissionService.cameraPermissionStatus == 
      PermissionState.granted) {
        Get.offNamed(data.targetRoute!);
        return;
      }
      Get.offNamed(data.nextRoute, arguments: data.targetRoute);
    } else if
      (locationPermissionStatus.value == PermissionState.permanentlyDenied) {
      await _permissionService.openSettings();
    } 
    else {
      await requestLocationPermission();
      feedbackMessage('Please grant location permission first.');
    }
  }
}
