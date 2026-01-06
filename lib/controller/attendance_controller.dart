import 'dart:developer';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:izin_izin_app/core/routes.dart';
import 'package:izin_izin_app/services/face_recognition_service.dart';
import 'package:izin_izin_app/services/target_location_service.dart';
import 'package:izin_izin_app/services/user.services.dart';
import 'package:izin_izin_app/utils/helper.dart';

class AttendanceController extends GetxController {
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
  final UserServices _userServices = Get.find<UserServices>();
  final TargetLocationService _targetLocationService = Get.find<TargetLocationService>();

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

      if (!cameraController.value.isInitialized) {
        throw 'Camera failed to initialize';
      }

      isCameraInitialized.value = true;
      feedBackMessage.value = 'Please place your face in the oval';
    } catch (e) {
      log('Error initializing camera: $e');
      feedBackMessage.value = 'Error initializing camera: $e';
      isCameraInitialized.value = false;
    }
  }

  Future<void> capture() async {
    // camera initialized check
    if (!isCameraInitialized.value) return;
    isProcessing(true);
    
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

      feedBackMessage.value = 'Getting location...';

    try {

      // get location data       
      final position = await Geolocator.getCurrentPosition();

      final double locationDistance = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        _targetLocationService.targetLocation.value!.coords.latitude,
        _targetLocationService.targetLocation.value!.coords.longitude
      );

      if (locationDistance > _targetLocationService.targetLocation.value!.radius) {
        throw Exception('You are ${locationDistance.round()} meters away from location radius');
      }

      feedBackMessage('Location verified');

      // get embedding
      feedBackMessage.value = 'Extracting face embedding...';
      final List<double> newEmbedding = _faceRecognitionService.getEmbedding(imageFile, face);

      if (newEmbedding.isEmpty) {
        throw Exception('Failed to extract face embedding, please try again');
      }

      // get saved embedding
      final List<double> savedEmbedding = _userServices.getFaceEmbedding;

      if (savedEmbedding.isEmpty) {
        throw Exception('Face not registered, please enroll your face first.');
      }

      //compare embedding with existing users
      final bool isMatch = _faceRecognitionService.compareFace(
        newEmbedding,
        savedEmbedding,
      );

      if (!isMatch) {
        throw Exception('Face does not match, please try again.');
      }

      feedBackMessage.value = 'Face recognized. Clocking you in...';

      //attendance document
      await _userServices.recordAttendance(position, locationDistance)
      .then((value) => Get.offAllNamed(AppRouter.home));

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
