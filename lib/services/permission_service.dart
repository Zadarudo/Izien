import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

enum PermissionState {
  granted,
  denied,
  permanentlyDenied,
  uknown,
}

class PermissionService extends GetxService {
  //camera
  Future<PermissionState> get cameraPermissionStatus async {
    final status = await Permission.camera.status;
    return _convertStatus(status);
  }

  Future<PermissionState> requestCameraPermission() async {
    final status = await Permission.camera.request();
    return _convertStatus(status);
  }

  //Location
  Future<PermissionState> get locationPermissionStatus async {
    final status = await Permission.location.status;
    return _convertStatus(status);
  }

  Future<PermissionState> requestLocationPermission() async {
    final status = await Permission.location.request();
    return _convertStatus(status);
  }

  //helper
  Future<void> openSettings() async {
    await openAppSettings();
  }


  PermissionState _convertStatus(PermissionStatus status) {
    switch (status) {
      case PermissionStatus.granted:
        return PermissionState.granted;
      case PermissionStatus.denied:
        return PermissionState.denied;
      case PermissionStatus.permanentlyDenied:
        return PermissionState.permanentlyDenied;
      default:
        return PermissionState.uknown;
    }
  }
}