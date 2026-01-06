import 'dart:developer';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:get/get.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:izin_izin_app/services/cloudinary_service.dart';
import 'package:izin_izin_app/services/face_recognition_service.dart';
import 'package:izin_izin_app/services/user.services.dart';
import 'package:izin_izin_app/utils/helper.dart';

class EnrollController extends GetxController {
  late final CameraController cameraController;
  late List<CameraDescription> _cameras;
  CameraDescription? _frontCamera;

  //ML kit face detector
  final FaceDetector _faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      performanceMode: FaceDetectorMode.accurate,
    ),
  );

  //Observable to track if camera is initialized
  RxBool isCameraInitialized = false.obs;
  RxString feedBackMessage = 'Loading..'.obs;
  RxBool isProcessing = false.obs;


  //services
  final FaceRecognitionService _faceRecognitionService = Get.find<FaceRecognitionService>();
  final CloudinaryService _cloudinaryService = Get.find<CloudinaryService>();
  final UserServices _userServices = Get.find<UserServices>();

  @override
  void onInit() {
    super.onInit();
    _initCamera();
  }

  @override
  void onClose() {
    super.onClose();
    cameraController.dispose();
  }

  void _initCamera() async {
    try {
      _cameras = await availableCameras();
      _frontCamera = _cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => _cameras.first,
      );

      cameraController = CameraController(
        _frontCamera!,
        ResolutionPreset.high,
        enableAudio: false,
      );

      await cameraController.initialize();
      isCameraInitialized.value = true;
      feedBackMessage.value = 'Please place your face in the oval';
    } catch (e) {
      log('Error initializing camera: $e');
      feedBackMessage.value = 'Error initializing camera: $e';
    }
  }

  Future<void> captureAndEnrollFace() async {
    // camera initialized check
    if (!isCameraInitialized.value) return;
    isProcessing(true);
    feedBackMessage.value = 'Processing...';

    try {
      final XFile imageXFile = await cameraController.takePicture();
      final File imageFile = File(imageXFile.path);
      log('Image captured: ${imageFile.path}');

      feedBackMessage('Detecting face...');
      final InputImage inputImage = InputImage.fromFilePath(imageFile.path);
      final List<Face> faces = await _faceDetector.processImage(inputImage);

      if (faces.isEmpty) {
        feedBackMessage.value = 'No face detected. Please try again.';
        throw Exception('No face detected');
      }

      if (faces.length > 1) {
        feedBackMessage.value = 'Multiple faces detected. Please try again.';
        throw Exception('Multiple faces detected');
      }

      final Face face = faces.first;

      // get embedding
      feedBackMessage.value = 'Extracting face embedding...';
      final List<double> embedding = _faceRecognitionService.getEmbedding(imageFile, face);

      if (embedding.isEmpty) {
        feedBackMessage.value = 'Failed to extract face embedding. Please try again.';
        throw Exception('Failed to extract face embedding');
      }
      //upload to cloudinary
      final String imageUrl = await _cloudinaryService.uploadImage(imageFile);

      // save embedding & url image to doc
      feedBackMessage.value = 'Saving data...';
      await _userServices.saveEmbedding(embedding, imageUrl);

    } catch (e) {
      log(e.toString());
      Helper.showError(e.toString().replaceAll('Exception: ', ''));
    } finally {
      isProcessing(false);
      feedBackMessage.value = 'Please place your face in the oval';
    }

    // capture image
    // detect face
  }
}
