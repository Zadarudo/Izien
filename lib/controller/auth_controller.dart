import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:izin_izin_app/services/user.services.dart';
import 'package:izin_izin_app/utils/helper.dart';

class AuthController extends GetxController {
  final UserServices userServices = Get.find<UserServices>();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  //obs
  final RxBool _isLoading = false.obs;
  final RxBool _isPasswordHidden = true.obs;
  final RxBool _isConfirmPasswordHidden = true.obs;

  // getters
  bool get isLoading => _isLoading.value;
  bool get isPasswordHidden => _isPasswordHidden.value;
  bool get isConfirmPasswordHidden => _isConfirmPasswordHidden.value;

  void togglePasswordVisibility() {
    _isPasswordHidden.value = !_isPasswordHidden.value;
  }

  void toggleConfirmPasswordVisibility() {
    _isConfirmPasswordHidden.value = !_isConfirmPasswordHidden.value;
  }

  //form keys
  final GlobalKey<FormState> loginFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> registerFormKey = GlobalKey<FormState>();

  //text controller
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  Future<void> login() async {
    if (!loginFormKey.currentState!.validate()) {
      return;
    }

    _isLoading.value = true;

    try {
      await _auth.signInWithEmailAndPassword(
        email: emailController.text,
        password: passwordController.text,
      );
    } on FirebaseAuthException catch (e) {
      Helper.showError(e.message ?? 'registration failed.');
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> register() async {
    if (!registerFormKey.currentState!.validate()) {
      return;
    }

    _isLoading.value = true;

    try {
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(
            email: emailController.text.trim(),
            password: passwordController.text.trim(),
          );
      User? user = userCredential.user;
      if (user != null) {
        await user.updateDisplayName(nameController.text.trim());
        //create user doc
        await userServices.createUserDocument(user, nameController.text.trim());
        await user.reload();
      }
    } on FirebaseAuthException catch (e) {
      Helper.showError(e.message ?? 'registration failed.');
    } catch (e) {
      Helper.showError('Registration failed. Please try again.');
    } finally {
      _isLoading.value = false;
    }
  }
}
