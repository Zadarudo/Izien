import 'package:get/get.dart';

class Validator {
  static String? email(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your email';
    }
    if (!GetUtils.isEmail(value)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password Required';
    }
    return null;
  }

  static String? name(String? value) {
    if (value == null || value.isEmpty) {
      return 'Name Required';
    }
    if (value.length < 3) {
      return 'Name must be at least 3 characters';
    }
    if (GetUtils.isNumericOnly(value)) {
      return 'Name must not be in full numeric';
    }
    return null;
  }

  static String? newPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password Required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  static String? confirmPassword(String? value, String? password) {
    if (value == null || value.isEmpty) {
      return 'Confirm Your Passowrd';
    }
    if (value != password) {
      return 'Password does not match';
    }
    return null;
  }
}
