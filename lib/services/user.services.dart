import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:izin_izin_app/core/constant.dart';
import 'package:izin_izin_app/core/routes.dart';
import 'package:izin_izin_app/models/attendance_model.dart';
import 'package:izin_izin_app/models/user_models.dart';
import 'package:izin_izin_app/services/permission_service.dart';
import 'package:izin_izin_app/utils/helper.dart';

class UserServices extends GetxService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  PermissionService get _permissionService => Get.find<PermissionService>();

  Rxn<User> firebaseUser = Rxn<User>();
  Rxn<UserModels> firestoreUser = Rxn<UserModels>();

  List<double> get getFaceEmbedding {
    final List<dynamic>? embedding = firestoreUser.value?.faceEmbedding;

    if (embedding == null) {
      return [];
    }

    return embedding.map((e) => e as double).toList();
  }

  @override
  void onReady() {
    super.onReady();
    firebaseUser.bindStream(_auth.authStateChanges());
    ever(firebaseUser, _onAuthChanged);
  }

  Future<void> _onAuthChanged(User? user) async {
    if (user == null) {
      Get.offAllNamed('/login');
    } else {
      await _loadUserDocument(user.uid);
      if (firestoreUser.value == null) {
        Get.offAllNamed(AppRouter.login);
      } else {
        if (firestoreUser.value!.faceEmbedding == null) {
          if (await _permissionService.cameraPermissionStatus ==
              PermissionState.granted) {
            Get.offAllNamed(AppRouter.enroll);
          } else {
            Get.offAllNamed(
              AppRouter.requestCamera,
              arguments: AppRouter.enroll,
            );
          }
        } else {
          Get.offAllNamed(AppRouter.home);
        }
      }
    }

    FlutterNativeSplash.remove();
  }

  Future<void> _loadUserDocument(String uid, {int retries = 3}) async {
    try {
      final doc = await _firestore
          .collection(Constant.usersCollection)
          .doc(uid)
          .get();

      if (doc.exists) {
        firestoreUser.value = UserModels.fromMap(doc.data()!);
      } else {
        // Retry logic for newly created users
        if (retries > 0) {
          log('User document not found, retrying... ($retries attempts left)');
          await Future.delayed(Duration(milliseconds: 500));
          return await _loadUserDocument(uid, retries: retries - 1);
        } else {
          firestoreUser.value = null;
          log('User document not found after retries for uid: $uid');
          Helper.showError('User document not found. Please contact support.');
        }
      }
    } on FirebaseException catch (e) {
      firestoreUser.value = null;
      await logout();
      Helper.showError(e.message ?? 'Failed to load user document.');
    } catch (e) {
      firestoreUser.value = null;
      log('Unexpected error loading user document: $e');
      Helper.showError('Failed to load user data. Please try again.');
    }
  }

  Future<void> logout() async => await _auth.signOut();

  Future<void> createUserDocument(User user, String displayName) async {
    try {
      final newUser = UserModels(
        uid: user.uid,
        email: user.email ?? '',
        displayName: displayName,
        createdAt: Timestamp.now(),
      );

      await _firestore
          .collection(Constant.usersCollection)
          .doc(user.uid)
          .set(newUser.toMap());

      log('User document created successfully for uid: ${user.uid}');
    } on FirebaseException catch (e) {
      log('Failed to create user document: ${e.message}');
      Helper.showError(e.message ?? 'Failed to create user document.');
      rethrow; // ⚠️ Important: rethrow so the error propagates
    } catch (e) {
      log('Unexpected error creating user document: $e');
      Helper.showError('Failed to create user account. Please try again.');
      rethrow;
    }
  }

  Future<void> saveEmbedding(List<double> embedding, String imageUrl) async {
    try {
      if (firebaseUser.value == null) {
        Helper.showError('User not logged in.');
        return;
      }

      await _firestore
          .collection(Constant.usersCollection)
          .doc(firebaseUser.value!.uid)
          .update({'faceEmbedding': embedding, 'faceImageUrl': imageUrl});

      _loadUserDocument(firebaseUser.value!.uid);

      Helper.showSuccess('Face enrollment successful.');
      Get.offAllNamed(AppRouter.home);
    } on Exception catch (e) {
      log('failed to save embedding: $e');
      throw Exception('Failed to save face embedding: $e');
    }
  }

  Future<void> recordAttendance(Position position, double distance) async {
    try {
      final AttendanceModel data = AttendanceModel(
        userId: firebaseUser.value!.uid,
        type: 'clock-in',
        location: GeoPoint(position.latitude, position.longitude),
        distanceToTargetMeters: distance,
        timeStamp: Timestamp.now(),
      );
      await _firestore
          .collection(Constant.attendanceCollection)
          .add(data.toMap())
          .then(
            (value) => Helper.showSuccess('Successfully recorded attendance.'),
          );
    } on FirebaseException catch (e) {
      log('Failed to record attendance: $e');
      Helper.showError('Failed to record attendance.');
    }
  }

  Future<List<AttendanceModel>> loadAttendance() async {
    try {
      final querySnapshot = await _firestore
          .collection(Constant.attendanceCollection)
          .where('userId', isEqualTo: firebaseUser.value!.uid)
          .orderBy('timeStamp', descending: true)
          .get();

      final List<AttendanceModel> attendanceList = querySnapshot.docs
          .map((doc) => AttendanceModel.fromMap(doc.data(), doc.id))
          .toList();

      return attendanceList;
    } on FirebaseException catch (e) {
      log('Failed to load attendance records: $e');
      Helper.showError('Failed to load attendance records.');
      throw Exception('Failed to load attendance records: $e');
    }
  }
}
