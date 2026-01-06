import 'dart:developer';
import 'dart:io';

import 'package:cloudinary/cloudinary.dart';
import 'package:get/get.dart';
import 'package:izin_izin_app/env/env.dart';

class CloudinaryService extends GetxService{
  late final Cloudinary _cloudinary;

  @override
  void onInit() {
    super.onInit();
    _cloudinary = Cloudinary.unsignedConfig(
      cloudName: Env.cloudName,
    );
  }

  Future<String> uploadImage(File imageFile) async {
    try {
      final response = await _cloudinary.unsignedUpload(
        file: imageFile.path,
        uploadPreset: Env.uploadPreset,
        resourceType: CloudinaryResourceType.image,
        folder: '/izin',
        fileName: 'selfie_${DateTime.now().millisecondsSinceEpoch}',
      );

      if (response.isSuccessful) {
        return response.secureUrl!;
      } else {
        throw Exception('Image upload failed: ${response.error} ?? unknown error');
      }
    } catch (e) {
      log('Error uploading image to Cloudinary: $e');
      throw Exception('Image upload error: $e');
    }
  }
}