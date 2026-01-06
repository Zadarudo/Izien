import 'package:get/get.dart';
import 'package:izin_izin_app/services/cloudinary_service.dart';
import 'package:izin_izin_app/services/face_recognition_service.dart';
import 'package:izin_izin_app/services/permission_service.dart';
import 'package:izin_izin_app/services/target_location_service.dart';
import 'package:izin_izin_app/services/user.services.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(PermissionService(), permanent: true);
    Get.put(UserServices(), permanent: true);
    Get.put(FaceRecognitionService(), permanent: true);
    Get.put(CloudinaryService(), permanent: true);
    Get.put(TargetLocationService(), permanent: true);
  }
}
