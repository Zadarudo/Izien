// import 'dart:nativewrappers/_internal/vm/lib/developer.dart';


import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:izin_izin_app/core/constant.dart';
import 'package:izin_izin_app/models/target_location_model.dart';
import 'package:izin_izin_app/utils/helper.dart';

class TargetLocationService extends GetxService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  //observable
  Rxn<TargetLocationModel> targetLocation = Rxn<TargetLocationModel>();
  @override
  void onReady() {
    super.onReady();
    loadTargetLocationDoc();
  }

  Future<void> loadTargetLocationDoc() async {
    try {
      final querySnapshot = await _firestore
          .collection(Constant.configCollection)
          .limit(1)
          .get();

      final doc = querySnapshot.docs.first;

      if (doc.exists) {
        targetLocation.value = TargetLocationModel.fromMap(doc.data());
        log(
          'Target location loaded! ${targetLocation.value?.coords.latitude},${targetLocation.value?.coords.
          longitude},${targetLocation.value?.radius}',
        );
      } else {
        throw 'user document not found';
      }
    } on FirebaseException catch (e) {
      log(e.message ?? 'Failed to load user document.');
      Helper.showError(e.message ?? 'Failed to load user document.');
    }
  }
}
